import FamilyControls
import SwiftUI

/// O4 · Permissão do Tempo de Uso.
struct O4Permissao: View {
    let avancar: () -> Void
    @State private var negado = false

    private let garantias = [
        ("lock.fill", "Só pauso os apps que você escolher."),
        ("calendar", "Só no seu horário. Fora dele, tudo normal."),
        ("hand.raised.fill", "Fica tudo no seu iPhone. Ninguém vê o que você usa."),
    ]

    var body: some View {
        TelaOnboarding(passo: PassoOnboarding.permissao.rawValue) {
            Teo(pose: .tranquilo, tamanho: 180)
                .frame(maxWidth: .infinity, minHeight: 210, alignment: .bottom)
                .background(.iaSuperficie, in: .rect(cornerRadius: 28))

            Text("Pra pausar seus apps, preciso de uma permissão")
                .font(.tituloOnboardingMenor)
                .foregroundStyle(.texto)
                .fixedSize(horizontal: false, vertical: true)

            ForEach(garantias, id: \.0) { icone, texto in
                HStack(spacing: 12) {
                    Image(systemName: icone)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.base)
                        .frame(width: 40, height: 40)
                        .background(.freaks, in: .rect(cornerRadius: 12))
                    Text(texto)
                        .font(.callout)
                        .foregroundStyle(.texto)
                }
            }

            if negado {
                Text("Sem essa permissão eu não consigo pausar os apps. Toca de novo pra tentar, tá?")
                    .font(.corpo)
                    .foregroundStyle(.texto2)
            }
        } botoes: {
            Button(negado ? "Tentar de novo" : "Permitir acesso", action: pedir)
                .buttonStyle(.principal)
        }
    }

    private func pedir() {
        Task {
            try? await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            if AuthorizationCenter.shared.authorizationStatus == .approved {
                avancar()
            } else {
                negado = true
            }
        }
    }
}

#Preview {
    NavigationStack { O4Permissao {} }
}
