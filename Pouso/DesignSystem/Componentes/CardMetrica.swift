import SwiftUI

/// Card de métrica pequeno do Hoje: ícone + rótulo, valor grande e legenda (ou barra de progresso).
/// Ex.: "🔒 Em pausa · 6 apps · voltam depois da leitura", "📖 Plano · João · 3 de 21" + barra.
struct CardMetrica: View {
    let icone: String
    var corIcone: Color = .texto2
    let rotulo: String
    let valor: String
    var legenda: String?
    /// 0…1. Se tiver, mostra a barra lima no lugar da legenda.
    var progresso: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                Image(systemName: icone).foregroundStyle(corIcone)
                Text(rotulo).foregroundStyle(.texto2)
            }
            .font(.footnote.weight(.medium))

            Text(valor)
                .font(.saudacao)
                .foregroundStyle(.texto)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            if let progresso {
                GeometryReader { geo in
                    Capsule().fill(.trilho)
                        .overlay(alignment: .leading) {
                            Capsule().fill(.progresso).frame(width: geo.size.width * min(max(progresso, 0), 1))
                        }
                }
                .frame(height: 6)
                .padding(.top, 6)
            } else if let legenda {
                Text(legenda)
                    .font(.caption)
                    .foregroundStyle(.texto2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.card, in: .rect(cornerRadius: 24))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HStack(spacing: 12) {
        CardMetrica(icone: "lock.fill", corIcone: .acaoTexto, rotulo: "Em pausa", valor: "6 apps",
                    legenda: "voltam depois da leitura")
        CardMetrica(icone: "book.fill", rotulo: "Plano · João", valor: "3 de 21", progresso: 3 / 21)
    }
    .padding(16)
    .background(.fundo)
}
