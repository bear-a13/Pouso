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
                VStack(alignment: .leading, spacing: 4) {
                    Text(total == 1 ? "1 app" : "\(total) apps")
                        .font(.tituloCard)
                    Text("ficam em pausa até a leitura\u{202F}")
                        .font(.teoManuscrito(24))
                    // O iOS não conta pro app o tamanho do nome (privacidade), então o chip não se ajusta ao texto:
                    // com largura fixa, em duas colunas, o nome aparece inteiro.
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)],
                              alignment: .leading, spacing: 8) {
                        ForEach(Array(selecao.applicationTokens), id: \.self) { token in
                            chip { Label(token) }
                        }
                        ForEach(Array(selecao.categoryTokens), id: \.self) { token in
                            chip { Label(token) }
                        }
                    }
                    .padding(.top, 10)
                }
                .foregroundStyle(.freaks8)
                .padding(.horizontal, 22)
                .padding(.vertical, 20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.limaCard, in: .rect(cornerRadius: 28))
            }

            HStack(spacing: 12) {
                Image(systemName: "bolt.fill")
                    .foregroundStyle(.atos)
                Text("Dica: comece com 2 ou 3 apps. Dá pra ajustar depois em Ajustes.")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.texto)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.card, in: .rect(cornerRadius: 24))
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
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.acaoTextoPequeno)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.sobreCor, in: .capsule)
    }
}
