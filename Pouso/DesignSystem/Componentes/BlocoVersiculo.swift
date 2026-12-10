import SwiftUI

/// Versículo marcado: barra colorida à esquerda, texto em serifa e a referência.
/// (9b "VERSÍCULO MARCADO" e tela 7.) Versículos seguidos da mesma cor viram um bloco só.
struct BlocoVersiculo: View {
    let texto: String
    let referencia: String
    var cor: Color = .freaks

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            RoundedRectangle(cornerRadius: 2)
                .fill(cor)
                .frame(width: 3)
            VStack(alignment: .leading, spacing: 6) {
                Text(texto)
                    .font(.custom(Fonte.sourceSerif, size: 18, relativeTo: .body))
                    .lineSpacing(4)
                    .foregroundStyle(.texto)
                    .fixedSize(horizontal: false, vertical: true)
                Text(referencia)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.texto2)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    /// Junta os marcados de um capítulo em blocos (seguidos e da mesma cor).
    static func blocos(_ marcados: [VersiculoMarcado]) -> [(id: Int, versiculos: [Int], texto: String, referencia: String, cor: Color)] {
        guard let primeiro = marcados.first else { return [] }
        let versos = Biblia.capitulo(primeiro.livro, primeiro.capitulo)
        var grupos: [[VersiculoMarcado]] = []
        for marca in marcados.sorted(by: { $0.versiculo < $1.versiculo }) {
            if let ultimo = grupos.last?.last, ultimo.versiculo + 1 == marca.versiculo, ultimo.cor == marca.cor {
                grupos[grupos.count - 1].append(marca)
            } else {
                grupos.append([marca])
            }
        }
        return grupos.map { grupo in
            let numeros = grupo.map(\.versiculo)
            let texto = numeros.compactMap { versos.indices.contains($0 - 1) ? versos[$0 - 1] : nil }.joined(separator: " ")
            let ref = "\(Biblia.referencia(primeiro.livro, primeiro.capitulo, versiculos: numeros)) · \(Biblia.versao)"
            return (numeros[0], numeros, texto, ref, grupo[0].cor.cor)
        }
    }
}
