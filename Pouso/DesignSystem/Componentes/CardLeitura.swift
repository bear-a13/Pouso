import SwiftUI

/// O card amarelo da leitura do dia (Hoje). Fundo `atos` nos dois modos.
struct CardLeitura: View {
    enum Estado {
        case hoje
        /// 2b: no lugar do versículo vai a frase do "O que ficou?" (se tiver) e a linha de amanhã.
        case feita(frase: String?, amanha: Amanha?)
        case umTempo(selo: String)
    }

    /// "Amanhã · João 5 · A cura no sábado · 7:00"
    struct Amanha {
        let quando: String
        let leitura: String
        let hora: String
    }

    var estado: Estado = .hoje
    let livro: String
    let capitulo: Int
    /// Último capítulo, quando hoje são mais de um ("João 4–5").
    var ate: Int? = nil
    let titulo: String
    let versiculo: String
    var minutos: Int = 5
    var aoLer: () -> Void = {}
    var aoLerNaBiblia: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            selo
                .padding(.bottom, 14)
            Text(ate.map { "\(livro) \(capitulo)–\($0)" } ?? "\(livro) \(capitulo)")
                .font(.tituloCard)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(titulo)
                .font(.callout.weight(.medium))
                .padding(.bottom, 14)

            switch estado {
            case .feita(let frase, let amanha):
                if let frase {
                    Text("o que ficou pra você\u{202F}").font(.teoNome)
                    Text("“\(frase)”").font(.citacao)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(versiculo).font(.citacao)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let amanha {
                    linhaAmanha(amanha).padding(.top, 16)
                }
            default:
                Text(versiculo)
                    .font(.citacao)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 18)
                botoes
            }
        }
        .foregroundStyle(.base)
        .padding(.horizontal, 22)
        .padding(.top, 22)
        .padding(.bottom, estadoFeito ? 18 : 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .topTrailing) {
            // O número gigante decorativo ao fundo.
            Text("\(capitulo)")
                .font(.numeroDecorativo)
                .foregroundStyle(.atos2)
                .offset(x: 30, y: -70)
                .accessibilityHidden(true)
        }
        .background(.atos)
        .clipShape(.rect(cornerRadius: 30))
    }

    private var estadoFeito: Bool {
        if case .feita = estado { return true }
        return false
    }

    @ViewBuilder private var selo: some View {
        switch estado {
        case .hoje: Selo("Leitura de hoje", fundo: .sobreCor, cor: .hojeTextoPequeno)
        case .feita: Selo("Leitura feita", icone: "checkmark", fundo: .sobreCor, cor: .acaoTextoPequeno)
        case .umTempo(let texto): Selo(texto, fundo: .sobreCor, cor: .hojeTextoPequeno)
        }
    }

    private var botoes: some View {
        VStack(spacing: 2) {
            Button(action: aoLer) {
                Text("\(Text("Ler agora").font(.custom(Fonte.bricolageExtraBold, size: 19, relativeTo: .headline))) \(Text("· \(minutos) min").font(.callout.weight(.semibold)))")
                    .foregroundStyle(.lerAgoraTexto)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(.sobreCor, in: .capsule)
            }
            Button(action: aoLerNaBiblia) {
                Label("Vou ler na Bíblia física", systemImage: "book")
                    .font(.subheadline.weight(.semibold))
            }
            .frame(maxWidth: .infinity, minHeight: 36)
        }
    }

    private func linhaAmanha(_ amanha: Amanha) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "calendar")
            VStack(alignment: .leading, spacing: 0) {
                Text(amanha.quando).font(.caption.weight(.medium))
                Text(amanha.leitura).font(.subheadline.weight(.semibold))
            }
            Spacer(minLength: 0)
            Text(amanha.hora)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.hojeTextoPequeno)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.sobreCor, in: .capsule)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color.base.opacity(0.08), in: .rect(cornerRadius: 18))
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 16) {
            CardLeitura(livro: "João", capitulo: 4, titulo: "A mulher samaritana",
                        versiculo: "“Quem beber da água que eu lhe der nunca terá sede.”")
            CardLeitura(estado: .feita(frase: "Jesus não desistiu dela mesmo sabendo de tudo.",
                                       amanha: .init(quando: "Amanhã", leitura: "João 5 · A cura no sábado", hora: "7:00")),
                        livro: "João", capitulo: 4, titulo: "A mulher samaritana", versiculo: "")
        }
        .padding(16)
    }
    .background(.fundo)
}
