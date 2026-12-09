import SwiftUI

/// Os loops do Teo do Figma (Componentes): "Teo / Pulando" (Chão ↔ Pulo, sobe 24 em 250)
/// e "Teo / Flutuando" (Cima ↔ Baixo, 12 em 250). Parado com "Reduzir movimento".
enum MovimentoDoTeo {
    case pulando, flutuando

    /// Quanto sobe, proporcional à largura do Teo (o Figma usa 250).
    fileprivate var amplitude: CGFloat { self == .pulando ? 24 / 250 : 12 / 250 }

    /// Subir desacelera e descer acelera (pulo); flutuar é suave nos dois sentidos.
    fileprivate func animacao(subindo: Bool) -> Animation {
        switch self {
        case .pulando: subindo ? .easeOut(duration: 0.35) : .easeIn(duration: 0.35)
        case .flutuando: .easeInOut(duration: 1.6)
        }
    }
}

/// phaseAnimator anima só o deslocamento do Teo. Um withAnimation(.repeatForever) no onAppear
/// pegava a transição da tela junto e fazia o palco inteiro subir e descer.
private struct TeoEmMovimento: ViewModifier {
    let movimento: MovimentoDoTeo
    let largura: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduzir

    func body(content: Content) -> some View {
        if reduzir {
            content
        } else {
            content.phaseAnimator([false, true]) { teo, emCima in
                teo.offset(y: emCima ? -movimento.amplitude * largura : 0)
            } animation: { emCima in
                movimento.animacao(subindo: emCima)
            }
        }
    }
}

extension View {
    /// Põe o Teo em loop. `largura` é o tamanho do Teo na tela.
    func movimento(_ movimento: MovimentoDoTeo, largura: CGFloat) -> some View {
        modifier(TeoEmMovimento(movimento: movimento, largura: largura))
    }
}
