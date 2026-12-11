import SwiftUI

// Tela 5c: versão da Bíblia (sheet). Almeida ou Bíblia Livre; KJV e NVI entram quando estiverem prontas.
struct VersaoBiblia: View {
    @State private var ajustes = Ajustes.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            CabecalhoSheet(titulo: "Versão da Bíblia", subtitulo: "Almeida ou Bíblia Livre.")

            VStack(spacing: 0) {
                versao(.almeida, detalhe: "português · domínio público · ortografia atualizada")
                divisoria
                versao(.livre, detalhe: "português atual · uso livre com crédito")
            }
            .background(.fundo, in: .rect(cornerRadius: 20))

            // Crédito pedido pela licença da Bíblia Livre.
            Text("Bíblia Livre © Diego Santos, Mario Sérgio e Marco Teles · Creative Commons Atribuição 3.0 Brasil")
                .font(.caption)
                .foregroundStyle(.texto2)
        }
        .foregroundStyle(.texto)
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .rolaSeNaoCouber()
        .frame(maxHeight: .infinity, alignment: .top)
        .detentes([.height(320)])
        .presentationBackground(.card)
    }

    private func versao(_ versao: Biblia.Versao, detalhe: String) -> some View {
        Button {
            ajustes.versaoBiblia = versao.rawValue
            Notificacoes.reagendar() // o versículo do dia vem na versão escolhida
        } label: {
            Linha(nome: versao.nome, detalhe: detalhe,
                  escolhida: ajustes.versaoBiblia == versao.rawValue)
        }
        .buttonStyle(.plain)
    }

    private var divisoria: some View {
        Rectangle().fill(.sobreposicao).frame(height: 1)
    }
}

private struct Linha: View {
    let nome: String
    let detalhe: String
    let escolhida: Bool

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(nome).font(.headline)
                Text(detalhe).font(.footnote).foregroundStyle(.texto2)
            }
            Spacer(minLength: 0)
            if escolhida {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.base, .freaks)
            } else {
                Image(systemName: "circle")
                    .font(.title2)
                    .foregroundStyle(.texto2)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(escolhida ? .isSelected : [])
    }
}

#Preview {
    Color.fundo.sheet(isPresented: .constant(true)) { VersaoBiblia() }
}
