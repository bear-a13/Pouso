import SwiftUI

// Tela E4: o iPhone não tem Apple Intelligence (ou ela está desligada ou baixando).
// Mostra o contexto pronto do capítulo, escrito à mão.
struct TeoIndisponivel: View {
    let livro: String
    let capitulo: Int
    let aoVoltar: () -> Void

    private var leitura: String { "\(Biblia.livro(livro)?.nome ?? "") \(capitulo)" }
    private var contexto: Guia.Contexto? { Biblia.guia(livro, capitulo)?.contexto }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 14) {
                    aviso
                    if let contexto { contextoPronto(contexto) }
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
            }
            .scrollBounceBehavior(.basedOnSize)

            Button("Voltar pra leitura", action: aoVoltar)
                .font(.headline)
                .buttonStyle(.principal(altura: 56, raio: 28))
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
        }
    }

    private var aviso: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Teo(pose: .rostoPensativo, tamanho: 50)
                    .frame(width: 52, height: 52)
                    .background(.fundo, in: .circle)
                Text("ops…")
                    .font(.teoManuscrito(30))
                    .foregroundStyle(.iaTexto)
            }
            Text("Eu preciso do Apple Intelligence pra conversar")
                .font(.custom(Fonte.bricolageExtraBold, size: 22, relativeTo: .title2))
                .foregroundStyle(.texto)
            Text("Seu iPhone não tem esse recurso. Mas eu deixei um contexto pronto pra hoje.")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.texto)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.iaSuperficie, in: .rect(cornerRadius: 28))
    }

    private func contextoPronto(_ contexto: Guia.Contexto) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Contexto de \(leitura)")
                .font(.custom(Fonte.bricolageExtraBold, size: 22, relativeTo: .title2))
                .foregroundStyle(.texto)
            ForEach(contexto.topicos, id: \.self) { topico in
                HStack(spacing: 10) {
                    Circle().fill(.freaks).frame(width: 8, height: 8)
                    Text(topico)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.texto)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Text("texto preparado · \(contexto.referencia)")
                .font(.caption)
                .foregroundStyle(.texto)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.card, in: .rect(cornerRadius: 28))
    }
}

#Preview {
    NavigationStack {
        TeoIndisponivel(livro: "JHN", capitulo: 4) {}
            .background(.fundo)
    }
}
