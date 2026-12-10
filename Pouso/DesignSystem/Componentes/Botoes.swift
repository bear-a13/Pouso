import SwiftUI

// Botões do Pouso (seção 7.4). Use assim:
// Button("Continuar") { … }.buttonStyle(.principal)
// Button("Agora não") { … }.buttonStyle(.secundario)

/// Lima, largura total, 56 pt. A ação principal da tela.
struct BotaoPrincipal: ButtonStyle {
    /// Sem raio é cápsula; com raio vira retângulo arredondado (ex.: O7, 62 pt e raio 22).
    var altura: CGFloat = 56
    var raio: CGFloat?

    func makeBody(configuration: Configuration) -> some View {
        BotaoCapsula(configuration: configuration, fundo: .freaks, texto: .base, altura: altura, raio: raio)
    }
}

/// Mesmo tamanho do principal, em cima do card.
struct BotaoSecundario: ButtonStyle {
    var altura: CGFloat = 56
    var raio: CGFloat?

    func makeBody(configuration: Configuration) -> some View {
        BotaoCapsula(configuration: configuration, fundo: .card, texto: .texto, altura: altura, raio: raio)
    }
}

private struct BotaoCapsula: View {
    let configuration: ButtonStyleConfiguration
    let fundo: Color
    let texto: Color
    let altura: CGFloat
    let raio: CGFloat?
    @Environment(\.isEnabled) private var habilitado

    var body: some View {
        configuration.label
            .font(.botao)
            .foregroundStyle(texto)
            // Respiro pro texto grande em 2 linhas; no tamanho normal a altura continua a do Figma.
            .padding(.vertical, 10)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: altura)
            .background(fundo, in: raio.map { AnyShape(.rect(cornerRadius: $0)) } ?? AnyShape(.capsule))
            .opacity(habilitado ? (configuration.isPressed ? 0.8 : 1) : 0.4)
    }
}

extension ButtonStyle where Self == BotaoPrincipal {
    static var principal: BotaoPrincipal { .init() }
    static func principal(altura: CGFloat, raio: CGFloat) -> BotaoPrincipal { .init(altura: altura, raio: raio) }
}

extension ButtonStyle where Self == BotaoSecundario {
    static var secundario: BotaoSecundario { .init() }
    static func secundario(altura: CGFloat, raio: CGFloat) -> BotaoSecundario { .init(altura: altura, raio: raio) }
}

/// Botão redondo de 32 (fechar, + e −). O toque vale 44 × 44, o mínimo do iOS; o visual e o layout continuam em 32.
struct BotaoRedondo: View {
    let simbolo: String
    let rotulo: String
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Image(systemName: simbolo)
                .font(.footnote.weight(.bold))
                .foregroundStyle(.texto)
                .frame(width: 32, height: 32)
                .background(.fundo, in: .circle)
                .padding(6)
                .contentShape(.rect)
                .padding(-6)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(rotulo)
    }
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
