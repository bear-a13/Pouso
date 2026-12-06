import SwiftUI

/// Linha de opção (O2, E6). Selecionada fica lima com check.
struct OpcaoSelecionavel: View {
    let titulo: String
    let detalhe: String
    let selecionada: Bool
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(titulo).font(.opcao)
                    Text(detalhe).font(.callout)
                        .foregroundStyle(selecionada ? Color.base : .texto2)
                }
                Spacer(minLength: 0)
                if selecionada {
                    Image(systemName: "checkmark")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(.acaoTexto)
                        .frame(width: 28, height: 28)
                        .background(.sobreCor, in: .circle)
                } else {
                    Circle()
                        .strokeBorder(.texto2, lineWidth: 2)
                        .frame(width: 28, height: 28)
                }
            }
            .foregroundStyle(selecionada ? Color.base : .texto)
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selecionada ? Color.freaks : .card, in: .rect(cornerRadius: 24))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selecionada ? .isSelected : [])
    }
}
