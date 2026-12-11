import SwiftUI

/// Aviso da Hoje pra quem está sem notificações: os botões da tela de bloqueio dependem delas.
struct AvisoNotificacoes: View {
    let aoAbrirAjustes: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Ative as notificações")
                    .font(.body.weight(.bold))
                    .foregroundStyle(.texto)
                Text("Sem elas, os botões da tela de bloqueio não conseguem abrir o Pouso.")
                    .font(.subheadline)
                    .foregroundStyle(.texto2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)

            Button(action: aoAbrirAjustes) {
                Text("Abrir Ajustes")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.texto)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .frame(minHeight: 44)
                    .background(.fundo, in: .capsule)
            }
            .buttonStyle(.plain)
        }
        .cartao()
    }
}

/// Aviso da Hoje pra quem está sem o Tempo de Uso: sem ele os apps não pausam.
struct AvisoTempoDeUso: View {
    let aoPermitir: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Ative o Tempo de Uso")
                    .font(.body.weight(.bold))
                    .foregroundStyle(.texto)
                Text("Sem ele, não consigo pausar os apps que você escolheu.")
                    .font(.subheadline)
                    .foregroundStyle(.texto2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)

            Button(action: aoPermitir) {
                Text("Permitir acesso")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.texto)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .frame(minHeight: 44)
                    .background(.fundo, in: .capsule)
            }
            .buttonStyle(.plain)
        }
        .cartao()
    }
}

#Preview {
    AvisoNotificacoes {}
        .padding(16)
        .background(.fundo)
}
