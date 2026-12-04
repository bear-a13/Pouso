import SwiftUI

/// O Teo. PROVISÓRIO: um círculo lilás com pássaro até exportarmos as poses do Figma.
/// Quando os assets chegarem, só este arquivo muda.
struct TeoAvatar: View {
    var tamanho: CGFloat = 44

    var body: some View {
        Image(systemName: "bird.fill")
            .resizable()
            .scaledToFit()
            .padding(tamanho * 0.22)
            .foregroundStyle(.base)
            .frame(width: tamanho, height: tamanho)
            .background(.hope, in: .circle)
            .accessibilityLabel("Teo, o pombo do Pouso")
    }
}
