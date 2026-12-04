import FamilyControls
import SwiftUI

/// O5 · Escolha dos apps que ficam em pausa.
struct O5Apps: View {
    let avancar: () -> Void
    @State private var selecao = Pausa.selecao
    @State private var mostrarPicker = false

    var body: some View {
        TelaOnboarding(passo: PassoOnboarding.apps.rawValue) {
            TituloOnboarding(titulo: "O que mais te puxa pro celular?", anotacao: "pode escolher quantos quiser")

            if total > 0 {
                VStack(alignment: .leading, spacing: 12) {
                    Text(total == 1 ? "1 app" : "\(total) apps")
                        .font(.tituloCelebracao)
                    Text("ficam em pausa até a leitura")
                        .font(.teoManuscrito(22))
                    FluxoDeChips {
                        ForEach(Array(selecao.applicationTokens), id: \.self) { token in
                            chip { Label(token) }
                        }
                        ForEach(Array(selecao.categoryTokens), id: \.self) { token in
                            chip { Label(token) }
                        }
                    }
                }
                .foregroundStyle(.base)
                .padding(4)
                .cartao(.limaCard)
            }

            HStack(spacing: 12) {
                Image(systemName: "bolt.fill")
                    .foregroundStyle(.hojeTexto)
                Text("Dica: comece com 2 ou 3 apps. Dá pra ajustar depois em Ajustes.")
                    .font(.subheadline)
                    .foregroundStyle(.texto)
            }
            .cartao()
        } botoes: {
            Button("Mudar escolha") { mostrarPicker = true }
                .buttonStyle(.secundario)
            Button("Continuar", action: avancar)
                .buttonStyle(.principal)
                .disabled(total == 0)
        }
        .familyActivityPicker(isPresented: $mostrarPicker, selection: $selecao)
        .onChange(of: selecao) { Pausa.selecao = selecao }
        .onAppear {
            // Na primeira vez, abre a lista da Apple antes de mostrar o card.
            if total == 0 { mostrarPicker = true }
        }
    }

    private var total: Int {
        selecao.applicationTokens.count + selecao.categoryTokens.count
    }

    private func chip(@ViewBuilder _ conteudo: () -> some View) -> some View {
        conteudo()
            .labelStyle(.titleAndIcon)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.acaoTexto)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(.sobreCor, in: .capsule)
    }
}
