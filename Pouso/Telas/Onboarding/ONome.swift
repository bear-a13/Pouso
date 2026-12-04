import SwiftUI

/// Nome · entre a O1 e a O2 (o nome aparece no Hoje, no bloqueio e na O7).
struct ONome: View {
    let avancar: () -> Void
    @State private var ajustes = Ajustes.shared
    @FocusState private var focado: Bool

    var body: some View {
        TelaOnboarding(passo: PassoOnboarding.nome.rawValue) {
            TituloOnboarding(titulo: "Como posso te chamar?", anotacao: "só o primeiro nome tá ótimo")

            TextField("Seu nome", text: $ajustes.nome)
                .font(.saudacao)
                .foregroundStyle(.texto)
                .textContentType(.givenName)
                .textInputAutocapitalization(.words)
                .submitLabel(.continue)
                .focused($focado)
                .onSubmit { if podeContinuar { avancar() } }
                .padding(18)
                .background(.card, in: .rect(cornerRadius: 22))
        } botoes: {
            Button("Continuar", action: avancar)
                .buttonStyle(.principal)
                .disabled(!podeContinuar)
        }
        .onAppear { focado = true }
    }

    private var podeContinuar: Bool {
        !ajustes.nome.trimmingCharacters(in: .whitespaces).isEmpty
    }
}

#Preview {
    NavigationStack { ONome {} }
}
