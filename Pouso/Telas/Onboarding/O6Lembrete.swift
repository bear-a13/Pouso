import SwiftUI

/// O6 · Lembrete diário.
struct O6Lembrete: View {
    let avancar: () -> Void
    @State private var ajustes = Ajustes.shared

    var body: some View {
        TelaOnboarding(passo: PassoOnboarding.lembrete.rawValue) {
            TituloOnboarding(titulo: "Eu te aviso na hora")

            VStack(alignment: .leading, spacing: 14) {
                Text("\(ajustes.diasTexto) às \(ajustes.horarioTexto)\u{202F}")
                    .font(.teoManuscrito(26))
                    .foregroundStyle(.atos2)

                // Prévia da notificação.
                HStack(spacing: 12) {
                    Teo(pose: .icone, tamanho: 40)
                        .clipShape(.rect(cornerRadius: 9))
                    VStack(alignment: .leading, spacing: 1) {
                        HStack(alignment: .top, spacing: 6) {
                            Text("Hora do pouso").font(.subheadline.weight(.semibold))
                            Spacer(minLength: 0)
                            Text("agora").font(.footnote).foregroundStyle(.texto2)
                        }
                        Text("João 1 te espera. \(tempoDeJoao1)")
                            .font(.subheadline)
                    }
                    .foregroundStyle(.texto)
                }
                .padding(14)
                .background(.fundo, in: .rect(cornerRadius: 22))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity, minHeight: 300, maxHeight: 300, alignment: .topLeading)
            // O Teo lendo no canto de baixo, cortado pela borda do card.
            .overlay(alignment: .bottomTrailing) {
                Teo(pose: .lendo, tamanho: 150)
                    .offset(x: -10, y: 36)
            }
            .background(.iaSuperficie)
            .clipShape(.rect(cornerRadius: 28))

            Text("Um lembrete por dia, no seu horário. Nada de spam.")
                .font(.corpo)
                .foregroundStyle(.texto2)
        } botoes: {
            Button("Agora não", action: semLembrete)
                .font(.headline)
                .foregroundStyle(.texto2)
                .frame(minHeight: 44)
            Button("Ativar lembrete", action: ativar)
                .buttonStyle(.principal)
        }
    }

    /// O tempo que a prévia anuncia é o mesmo da notificação de verdade.
    private var tempoDeJoao1: String {
        let minutos = Plano.minutos([1], livro: "JHN")
        return minutos == 1 ? "É só 1 minuto." : "São só \(minutos) minutos."
    }

    /// Sem lembrete, mas com a permissão: os botões da tela de bloqueio chegam por notificação.
    private func semLembrete() {
        Task {
            ajustes.lembreteAtivo = false
            _ = await Notificacoes.pedirPermissao()
            avancar()
        }
    }

    private func ativar() {
        Task {
            ajustes.lembreteAtivo = await Notificacoes.pedirPermissao()
            avancar()
        }
    }
}

#Preview {
    NavigationStack { O6Lembrete {} }
}
