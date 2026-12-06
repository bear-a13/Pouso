import SwiftUI

// Tela 5c: versão da Bíblia (sheet). Por enquanto só a Almeida; KJV e NVI ficam "em breve".
struct VersaoBiblia: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            CabecalhoSheet(titulo: "Versão da Bíblia",
                           subtitulo: "Por enquanto, a Almeida. As outras chegam quando a licença sair.")

            VStack(spacing: 0) {
                Linha(nome: "Almeida", detalhe: "português · domínio público", estado: .escolhida)
                divisoria
                Linha(nome: "KJV", detalhe: "inglês · domínio público", estado: .emBreve)
                divisoria
                Linha(nome: "NVI", detalhe: "português · licença em andamento", estado: .emBreve)
            }
            .background(.fundo, in: .rect(cornerRadius: 20))
        }
        .foregroundStyle(.texto)
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(370)])
        .presentationBackground(.card)
    }

    private var divisoria: some View {
        Rectangle().fill(.sobreposicao).frame(height: 1)
    }
}

private struct Linha: View {
    enum Estado { case escolhida, emBreve }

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
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    Color.fundo.sheet(isPresented: .constant(true)) { VersaoBiblia() }
}
