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

/// O texto bíblico embarcado, em duas versões (a escolhida fica nos Ajustes, tela 5c):
/// - Almeida 1911 (domínio público). Fonte: github.com/damarals/biblias (data/canonical/ALM1911, licença MIT).
/// - Bíblia Livre (© Diego Santos, Mario Sérgio e Marco Teles, Creative Commons Atribuição 3.0 Brasil).
///   Fonte: ebible.org (porbr2018). O texto não foi alterado, só convertido pro formato do app.
enum Biblia {
    enum Versao: String, CaseIterable, Identifiable {
        case almeida, livre

        var id: String { rawValue }
        var nome: String {
            switch self {
            case .almeida: "Almeida"
            case .livre: "Bíblia Livre"
            }
        }
        fileprivate var arquivo: String {
            switch self {
            case .almeida: "almeida1911"
            case .livre: "biblialivre"
            }
        }
    }

    static var versaoAtual: Versao { Versao(rawValue: Ajustes.shared.versaoBiblia) ?? .almeida }
    static var versao: String { versaoAtual.nome }

    /// Os 66 livros da versão escolhida. Cada arquivo tem 4 MB e só é carregado quando usado.
    static var livros: [Livro] { versaoAtual == .livre ? livre : almeida }

    private static let almeida = carregar(.almeida)
    private static let livre = carregar(.livre)

    private static func carregar(_ versao: Versao) -> [Livro] {
        guard let url = Bundle.main.url(forResource: versao.arquivo, withExtension: "json"),
              let dados = try? Data(contentsOf: url),
              let arquivo = try? JSONDecoder().decode(Arquivo.self, from: dados)
        else { return [] }
        return arquivo.livros
    }

    static func livro(_ codigo: String) -> Livro? {
        livros.first { $0.codigo == codigo }
    }

    /// Versículos de um capítulo (o índice 0 é o versículo 1). Vazio se não existir.
    static func capitulo(_ codigo: String, _ numero: Int) -> [String] {
        guard let livro = livro(codigo), livro.capitulos.indices.contains(numero - 1) else { return [] }
        return livro.capitulos[numero - 1]
    }

    /// O guia do capítulo (título, destaque, fala do Teo), se existir.
    /// Os guias estão só no arquivo da Almeida e valem pras duas versões.
    static func guia(_ codigo: String, _ capitulo: Int) -> Guia? {
        almeida.first { $0.codigo == codigo }?.guia?.first { $0.capitulo == capitulo }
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

    // MARK: Busca na Bíblia inteira (usada pelo Teo)

    /// Um versículo achado na busca.
    struct Achado {
        let codigo: String
        let nome: String
        let capitulo: Int
        let versiculo: Int
        let texto: String
    }

    /// Texto sem acento e em minúsculas, pra "sarca" achar "sarça".
    nonisolated static func dobrar(_ texto: String) -> String {
        texto.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "pt_BR"))
    }

    /// Chave pra comparar com a grafia antiga: sem acento, sem "h", "y" vira "i" e sem letra dobrada.
    /// "Abraão" e "Abrahão" viram "abrao"; "falou" e "fallou" viram "falou".
    nonisolated static func chave(_ texto: String) -> String {
        dobrar(texto)
            .replacingOccurrences(of: "h", with: "")
            .replacingOccurrences(of: "y", with: "i")
            .replacing(/(.)\1/) { String($0.1) }
    }

    /// Palavras que não ajudam a achar versículo ("por que", "quem", "oi teo").
    nonisolated static let palavrasComuns: Set<String> = Set("""
        que por com uma uns umas dos das nos nas pra para era sou ser foi tem ter vai oi teo tudo bem ate \
        passa passar mais menos ainda entao gente quem porque qual quais como onde quando sobre isso esse \
        essa este esta aqui tanto muito eles elas voce significa sera foram falou disse dizer explica \
        explicar quer queria acontece aconteceu sabe nao sim mas ele ela eles seu sua meu tua teu lhe \
        lhes
        """.split(whereSeparator: \.isWhitespace).map { chave(String($0)) })

    /// Versículos do capítulo que têm palavras da pergunta, do mais pro menos parecido.
    /// Palavra rara no capítulo ("Abraão") pesa mais que palavra comum ("Jesus").
    static func versiculos(_ codigo: String, _ capitulo: Int, sobre pergunta: String, limite: Int = 5) -> [Int] {
        let versiculos = Self.capitulo(codigo, capitulo).map(chave)
        let palavras = Set(chave(pergunta).split { !$0.isLetter }.map(String.init)
            .filter { $0.count >= 3 && !palavrasComuns.contains($0) }
            .map { String($0.prefix(6)) })
        var pontos = Array(repeating: 0.0, count: versiculos.count)
        for palavra in palavras {
            let comElas = versiculos.indices.filter { versiculos[$0].contains(palavra) }
            guard !comElas.isEmpty, comElas.count <= versiculos.count / 2 else { continue }
            for i in comElas { pontos[i] += 1 / Double(comElas.count) }
        }
        return pontos.indices.filter { pontos[$0] > 0 }
            .sorted { pontos[$0] > pontos[$1] }
            .prefix(limite)
            .map { $0 + 1 }
    }

    /// Todos os versículos já na forma de chave, montado na primeira busca de cada versão.
    private static var indice: [Linha] { versaoAtual == .livre ? indiceLivre : indiceAlmeida }
    private static let indiceAlmeida = indexar(almeida)
    private static let indiceLivre = indexar(livre)
    private typealias Linha = (livro: Int, capitulo: Int, versiculo: Int, texto: String)

    private static func indexar(_ livros: [Livro]) -> [Linha] {
        var linhas: [Linha] = []
        for (l, livro) in livros.enumerated() {
            for (c, capitulo) in livro.capitulos.enumerated() {
                for (v, texto) in capitulo.enumerated() {
                    linhas.append((l, c + 1, v + 1, chave(texto)))
                }
            }
        }
        return linhas
    }

    /// Livro pelo nome ou abreviação, sem ligar pra acento ("isaias", "Is").
    static func livro(nome: String) -> Livro? {
        let procurado = dobrar(nome.trimmingCharacters(in: .whitespaces))
        return livros.first { dobrar($0.nome) == procurado || dobrar($0.abreviacao) == procurado }
    }

    /// Versículos que têm o termo (sem acento, sem maiúscula), na ordem da Bíblia. Pro Teo, no máximo um por livro
    /// (pra "eis-me aqui" trazer Abraão, Moisés e Samuel, e não três vezes Gênesis 22); a busca da aba Bíblia traz todos.
    /// A Almeida 1911 tem grafia antiga: a chave resolve "Abrahão", mas "Goliath" ainda não acha "Golias".
    static func buscar(_ termo: String, limite: Int = 3, umPorLivro: Bool = true) -> [Achado] {
        let procurado = chave(termo.trimmingCharacters(in: .whitespacesAndNewlines))
        guard procurado.count >= 3 else { return [] }
        let livros = livros
        var achados: [Achado] = []
        for linha in indice where linha.texto.contains(procurado)
            && !(umPorLivro && achados.last?.codigo == livros[linha.livro].codigo) {
            let livro = livros[linha.livro]
            achados.append(Achado(codigo: livro.codigo, nome: livro.nome, capitulo: linha.capitulo,
                                  versiculo: linha.versiculo,
                                  texto: livro.capitulos[linha.capitulo - 1][linha.versiculo - 1]))
            if achados.count == limite { break }
        }
        return achados
    }

    private struct Arquivo: Decodable {
        let livros: [Livro]
    }
}
