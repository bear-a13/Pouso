import SwiftUI

/// Feixes de luz de holofote, chão iluminado e confete (O7, Recompensa, Plano concluído).
struct Celebracao<Conteudo: View>: View {
    @ViewBuilder var conteudo: Conteudo

    var body: some View {
        ZStack(alignment: .bottom) {
            Palco()
            conteudo
                .padding(.bottom, 16)
            Confete()
        }
        .accessibilityElement(children: .contain)
    }
}

/// O palco do Figma (340 × 328): três refletores no alto com os feixes virados pro centro e o chão iluminado.
private struct Palco: View {
    private static let largura: CGFloat = 340
    private static let altura: CGFloat = 328.417

    /// Feixes: topo (x inicial, x final) em y = 14 e base (x inicial, x final) em y = 308.4.
    private static let feixes: [(topo: (CGFloat, CGFloat), base: (CGFloat, CGFloat))] = [
        ((0, 40), (100, 210)), ((154, 186), (90, 250)), ((300, 340), (130, 240)),
    ]
    private static let refletores: [CGFloat] = [7, 157, 307]

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / Self.largura
            let sy = geo.size.height / Self.altura
            ZStack(alignment: .topLeading) {
                ForEach(Self.feixes.indices, id: \.self) { i in
                    let f = Self.feixes[i]
                    Path { p in
                        p.move(to: CGPoint(x: f.topo.0 * sx, y: 14 * sy))
                        p.addLine(to: CGPoint(x: f.topo.1 * sx, y: 14 * sy))
                        p.addLine(to: CGPoint(x: f.base.1 * sx, y: 308.417 * sy))
                        p.addLine(to: CGPoint(x: f.base.0 * sx, y: 308.417 * sy))
                        p.closeSubpath()
                    }
                    .fill(.luz)
                }
                Ellipse()
                    .fill(.luz)
                    .frame(width: 280 * sx, height: 46 * sy)
                    .offset(x: 30 * sx, y: 282.417 * sy)
                ForEach(Self.refletores, id: \.self) { x in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.base)
                        .frame(width: 26 * sx, height: 18 * sy)
                        .offset(x: x * sx)
                }
            }
        }
        .accessibilityHidden(true)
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
