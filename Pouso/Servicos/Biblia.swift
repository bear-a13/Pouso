import Foundation

/// Um livro da Bíblia. `capitulos[0][0]` é o capítulo 1, versículo 1.
struct Livro: Decodable, Identifiable {
    let codigo: String      // "JHN"
    let nome: String        // "João"
    let abreviacao: String  // "Jo"
    let testamento: String  // "antigo" ou "novo"
    let capitulos: [[String]]
    /// Título, versículo em destaque e fala do Teo de cada capítulo. Por enquanto só João tem.
    let guia: [Guia]?

    var id: String { codigo }
}

/// O que o app mostra sobre um capítulo, sem depender da IA.
struct Guia: Decodable {
    let capitulo: Int
    let titulo: String       // "Jesus e a mulher samaritana" (tela de leitura)
    let tituloCurto: String  // "A mulher samaritana" (card do Hoje)
    let destaque: Destaque   // versículo em serifa no card
    let teo: String          // fala do Teo no Hoje
    let teoAmanha: String?   // fala do Teo no Hoje da véspera (2b): "Mandou bem! Amanhã…"
    let notaTeo: String?     // nota do Teo no Registro do dia (9b)
    let perguntas: [String]? // 3 perguntas sugeridas pro Teo (6 e 10)
    let contexto: Contexto?  // contexto pronto, pra quando não tem Apple Intelligence (E4)

    struct Contexto: Decodable {
        let topicos: [String]
        let referencia: String   // "João 4.6–9"
    }

    struct Destaque: Decodable {
        let versiculo: Int
        let texto: String
    }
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

    /// O guia do capítulo (título, destaque, fala do Teo), se existir.
    static func guia(_ codigo: String, _ capitulo: Int) -> Guia? {
        livro(codigo)?.guia?.first { $0.capitulo == capitulo }
    }

    /// "João 4.14–15, 18": versículos seguidos viram intervalo.
    static func referencia(_ codigo: String, _ capitulo: Int, versiculos: some Collection<Int>) -> String {
        let nome = livro(codigo)?.nome ?? ""
        let numeros = versiculos.sorted()
        guard !numeros.isEmpty else { return "\(nome) \(capitulo)" }
        var partes: [String] = []
        var inicio = numeros[0], fim = numeros[0]
        for n in numeros.dropFirst() {
            if n == fim + 1 { fim = n; continue }
            partes.append(inicio == fim ? "\(inicio)" : "\(inicio)–\(fim)")
            inicio = n; fim = n
        }
        partes.append(inicio == fim ? "\(inicio)" : "\(inicio)–\(fim)")
        return "\(nome) \(capitulo).\(partes.joined(separator: ", "))"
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
