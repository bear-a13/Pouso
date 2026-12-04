import SwiftUI

/// Card colorido com rótulo em caixa alta e miolo claro (O7, Recompensa, Plano concluído).
struct CardConquista: View {
    let rotulo: String
    let icone: String
    let numero: String
    let unidade: String
    let cor: Color
    let miolo: Color

    var body: some View {
        VStack(spacing: 8) {
            Text(rotulo)
                .font(.rotuloCard)
                .tracking(0.5)
                .textCase(.uppercase)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            HStack(spacing: 6) {
                Image(systemName: icone)
                    .font(.title3)
                VStack(alignment: .leading, spacing: 0) {
                    Text(numero)
                        .font(.numeroCard)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(unidade)
                        .font(.rotuloCard)
                        .textCase(.uppercase)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(miolo, in: .rect(cornerRadius: 16))
        }
        .foregroundStyle(.base)
        .padding(.top, 10)
        .padding([.horizontal, .bottom], 6)
        .background(cor, in: .rect(cornerRadius: 22))
        .accessibilityElement(children: .combine)
    }
}
