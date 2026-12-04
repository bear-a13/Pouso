import SwiftUI

/// O card amarelo da leitura do dia (Hoje). Fundo `atos` nos dois modos.
struct CardLeitura: View {
    enum Estado {
        case hoje
        case feita
        case umTempo(minutos: Int)
    }

    var estado: Estado = .hoje
    let livro: String
    let capitulo: Int
    let titulo: String
    let versiculo: String
    var aoLer: () -> Void = {}
    var aoLerNaBiblia: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Selo(selo)
            VStack(alignment: .leading, spacing: 4) {
                Text("\(livro) \(capitulo)").font(.tituloCard)
                Text(titulo).font(.subtituloCapitulo)
            }
            Text(versiculo)
                .font(.citacao)
                .fixedSize(horizontal: false, vertical: true)

            if !feita {
                Button(action: aoLer) {
                    HStack {
                        Text("Ler agora · 5 min")
                        Spacer()
                        Image(systemName: "arrow.right")
                    }
                    .font(.botao)
                    .foregroundStyle(.acaoTexto)
                    .padding(.horizontal, 20)
                    .frame(minHeight: 52)
                    .background(.sobreCor, in: .capsule)
                }

                Button(action: aoLerNaBiblia) {
                    Label("Vou ler na Bíblia física", systemImage: "book")
                        .font(.subheadline.weight(.semibold))
                }
                .frame(maxWidth: .infinity)
            }
        }
        .foregroundStyle(.base)
        .padding(20)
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
        .clipShape(.rect(cornerRadius: 28))
    }

    private var feita: Bool {
        if case .feita = estado { return true }
        return false
    }

    private var selo: String {
        switch estado {
        case .hoje: "Leitura de hoje"
        case .feita: "✓ Leitura feita"
        case .umTempo(let minutos): "Livre por \(minutos) min"
        }
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 16) {
            CardLeitura(livro: "João", capitulo: 4, titulo: "A mulher samaritana",
                        versiculo: "“Quem beber da água que eu lhe der nunca terá sede.”")
            CardLeitura(estado: .umTempo(minutos: 15), livro: "João", capitulo: 4,
                        titulo: "A mulher samaritana", versiculo: "“Quem beber da água que eu lhe der nunca terá sede.”")
        }
        .padding(16)
    }
    .background(.fundo)
}
