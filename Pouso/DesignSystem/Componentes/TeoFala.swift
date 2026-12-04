import SwiftUI

/// Teo pequeno à esquerda + balão lilás com a fala. A seta abre a conversa.
struct TeoFala: View {
    let texto: String
    var aoAbrir: (() -> Void)?

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            TeoAvatar(tamanho: 44)

            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Teo")
                        .font(.teoNome)
                        .foregroundStyle(.hope8)
                    Text(texto)
                        .font(.corpoMedio)
                        .foregroundStyle(.base)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)

                if let aoAbrir {
                    Button(action: aoAbrir) {
                        Image(systemName: "arrow.right")
                            .font(.subheadline.weight(.bold))
                            .frame(width: 36, height: 36)
                            .background(Color.base.opacity(0.12), in: .circle)
                    }
                    .foregroundStyle(.base)
                    .accessibilityLabel("Conversar com o Teo")
                }
            }
            .padding(14)
            .background(.hope, in: .rect(cornerRadii: .init(topLeading: 20, bottomLeading: 6, bottomTrailing: 20, topTrailing: 20)))
        }
    }
}

#Preview {
    TeoFala(texto: "Sabia que judeus e samaritanos nem dividiam copo? Repara nisso.") {}
        .padding(16)
        .background(.fundo)
}
