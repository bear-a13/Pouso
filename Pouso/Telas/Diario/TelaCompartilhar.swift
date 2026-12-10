import SwiftUI

/// Tela 9c: o card de story (9:16) pra compartilhar a frase do dia ou versículos marcados.
/// "Compartilhar no story" abre o compartilhar do iOS com a imagem; "Salvar imagem" vai pras Fotos.
struct TelaCompartilhar: View {
    enum Conteudo {
        /// A frase do "O que ficou". Ex.: selo "DIA 3 · JOÃO 3", assinatura "Bernardo, depois de ler João 3".
        case frase(texto: String, selo: String, assinatura: String)
        case versiculos(livro: String, capitulo: Int, numeros: Set<Int>)
    }

    let conteudo: Conteudo
    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var escalaDaTela
    @State private var cor: CardStory.Cor = .amarelo
    @State private var salva = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Fechar", systemImage: "xmark") { dismiss() }
                    .labelStyle(.iconOnly)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.texto)
                    .frame(width: 44, height: 44)
                    .background(.card, in: .circle)
                Spacer()
                Text("Compartilhar").font(.headline).foregroundStyle(.texto)
                Spacer()
                Color.clear.frame(width: 44, height: 44)
            }
            .padding(.top, 8)

            Spacer(minLength: 16)
            CardStory(conteudo: conteudo, cor: cor)
                .shadow(color: .black.opacity(0.35), radius: 20, y: 16)
            Spacer(minLength: 24)

            HStack(spacing: 14) {
                ForEach(CardStory.Cor.allCases, id: \.self) { opcao in
                    Button { cor = opcao } label: {
                        Circle()
                            .fill(opcao.fundo)
                            .frame(width: 34, height: 34)
                            .overlay {
                                Circle().strokeBorder(cor == opcao ? Color.texto : Color.start.opacity(0.2),
                                                      lineWidth: cor == opcao ? 3 : 1)
                            }
                    }
                    .accessibilityLabel(opcao.nome)
                    .accessibilityAddTraits(cor == opcao ? .isSelected : [])
                }
            }
            .padding(.bottom, 30)

            VStack(spacing: 12) {
                ShareLink(item: Image(uiImage: imagem), preview: SharePreview("Pouso", image: Image(uiImage: imagem))) {
                    Label("Compartilhar no story", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.principal)
                Button {
                    UIImageWriteToSavedPhotosAlbum(imagem, nil, nil, nil)
                    salva = true
                } label: {
                    Text(salva ? "Imagem salva" : "Salvar imagem")
                }
                .buttonStyle(.secundario)
                .disabled(salva)
            }
            .padding(.bottom, 8)
        }
        .padding(.horizontal, 16)
        .background(.fundo)
        .onChange(of: cor) { salva = false }
    }

    /// O card em 1080×1920 (4× os 270×480 da tela).
    private var imagem: UIImage {
        let renderer = ImageRenderer(content: CardStory(conteudo: conteudo, cor: cor, cantos: 0))
        renderer.scale = 4
        return renderer.uiImage ?? UIImage()
    }
}

/// O card de story do 9c. 270×480 na tela; vira imagem com `ImageRenderer`.
struct CardStory: View {
    enum Cor: CaseIterable {
        case amarelo, lima, creme, fundo

        var nome: String {
            switch self {
            case .amarelo: "Amarelo"
            case .lima: "Lima"
            case .creme: "Creme"
            case .fundo: "Fundo"
            }
        }

        var fundo: Color {
            switch self {
            case .amarelo: .atos
            case .lima: .freaks
            case .creme: .atosClaro
            case .fundo: .fundo
            }
        }

        var texto: Color { self == .fundo ? .texto : .base }
    }

    let conteudo: TelaCompartilhar.Conteudo
    var cor: Cor = .amarelo
    var cantos: CGFloat = 24

    var body: some View {
        ZStack(alignment: .topLeading) {
            cor.fundo

            VStack(alignment: .leading, spacing: 0) {
                Text(selo)
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.6)
                    .textCase(.uppercase)
                    .foregroundStyle(.hojeTextoPequeno)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.sobreCor, in: .capsule)
                    .padding(.bottom, 16)

                miolo
                Spacer(minLength: 0)

                Text("Pouso")
                    .font(.custom(Fonte.bricolageExtraBold, fixedSize: 26))
                Text("Pare, pouse e leia.")
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundStyle(cor.texto)
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 26)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            Teo(pose: .lendo, tamanho: 170)
                .offset(x: 112, y: 337)
                .accessibilityHidden(true)
        }
        .frame(width: 270, height: 480)
        .clipShape(.rect(cornerRadius: cantos))
        .environment(\.dynamicTypeSize, .large)
    }

    private var selo: String {
        switch conteudo {
        case .frase(_, let selo, _): selo
        case .versiculos(let livro, let capitulo, let numeros):
            Biblia.referencia(livro, capitulo, versiculos: numeros)
        }
    }

    @ViewBuilder private var miolo: some View {
        switch conteudo {
        case .frase(let texto, _, let assinatura):
            Text(texto)
                .font(.custom(Fonte.bricolageExtraBold, fixedSize: 36))
                .lineSpacing(2)
                .minimumScaleFactor(0.5)
                .frame(maxHeight: 200, alignment: .topLeading)
                .padding(.bottom, 12)
            Text(assinatura)
                .font(.custom(Fonte.caveat, fixedSize: 20))
        case .versiculos(let livro, let capitulo, let numeros):
            let versos = Biblia.capitulo(livro, capitulo)
            Text("“" + numeros.sorted().compactMap { versos.indices.contains($0 - 1) ? versos[$0 - 1] : nil }
                .joined(separator: " ") + "”")
                .font(.custom(Fonte.sourceSerif, fixedSize: 22))
                .lineSpacing(4)
                .minimumScaleFactor(0.4)
                .frame(maxHeight: 250, alignment: .topLeading)
                .padding(.bottom, 12)
            Text("\(Biblia.referencia(livro, capitulo, versiculos: numeros)) · \(Biblia.versao)")
                .font(.system(size: 13, weight: .semibold))
        }
    }
}

#Preview {
    TelaCompartilhar(conteudo: .frase(texto: "Nascer de novo não é sobre religião.",
                                      selo: "Dia 3 · João 3", assinatura: "Bernardo, depois de ler João 3"))
}
