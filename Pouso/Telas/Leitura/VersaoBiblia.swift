import SwiftUI

// Tela 5c: versão da Bíblia (sheet). Por enquanto só a Almeida; KJV e NVI ficam "em breve".
struct VersaoBiblia: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CabecalhoSheet(titulo: "Versão da Bíblia")
            Text("Por enquanto, a Almeida. As outras chegam quando a licença sair.")
                .font(.subheadline)
                .foregroundStyle(.texto2)

            VStack(spacing: 0) {
                Linha(nome: "Almeida", detalhe: "português · domínio público", estado: .escolhida)
                Divider().overlay(.linha)
                Linha(nome: "KJV", detalhe: "inglês · domínio público", estado: .emBreve)
                Divider().overlay(.linha)
                Linha(nome: "NVI", detalhe: "português · licença em andamento", estado: .emBreve)
            }
            .padding(.horizontal, 16)
            .background(.fundo.opacity(0.5), in: .rect(cornerRadius: 18))
            .padding(.top, 8)
        }
        .foregroundStyle(.texto)
        .padding(20)
        .presentationDetents([.medium])
        .presentationBackground(.card)
    }
}

private struct Linha: View {
    enum Estado { case escolhida, emBreve }

    let nome: String
    let detalhe: String
    let estado: Estado

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(nome).font(.headline)
                Text(detalhe).font(.footnote).foregroundStyle(.texto2)
            }
            Spacer()
            switch estado {
            case .escolhida:
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.base, .freaks)
            case .emBreve:
                Text("em breve")
                    .font(.legenda)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.linha, in: .capsule)
            }
        }
        .padding(.vertical, 14)
        .opacity(estado == .emBreve ? 0.5 : 1)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    Color.fundo.sheet(isPresented: .constant(true)) { VersaoBiblia() }
}
