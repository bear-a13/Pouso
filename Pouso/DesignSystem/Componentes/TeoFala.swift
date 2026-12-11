import SwiftUI

/// Teo à esquerda + balão lilás com bico apontando pra ele. A seta abre a conversa.
struct TeoFala: View {
    let texto: String
    var pose: Teo.Pose = .curioso
    var aoAbrir: (() -> Void)?

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            Teo(pose: pose, tamanho: 88)

            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Teo\u{202F}")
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
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.bold))
                            .frame(width: 28, height: 28)
                            .background(Color.base.opacity(0.12), in: .circle)
                    }
                    .foregroundStyle(.base)
                    .accessibilityLabel("Conversar com o Teo")
                }
            }
            .padding(.top, 12)
            .padding(.bottom, 14)
            .padding(.leading, 16)
            .padding(.trailing, 10)
            .background(.hope, in: UnevenRoundedRectangle(
                            topLeadingRadius: 16,
                            bottomLeadingRadius: 0,
                            bottomTrailingRadius: 16,
                            topTrailingRadius: 16,
                            style: .continuous
                        ))
            
            .background(alignment: .bottomLeading) {
                Bico()
                    .fill(.hope)
                    .frame(width: 18, height: 16)
                    .offset(x: -8)
            }
        }
    }
}

/// O bico do balão, no canto de baixo à esquerda, apontando pro Teo.
private struct Bico: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.maxX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            p.closeSubpath()
        }
    }
}

#Preview {
    TeoFala(texto: "Sabia que judeus e samaritanos nem dividiam copo? Repara nisso.") {}
        .padding(16)
        .background(.fundo)
}
