import SwiftUI

/// Folha baixinha que sobe ao tocar num versículo. A leitura atrás continua tocável
/// pra escolher mais. Uma cor pinta todos os escolhidos; "Tirar" apaga a cor.
struct FolhaVersiculos: View {
    let livro: String
    let capitulo: Int
    let selecionados: Set<Int>
    /// Dos escolhidos, os que já têm cor (pra marcar "Tirar" como útil).
    let marcadas: Set<Int>
    let aoPintar: (VersiculoMarcado.Cor?) -> Void
    let aoFechar: () -> Void

    @State private var compartilhando = false

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(Biblia.referencia(livro, capitulo, versiculos: selecionados))
                        .font(.saudacao)
                    Text(selecionados.count == 1 ? "1 versículo" : "\(selecionados.count) versículos")
                        .font(.subheadline)
                        .foregroundStyle(.texto2)
                }
                Spacer(minLength: 0)
                Button("Fechar", systemImage: "xmark", action: aoFechar)
                    .labelStyle(.iconOnly)
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(.texto)
                    .frame(width: 32, height: 32)
                    .background(.fundo, in: .circle)
            }

            HStack(spacing: 0) {
                ForEach(VersiculoMarcado.Cor.allCases, id: \.self) { cor in
                    opcao(cor.nome) {
                        Circle().fill(cor.cor)
                    } acao: { aoPintar(cor) }
                }
                opcao("Tirar") {
                    Circle().fill(.fundo)
                        .overlay { Image(systemName: "nosign").font(.title3).foregroundStyle(.texto2) }
                } acao: { aoPintar(nil) }
                .disabled(marcadas.isEmpty)
                .opacity(marcadas.isEmpty ? 0.4 : 1)
            }

            Button {
                compartilhando = true
            } label: {
                Label("Compartilhar", systemImage: "square.and.arrow.up")
                    .font(.botao)
                    .foregroundStyle(.texto)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(.fundo, in: .capsule)
            }
            .buttonStyle(.plain)
        }
        .foregroundStyle(.texto)
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(250)])
        .presentationBackgroundInteraction(.enabled)
        .presentationBackground(.card)
        .sheet(isPresented: $compartilhando) {
            TelaCompartilhar(conteudo: .versiculos(livro: livro, capitulo: capitulo, numeros: selecionados))
        }
    }

    private func opcao(_ nome: String, @ViewBuilder bolinha: () -> some View,
                       acao: @escaping () -> Void) -> some View {
        Button(action: acao) {
            VStack(spacing: 6) {
                bolinha().frame(width: 44, height: 44)
                Text(nome).font(.footnote.weight(.medium)).foregroundStyle(.texto2)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
