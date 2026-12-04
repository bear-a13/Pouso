import SwiftUI

// Botões do Pouso (seção 7.4). Use assim:
// Button("Continuar") { … }.buttonStyle(.principal)
// Button("Agora não") { … }.buttonStyle(.secundario)

/// Lima, largura total, 56 pt. A ação principal da tela.
struct BotaoPrincipal: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        BotaoCapsula(configuration: configuration, fundo: .freaks, texto: .base)
    }
}

/// Mesmo tamanho do principal, em cima do card.
struct BotaoSecundario: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        BotaoCapsula(configuration: configuration, fundo: .card, texto: .texto)
    }
}

private struct BotaoCapsula: View {
    let configuration: ButtonStyleConfiguration
    let fundo: Color
    let texto: Color
    @Environment(\.isEnabled) private var habilitado

    var body: some View {
        configuration.label
            .font(.botao)
            .foregroundStyle(texto)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(fundo, in: .capsule)
            .opacity(habilitado ? (configuration.isPressed ? 0.8 : 1) : 0.4)
    }
}

extension ButtonStyle where Self == BotaoPrincipal {
    static var principal: BotaoPrincipal { .init() }
}

extension ButtonStyle where Self == BotaoSecundario {
    static var secundario: BotaoSecundario { .init() }
}

#Preview {
    VStack(spacing: 12) {
        Button("Bora começar") {}.buttonStyle(.principal)
        Button("Agora não") {}.buttonStyle(.secundario)
        Button("Continuar") {}.buttonStyle(.principal).disabled(true)
    }
    .padding(16)
    .background(.fundo)
}
