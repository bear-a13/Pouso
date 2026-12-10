import SwiftUI

// Tela 5c: versão da Bíblia (sheet). Almeida ou Bíblia Livre; KJV e NVI ficam "em breve".
struct VersaoBiblia: View {
    @State private var ajustes = Ajustes.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            CabecalhoSheet(titulo: "Versão da Bíblia",
                           subtitulo: "Almeida ou Bíblia Livre. As outras chegam quando a licença sair.")

            VStack(spacing: 0) {
                versao(.almeida, detalhe: "português · domínio público · ortografia atualizada")
                divisoria
                versao(.livre, detalhe: "português atual · uso livre com crédito")
                divisoria
                Linha(nome: "KJV", detalhe: "inglês · domínio público", estado: .emBreve)
                divisoria
                Linha(nome: "NVI", detalhe: "português · licença em andamento", estado: .emBreve)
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
        .detentes([.height(450)])
        .presentationBackground(.card)
    }

    private func versao(_ versao: Biblia.Versao, detalhe: String) -> some View {
        Button {
            ajustes.versaoBiblia = versao.rawValue
            Notificacoes.reagendar() // o versículo do dia vem na versão escolhida
        } label: {
            Linha(nome: versao.nome, detalhe: detalhe,
                  estado: ajustes.versaoBiblia == versao.rawValue ? .escolhida : .disponivel)
        }
        .buttonStyle(.plain)
    }

    private var divisoria: some View {
        Rectangle().fill(.sobreposicao).frame(height: 1)
    }
}

private struct Linha: View {
    enum Estado { case escolhida, disponivel, emBreve }

    let nome: String
    let detalhe: String
    let estado: Estado

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(nome).font(.headline)
                Text(detalhe).font(.footnote).foregroundStyle(.texto2)
            }
            .opacity(estado == .emBreve ? 0.55 : 1)
            Spacer(minLength: 0)
            switch estado {
            case .escolhida:
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.base, .freaks)
            case .disponivel:
                Image(systemName: "circle")
                    .font(.title2)
                    .foregroundStyle(.texto2)
            case .emBreve:
                Text("em breve")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.texto2)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.card, in: .capsule)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(estado == .escolhida ? .isSelected : [])
    }
}

#Preview {
    Color.fundo.sheet(isPresented: .constant(true)) { VersaoBiblia() }
}
