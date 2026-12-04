import SwiftUI

/// O6 · Lembrete diário.
struct O6Lembrete: View {
    let avancar: () -> Void
    @State private var ajustes = Ajustes.shared

    var body: some View {
        TelaOnboarding(passo: PassoOnboarding.lembrete.rawValue) {
            TituloOnboarding(titulo: "Eu te aviso na hora")

            VStack(alignment: .leading, spacing: 16) {
                Text("\(ajustes.diasTexto) às \(ajustes.horarioTexto)")
                    .font(.teoManuscrito(24))
                    .foregroundStyle(.hojeTexto)

                // Prévia da notificação.
                HStack(alignment: .top, spacing: 12) {
                    Teo(pose: .icone, tamanho: 38)
                        .clipShape(.rect(cornerRadius: 9))
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text("Hora do pouso").font(.subheadline.weight(.semibold))
                            Spacer()
                            Text("agora").font(.legenda).foregroundStyle(.texto2)
                        }
                        Text("João 1 te espera. São só 5 minutos.")
                            .font(.subheadline)
                    }
                    .foregroundStyle(.texto)
                }
                .padding(14)
                .background(.fundo, in: .rect(cornerRadius: 20))

                HStack {
                    Spacer()
                    Teo(pose: .lendo, tamanho: 110)
                }
            }
            .padding(20)
            .background(.iaSuperficie, in: .rect(cornerRadius: 28))

            Text("Um lembrete por dia, no seu horário. Nada de spam.")
                .font(.corpo)
                .foregroundStyle(.texto2)
        } botoes: {
            Button("Agora não", action: avancar)
                .font(.botao)
                .foregroundStyle(.texto2)
                .frame(minHeight: 44)
            Button("Ativar lembrete", action: ativar)
                .buttonStyle(.principal)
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
