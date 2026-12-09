import SwiftUI

/// O1 · Boas-vindas.
struct O1BoasVindas: View {
    let avancar: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento
    @State private var flutuando = false

    var body: some View {
        TelaOnboarding(espaco: 24) {
            // Herói: o Teo flutuando, com o "oi!" escrito à mão no alto, à direita.
            Teo(pose: .oi, tamanho: 290)
                .movimento(.flutuando, largura: 290)
                .offset(y: flutuando ? -8 : 8)
                .frame(maxWidth: .infinity, minHeight: 420, alignment: .bottom)
                .overlay(alignment: .topTrailing) {
                    Text("oi! eu sou o Teo")
                        .font(.teoManuscrito(28))
                        .foregroundStyle(.texto)
                        .padding(.top, 96)
                }

            VStack(alignment: .leading, spacing: 8) {
                Text("Pare, \(Text("pouse").foregroundStyle(.acaoTexto)) e leia.")
                    .font(.tituloBoasVindas)
                    .foregroundStyle(.texto)
                Text("Todo dia, no seu horário, eu pauso os apps que distraem até você ler um capítulo. Uns 5 minutos.")
                    .font(.corpo)
                    .foregroundStyle(.texto2)
            }
        } botoes: {
            Button("Bora começar", action: avancar)
                .buttonStyle(.principal)
        }
        .onAppear {
            guard !reduzirMovimento else { return }
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                flutuando = true
            }
        }
    }
}

#Preview {
    NavigationStack { O1BoasVindas {} }
}
