import SwiftUI

/// O2 · Sua leitura. O nível ajusta o tom do Teo e as sugestões depois.
struct O2Leitura: View {
    let avancar: () -> Void
    @State private var ajustes = Ajustes.shared

    private let opcoes: [(Ajustes.Nivel, String, String)] = [
        (.comecando, "Tô começando agora", "Nunca consegui ler com constância"),
        (.asVezes, "Leio às vezes, mas paro", "Começo bem e depois some"),
        (.sempre, "Leio sempre", "Quero manter o ritmo"),
    ]

    var body: some View {
        TelaOnboarding(passo: PassoOnboarding.leitura.rawValue) {
            TituloOnboarding(titulo: "Como anda sua leitura da Bíblia?", anotacao: "sem resposta certa, tá?")

            VStack(spacing: 12) {
                ForEach(opcoes, id: \.0) { nivel, titulo, detalhe in
                    OpcaoSelecionavel(titulo: titulo, detalhe: detalhe, selecionada: ajustes.nivel == nivel) {
                        ajustes.nivel = nivel
                    }
                }
            }
        } botoes: {
            Button("Continuar", action: avancar)
                .buttonStyle(.principal)
                .disabled(ajustes.nivel == nil)
        }
    }
}

#Preview {
    NavigationStack { O2Leitura {} }
}
