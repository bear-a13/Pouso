import SwiftUI

/// Feixes de luz de holofote, chão iluminado e confete (O7, Recompensa, Plano concluído).
struct Celebracao<Conteudo: View>: View {
    @ViewBuilder var conteudo: Conteudo

    var body: some View {
        ZStack(alignment: .bottom) {
            GeometryReader { geo in
                let largura = geo.size.width
                ForEach([0.12, 0.5, 0.88], id: \.self) { x in
                    Feixe()
                        .fill(.luz)
                        .frame(width: largura * 0.36, height: geo.size.height)
                        .position(x: largura * x, y: geo.size.height / 2)
                }
            }
            Ellipse()
                .fill(.luz)
                .frame(height: 40)
                .padding(.horizontal, 40)
            conteudo
                .padding(.bottom, 16)
            Confete()
        }
        .accessibilityElement(children: .contain)
    }
}

/// Um feixe: estreito em cima, largo embaixo.
private struct Feixe: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.midX - rect.width * 0.12, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.midX + rect.width * 0.12, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.closeSubpath()
        }
    }
}

/// Confete parado, nas cores da marca.
private struct Confete: View {
    private let pecas: [(x: CGFloat, y: CGFloat, cor: Color, angulo: Double)] = [
        (0.22, 0.30, .atos, 20), (0.36, 0.12, .freaks, 0), (0.62, 0.12, .atos, 0),
        (0.72, 0.30, .freaks, -30), (0.25, 0.72, .freaks, 15), (0.76, 0.72, .atos, -10),
    ]

    var body: some View {
        GeometryReader { geo in
            ForEach(pecas.indices, id: \.self) { i in
                let peca = pecas[i]
                RoundedRectangle(cornerRadius: 2)
                    .fill(peca.cor)
                    .frame(width: 8, height: 12)
                    .rotationEffect(.degrees(peca.angulo))
                    .position(x: geo.size.width * peca.x, y: geo.size.height * peca.y)
            }
        }
        .accessibilityHidden(true)
    }
}
