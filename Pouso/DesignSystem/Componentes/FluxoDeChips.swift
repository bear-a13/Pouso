import SwiftUI

/// Coloca chips lado a lado e quebra a linha quando não cabem mais.
struct FluxoDeChips: Layout {
    var espaco: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let linhas = organizar(largura: proposal.width ?? .infinity, subviews: subviews)
        let altura = linhas.map(\.altura).reduce(0, +) + espaco * CGFloat(max(linhas.count - 1, 0))
        let largura = linhas.map(\.largura).max() ?? 0
        return CGSize(width: proposal.width ?? largura, height: altura)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for linha in organizar(largura: bounds.width, subviews: subviews) {
            var x = bounds.minX
            for indice in linha.indices {
                let tamanho = subviews[indice].sizeThatFits(.unspecified)
                subviews[indice].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(tamanho))
                x += tamanho.width + espaco
            }
            y += linha.altura + espaco
        }
    }

    private struct Linha {
        var indices: [Int] = []
        var largura: CGFloat = 0
        var altura: CGFloat = 0
    }

    private func organizar(largura: CGFloat, subviews: Subviews) -> [Linha] {
        var linhas = [Linha()]
        for (indice, subview) in subviews.enumerated() {
            let tamanho = subview.sizeThatFits(.unspecified)
            let extra = linhas[linhas.count - 1].indices.isEmpty ? 0 : espaco
            if linhas[linhas.count - 1].largura + extra + tamanho.width > largura, !linhas[linhas.count - 1].indices.isEmpty {
                linhas.append(Linha())
            }
            let atual = linhas.count - 1
            linhas[atual].largura += (linhas[atual].indices.isEmpty ? 0 : espaco) + tamanho.width
            linhas[atual].altura = max(linhas[atual].altura, tamanho.height)
            linhas[atual].indices.append(indice)
        }
        return linhas
    }
}
