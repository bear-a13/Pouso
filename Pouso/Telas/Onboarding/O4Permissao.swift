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
            Teo(pose: .tranquilo, tamanho: 150)
                .padding(24)
                .frame(maxWidth: .infinity)
                .background(.iaSuperficie, in: .rect(cornerRadius: 28))

            TituloOnboarding(titulo: "Pra pausar seus apps, preciso de uma permissão")

            VStack(alignment: .leading, spacing: 14) {
                ForEach(garantias, id: \.0) { icone, texto in
                    HStack(spacing: 14) {
                        Image(systemName: icone)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.base)
                            .frame(width: 32, height: 32)
                            .background(.freaks, in: .rect(cornerRadius: 8))
                        Text(texto)
                            .font(.corpo)
                            .foregroundStyle(.texto)
                    }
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
