import SwiftUI

extension View {
    /// Superfície padrão dos cards: fundo `card`, raio 22, respiro de 16.
    /// Pra cards coloridos: .cartao(.limaCard)
    func cartao(_ cor: Color = .card, raio: CGFloat = 22) -> some View {
        padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(cor, in: .rect(cornerRadius: raio))
    }
}

/// Selo pequeno em caixa alta ("LEITURA DE HOJE", "✓ LEITURA FEITA").
struct Selo: View {
    let texto: String

    init(_ texto: String) {
        self.texto = texto
    }

    var body: some View {
        Text(texto)
            .font(.selo)
            .tracking(0.7)
            .textCase(.uppercase)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color.base.opacity(0.12), in: .capsule)
    }
}

#Preview {
    VStack(spacing: 12) {
        Text("Em pausa · 6 apps").cartao()
        Text("6 apps").font(.saudacao).foregroundStyle(.base).cartao(.limaCard)
        Selo("Leitura de hoje").foregroundStyle(.base).padding().background(.atos)
    }
    .padding(16)
    .background(.fundo)
}
