import SwiftUI

/// Cápsula pra sugestões, horários e apps. Selecionado fica lima.
struct Chip: View {
    let texto: String
    var icone: String?
    var selecionado = false

    var body: some View {
        HStack(spacing: 6) {
            if let icone {
                Image(systemName: icone)
            }
            Text(texto)
        }
        .font(.subheadline.weight(.semibold))
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .foregroundStyle(selecionado ? Color.base : .texto)
        .background(selecionado ? Color.freaks : .card, in: .capsule)
        .accessibilityAddTraits(selecionado ? .isSelected : [])
    }
}

#Preview {
    HStack {
        Chip(texto: "Acordando · 7:00", selecionado: true)
        Chip(texto: "Almoço · 12:30")
        Chip(texto: "Quem eram os samaritanos?", icone: "sparkles")
    }
    .padding(16)
    .background(.fundo)
}
