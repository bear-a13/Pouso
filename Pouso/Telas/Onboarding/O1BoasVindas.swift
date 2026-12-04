import SwiftUI

/// O1 · Boas-vindas.
struct O1BoasVindas: View {
    let avancar: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento
    @State private var flutuando = false

    var body: some View {
        TelaOnboarding {
            Teo(pose: .oi, tamanho: 220)
                .offset(y: flutuando ? -8 : 8)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 60)
                .overlay(alignment: .top) {
                    HStack(alignment: .top) {
                        Selo("Pouso", fundo: .atos, cor: .base)
                        Spacer()
                        Text("oi! eu sou o Teo")
                            .font(.teoManuscrito(24))
                            .foregroundStyle(.hojeTexto)
                    }
                    .padding(20)
                }
                .background(.iaSuperficie, in: .rect(cornerRadius: 28))

            VStack(alignment: .leading, spacing: 12) {
                Text("Pare, \(Text("pouse").foregroundStyle(.acaoTexto)) e leia.")
                    .font(.tituloOnboarding)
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
