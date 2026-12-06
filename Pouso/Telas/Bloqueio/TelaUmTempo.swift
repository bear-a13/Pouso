import SwiftUI

// Tela 1c: liberar os apps por um tempo.
struct TelaUmTempo: View {
    @State private var minutos = 15
    @State private var erro: String?

    private let opcoes: [(minutos: Int, titulo: String)] = [(15, "15 minutos"), (30, "30 minutos"), (60, "1 hora")]

    private var leituraDeHoje: String {
        "\(Biblia.livro(Plano.livro)?.nome ?? "") \(Plano.capituloDeHoje)"
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Fechar", systemImage: "xmark") { Navegacao.shared.destino = nil }
                    .labelStyle(.iconOnly)
                    .font(.title3)
                    .foregroundStyle(.texto)
                Spacer()
            }
            .padding(.top, 8)

            ScrollView {
                VStack(spacing: 0) {
                    Teo(pose: .tranquilo, tamanho: 170)
                        .padding(.top, 26)

                    Text("Precisa de um tempo?")
                        .font(.tituloUmTempo)
                        .foregroundStyle(.texto)
                        .padding(.top, 25)
                    Text("\(leituraDeHoje) continua te esperando. Seus apps ficam livres por um tempo e depois o Teo te chama de novo.")
                        .font(.corpo)
                        .lineSpacing(5)
                        .foregroundStyle(.texto2)
                        .padding(.horizontal, 9)
                        .padding(.top, 12)

                    VStack(spacing: 10) {
                        ForEach(opcoes, id: \.minutos) { opcao in
                            linha(opcao.titulo, selecionada: minutos == opcao.minutos) { minutos = opcao.minutos }
                        }
                    }
                    .padding(.top, 19)

                    if let erro {
                        Text(erro).font(.footnote).foregroundStyle(.texto2).padding(.top, 12)
                    }
                }
                .multilineTextAlignment(.center)
            }
            .scrollBounceBehavior(.basedOnSize)

            VStack(spacing: 12) {
                Button("Liberar por \(rotulo)") { liberar() }
                    .font(.headline)
                    .buttonStyle(.principal(altura: 54, raio: 27))
                Button("Ler agora") { Navegacao.shared.destino = "leitura" }
                    .font(.headline)
                    .foregroundStyle(.texto)
                    .frame(maxWidth: .infinity, minHeight: 54)
            }
            .padding(.bottom, 8)
        }
        .padding(.horizontal, 24)
        .background(.fundo)
    }

    private func linha(_ titulo: String, selecionada: Bool, acao: @escaping () -> Void) -> some View {
        Button(action: acao) {
            HStack(spacing: 14) {
                Group {
                    if selecionada {
                        Circle().fill(.freaks)
                    } else {
                        Circle().strokeBorder(.texto2, lineWidth: 2)
                    }
                }
                .frame(width: 22, height: 22)
                Text(titulo)
                    .font(.headline)
                    .foregroundStyle(.texto)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(.card, in: .rect(cornerRadius: 16))
            .overlay {
                if selecionada {
                    RoundedRectangle(cornerRadius: 16).strokeBorder(.freaks, lineWidth: 2)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selecionada ? .isSelected : [])
    }

    private var rotulo: String {
        minutos == 60 ? "1 hora" : "\(minutos) min"
    }

    private func liberar() {
        do {
            try Horario.darUmTempo(minutos: minutos)
            Navegacao.shared.destino = nil
        } catch {
            erro = "Não deu pra liberar: \(error.localizedDescription)"
        }
    }
}

#Preview {
    TelaUmTempo()
}
