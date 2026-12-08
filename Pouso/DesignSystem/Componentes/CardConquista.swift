import SwiftUI

/// Card colorido com rótulo em caixa alta e miolo claro (O7, Recompensa, Plano concluído).
struct CardConquista: View {
    let rotulo: String
    let icone: String
    let numero: String
    let unidade: String
    let cor: Color
    let miolo: Color
    /// Cor do ícone, número e unidade no miolo (tom escuro da mesma cor: atos7, hope6, freaks7).
    var tinta: Color

    var body: some View {
        VStack(spacing: 0) {
            Text(rotulo)
                .font(.rotuloCard)
                .tracking(0.48)
                .foregroundStyle(tinta)

                .textCase(.uppercase)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(minHeight: 34)

            HStack(spacing: 6) {
                Image(systemName: icone)
                    .font(.title3)
                VStack(alignment: .leading, spacing: 0) {
                    Text(numero)
                        .font(.numeroCard)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(unidade)
                        .font(.custom(Fonte.bricolageExtraBold, size: 10, relativeTo: .caption2))
                        .tracking(0.4)
                        .textCase(.uppercase)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .foregroundStyle(tinta)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, minHeight: 76)
            .background(miolo, in: .rect(cornerRadius: 18))
        }
        .foregroundStyle(.base)
        .padding([.horizontal, .bottom], 5)
        .background(cor, in: .rect(cornerRadius: 22))
        .accessibilityElement(children: .combine)
    }
}
