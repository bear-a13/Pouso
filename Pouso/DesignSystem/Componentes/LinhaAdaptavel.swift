import SwiftUI

/// Fila de cards lado a lado que vira coluna nos tamanhos de texto de acessibilidade,
/// pra nada cortar com o Dynamic Type no máximo.
struct LinhaAdaptavel<Conteudo: View>: View {
    var espaco: CGFloat = 12
    @ViewBuilder let conteudo: Conteudo
    @Environment(\.dynamicTypeSize) private var tamanho

    var body: some View {
        let layout = tamanho.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: espaco))
            : AnyLayout(HStackLayout(spacing: espaco))
        layout { conteudo }
    }
}

extension View {
    /// Tela fixa que passa a rolar só quando não cabe (texto grande), em vez de cortar com "…".
    func rolaSeNaoCouber() -> some View {
        ViewThatFits(in: .vertical) {
            self
            ScrollView { self }
        }
    }
}

/// Altura das folhas: a do Figma no texto normal; no texto grande de acessibilidade, as maiores.
private struct DetentesAdaptaveis: ViewModifier {
    let normais: Set<PresentationDetent>
    let grandes: Set<PresentationDetent>
    @Environment(\.dynamicTypeSize) private var tamanho

    func body(content: Content) -> some View {
        content.presentationDetents(tamanho.isAccessibilitySize ? grandes : normais)
    }
}

extension View {
    func detentes(_ normais: Set<PresentationDetent>, noTextoGrande grandes: Set<PresentationDetent> = [.large]) -> some View {
        modifier(DetentesAdaptaveis(normais: normais, grandes: grandes))
    }
}
