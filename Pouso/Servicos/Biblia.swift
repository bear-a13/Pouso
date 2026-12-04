import Foundation

/// Um livro da Bíblia. `capitulos[0][0]` é o capítulo 1, versículo 1.
struct Livro: Decodable, Identifiable {
    let codigo: String      // "JHN"
    let nome: String        // "João"
    let abreviacao: String  // "Jo"
    let testamento: String  // "antigo" ou "novo"
    let capitulos: [[String]]

    var id: String { codigo }
}

/// O texto bíblico embarcado: Almeida 1911 (domínio público).
/// Fonte: github.com/damarals/biblias (data/canonical/ALM1911, licença MIT).
enum Biblia {
    static let versao = "Almeida"

    /// Os 66 livros, carregados uma vez só (o arquivo tem 4 MB).
    static let livros: [Livro] = {
        guard let url = Bundle.main.url(forResource: "almeida1911", withExtension: "json"),
              let dados = try? Data(contentsOf: url),
              let arquivo = try? JSONDecoder().decode(Arquivo.self, from: dados)
        else { return [] }
        return arquivo.livros
    }()

    static func livro(_ codigo: String) -> Livro? {
        livros.first { $0.codigo == codigo }
    }

    /// Versículos de um capítulo (o índice 0 é o versículo 1). Vazio se não existir.
    static func capitulo(_ codigo: String, _ numero: Int) -> [String] {
        guard let livro = livro(codigo), livro.capitulos.indices.contains(numero - 1) else { return [] }
        return livro.capitulos[numero - 1]
    }

    /// Trecho de um capítulo, com o número de cada versículo. Usado pelo Teo pra citar certo.
    static func trecho(_ codigo: String, _ capitulo: Int, de inicio: Int, ate fim: Int) -> [(numero: Int, texto: String)] {
        let versiculos = Self.capitulo(codigo, capitulo)
        guard !versiculos.isEmpty else { return [] }
        let de = max(inicio, 1), ate = min(fim, versiculos.count)
        guard de <= ate else { return [] }
        return (de...ate).map { ($0, versiculos[$0 - 1]) }
    }

    private struct Arquivo: Decodable {
        let livros: [Livro]
    }
}
