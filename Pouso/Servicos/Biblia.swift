import Foundation

/// Um livro da Bíblia. `capitulos[0][0]` é o capítulo 1, versículo 1.
struct Livro: Decodable, Identifiable {
    let codigo: String      // "JHN"
    let nome: String        // "João"
    let abreviacao: String  // "Jo"
    let testamento: String  // "antigo" ou "novo"
    let capitulos: [[String]]
    // Os guias por capítulo (título, destaque, falas do Teo) ficam em
    // Recursos/Conteudo/guias.json, separados do texto das versões.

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
        let almeida: String   // trecho na Almeida (ortografia atualizada)
        let livre: String     // trecho na Bíblia Livre

        /// O trecho na versão que a pessoa está lendo.
        func texto(_ versao: Biblia.Versao) -> String {
            switch versao {
            case .almeida: almeida
            case .livre: livre
            }
        }
    }
}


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

    static var livros: [Livro] { versaoAtual == .livre ? livre : almeida }

    private static let almeida = carregar(.almeida)
    private static let livre = carregar(.livre)

    /// Guias por capítulo (código do livro -> capítulos), do arquivo editorial próprio.
    private static let guias: [String: [Guia]] = carregarGuias()

    private static func carregarGuias() -> [String: [Guia]] {
        guard let url = Bundle.main.url(forResource: "guias", withExtension: "json"),
              let dados = try? Data(contentsOf: url),
              let arquivo = try? JSONDecoder().decode(ArquivoGuias.self, from: dados)
        else { return [:] }
        return Dictionary(uniqueKeysWithValues: arquivo.livros.map { ($0.codigo, $0.capitulos) })
    }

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

    static func capitulo(_ codigo: String, _ numero: Int) -> [String] {
        guard let livro = livro(codigo), livro.capitulos.indices.contains(numero - 1) else { return [] }
        return livro.capitulos[numero - 1]
    }

   
    static func guia(_ codigo: String, _ capitulo: Int) -> Guia? {
        guias[codigo]?.first { $0.capitulo == capitulo }
    }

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
        lhes dois tres quatro cinco numero numeros escreve escrever manda mande biblia versiculo \
        versiculos capitulo capitulos texto leitura hoje depois melhor fez faz fazer mesmo existe pode tinha
        """.split(whereSeparator: \.isWhitespace).map { chave(String($0)) })

    /// Raiz da palavra (já em chave), pra "ardente" achar "ardia" e "tirou" achar "tira".
    nonisolated static func radical(_ palavra: String) -> String {
        for fim in sufixos where palavra.hasSuffix(fim) && palavra.count - fim.count >= 3 {
            return String(palavra.dropLast(fim.count))
        }
        return palavra
    }

    private nonisolated static let sufixos = [
        "amente", "mente", "acoes", "icoes", "acao", "icao", "aram", "eram", "iram", "avam", "ando", "endo", "indo",
        "ados", "idos", "adas", "idas", "entes", "ente", "ancia", "encia", "iam", "ias", "ava", "ado", "ido", "ada",
        "ida", "eus", "ia", "ou", "eu", "ei", "ar", "er", "ir", "as", "es", "is", "os", "us", "a", "e", "o", "u", "s",
    ]

    /// Palavras de hoje que a Almeida 1911 escreve de outro jeito ("sandálias" lá são "sapatos").
    private nonisolated static let sinonimos: [String: [String]] = {
        let pares = ["lama": ["lodo"], "chao": ["terra"], "sandalia": ["sapato", "calcado", "alparca"],
                     "tumulo": ["sepulcro"], "crianca": ["menino"], "medo": ["temer", "temor"]]
        return Dictionary(uniqueKeysWithValues: pares.map { (radical(chave($0.key)), $0.value.map { radical(chave($0)) }) })
    }()

    /// As raízes das palavras que importam num texto. Com sinônimos, pra pergunta achar a grafia antiga.
    nonisolated static func radicais(_ texto: String, comSinonimos: Bool = false) -> Set<String> {
        var raizes: Set<String> = []
        for palavra in chave(texto).split(whereSeparator: { !$0.isLetter }).map(String.init)
        where palavra.count >= 3 && !palavrasComuns.contains(palavra) {
            let raiz = radical(palavra)
            raizes.insert(raiz)
            if comSinonimos { raizes.formUnion(sinonimos[raiz] ?? []) }
        }
        return raizes
    }

    /// As raízes de cada versículo do capítulo, juntando as duas versões: a Bíblia Livre traz a palavra de hoje
    /// ("pais", "Salmo de Davi") onde a Almeida tem a antiga.
    static func radicaisDoCapitulo(_ codigo: String, _ capitulo: Int) -> [Set<String>] {
        let antigo = almeida.first { $0.codigo == codigo }.flatMap { $0.capitulos.indices.contains(capitulo - 1) ? $0.capitulos[capitulo - 1] : nil } ?? []
        let atual = livre.first { $0.codigo == codigo }.flatMap { $0.capitulos.indices.contains(capitulo - 1) ? $0.capitulos[capitulo - 1] : nil } ?? []
        return antigo.indices.map { i in
            radicais(antigo[i]).union(atual.indices.contains(i) ? radicais(atual[i]) : [])
        }
    }

    /// Nomes que estão em todo lugar e não ajudam a escolher versículo: "por que Jesus chorou?" não é sobre
    /// os versículos que têm "Jesus", é sobre o choro.
    private static let nomesDeTodoLugar: Set<String> = Set(
        ["jesus", "cristo", "deus", "senhor", "espirito", "santo", "sancto", "pai", "filho", "mestre", "rabi", "verbo"]
            .map { radical(chave($0)) })

    /// Raízes dos nomes do capítulo ("Saulo", "Ananias"): palavras com maiúscula no meio da frase
    /// que nunca aparecem em minúscula. Olha as duas versões, como radicaisDoCapitulo.
    static func nomesDoCapitulo(_ codigo: String, _ capitulo: Int) -> Set<String> {
        var maiusculas: Set<String> = [], minusculas: Set<String> = []
        for versao in [almeida, livre] {
            guard let livro = versao.first(where: { $0.codigo == codigo }), livro.capitulos.indices.contains(capitulo - 1) else { continue }
            for texto in livro.capitulos[capitulo - 1] {
                var comecaFrase = true
                for pedaco in texto.split(separator: " ") {
                    let abreCitacao = pedaco.first.map { "“\"'(".contains($0) } ?? false
                    let palavra = pedaco.drop { !$0.isLetter }.prefix { $0.isLetter }
                    if let primeira = palavra.first {
                        let forma = chave(String(palavra))
                        if primeira.isLowercase {
                            minusculas.insert(forma)
                        } else if !comecaFrase && !abreCitacao {
                            maiusculas.insert(forma)
                        }
                    }
                    comecaFrase = pedaco.last.map { ".!?:;“\"".contains($0) } ?? false
                }
            }
        }
        return Set(maiusculas.subtracting(minusculas)
            .filter { $0.count >= 3 && !palavrasComuns.contains($0) }
            .map(radical))
            .subtracting(nomesDeTodoLugar)
    }

    /// Versículos do capítulo que têm palavras da pergunta, do mais pro menos parecido.
    /// Palavra rara no capítulo ("Abraão") pesa mais que palavra comum ("Jesus").
    /// Se a pergunta cita alguém do capítulo ("como Saulo se converteu?"), versículo sem esse nome só entra
    /// se bater mais de uma palavra: senão "converteram" (Atos 9.35, sobre Pedro) passava na frente do Saulo.
    static func versiculos(_ codigo: String, _ capitulo: Int, sobre pergunta: String, limite: Int = 5) -> [Int] {
        let versiculos = radicaisDoCapitulo(codigo, capitulo)
        let nomes = nomesDoCapitulo(codigo, capitulo)
        var pontos = Array(repeating: 0.0, count: versiculos.count)
        var acertos = Array(repeating: 0, count: versiculos.count)
        var comNome = Array(repeating: false, count: versiculos.count)
        var citaNome = false
        for raiz in radicais(pergunta, comSinonimos: true) {
            let comElas = versiculos.indices.filter { versiculos[$0].contains(raiz) }
            guard !comElas.isEmpty, versiculos.count < 8 || comElas.count <= versiculos.count / 2 else { continue }
            let nome = nomes.contains(raiz)
            citaNome = citaNome || nome
            for i in comElas {
                pontos[i] += 1 / Double(comElas.count)
                acertos[i] += 1
                if nome { comNome[i] = true }
            }
        }
        if citaNome {
            for i in pontos.indices where !comNome[i] && acertos[i] < 2 { pontos[i] = 0 }
        }
        return pontos.indices.filter { pontos[$0] > 0 }
            .sorted { pontos[$0] > pontos[$1] }
            .prefix(limite)
            .map { $0 + 1 }
    }

    /// Todos os versículos já na forma de chave, montado na primeira busca de cada versão.
    private static let indiceAlmeida = indexar(almeida)
    private static let indiceLivre = indexar(livre)
    private typealias Linha = (livro: Int, capitulo: Int, versiculo: Int, texto: String)

    private static func indexar(_ livros: [Livro]) -> [Linha] {
        var linhas: [Linha] = []
        for (l, livro) in livros.enumerated() {
            for (c, capitulo) in livro.capitulos.enumerated() {
                for (v, texto) in capitulo.enumerated() {
                    linhas.append((l, c + 1, v + 1, " " + normalizar(texto) + " "))
                }
            }
        }
        return linhas
    }

    /// Chave com a pontuação trocada por um espaço só: "disse: Eis-me aqui." vira "disse eis me aqui".
    private nonisolated static func normalizar(_ texto: String) -> String {
        chave(texto).split { !$0.isLetter && !$0.isNumber }.joined(separator: " ")
    }

    /// Livro pelo nome ou abreviação, sem ligar pra acento ("isaias", "Is").
    static func livro(nome: String) -> Livro? {
        let procurado = dobrar(nome.trimmingCharacters(in: .whitespaces))
        return livros.first { dobrar($0.nome) == procurado || dobrar($0.abreviacao) == procurado }
    }

    /// Versículos que têm o termo (sem acento, sem maiúscula), na ordem da Bíblia. Pro Teo, no máximo um por livro
    /// (pra "eis-me aqui" trazer Abraão, Moisés e Samuel, e não três vezes Gênesis 22); a busca da aba Bíblia traz todos.
    /// A Almeida 1911 tem grafia antiga: a chave resolve "Abrahão", mas "Goliath" ainda não acha "Golias".
    /// `inicioDePalavra`: na aba Bíblia, "atos" não acha "pratos" nem "sapatos".
    static func buscar(_ termo: String, limite: Int = 3, umPorLivro: Bool = true,
                       inicioDePalavra: Bool = false) -> [Achado] {
        let procurado = normalizar(termo)
        guard procurado.count >= 3 else { return [] }
        if inicioDePalavra {
            return achados(em: versaoAtual, limite: limite, umPorLivro: umPorLivro) { $0.contains(" " + procurado) }
        }
        return achados(em: versaoAtual, limite: limite, umPorLivro: umPorLivro) { $0.contains(procurado) }
    }

    /// Pro Teo: a frase exata na versão escolhida, senão na outra (a pessoa cita "o Senhor é o meu pastor"
    /// da Almeida mesmo lendo a Bíblia Livre). Se não aparecer exata, os versículos com todas as palavras,
    /// em qualquer ordem e com qualquer final ("sarça ardente" acha "a sarça ardia no fogo").
    static func buscarFrase(_ termo: String, limite: Int) -> [Achado] {
        let procurado = normalizar(termo)
        let raizes = radicais(termo).map { " " + $0 }
        guard procurado.count >= 3 else { return [] }
        let outra: Versao = versaoAtual == .almeida ? .livre : .almeida
        let exata: (String) -> Bool = { $0.contains(procurado) }
        let palavras: (String) -> Bool = { texto in !raizes.isEmpty && raizes.allSatisfy { texto.contains($0) } }
        for (versao, bate) in [(versaoAtual, exata), (outra, exata), (versaoAtual, palavras), (outra, palavras)] {
            let achados = achados(em: versao, limite: limite, umPorLivro: false, onde: bate)
            if !achados.isEmpty { return achados }
        }
        return []
    }

    /// Se a pergunta tem alguma palavra do capítulo (ou dos tópicos do guia). Nomes que estão em todo lugar não contam.
    static func combina(_ pergunta: String, com codigo: String, _ capitulo: Int) -> Bool {
        let guia = guia(codigo, capitulo)
        let doGuia = radicais(([guia?.titulo] + (guia?.contexto?.topicos ?? [])).compactMap { $0 }.joined(separator: " "))
        let doCapitulo = radicaisDoCapitulo(codigo, capitulo).reduce(doGuia) { $0.union($1) }
        let palavras = radicais(pergunta, comSinonimos: true).subtracting(nomesDeTodoLugar)
        // "pra onde Jesus foi?" não tem palavra própria: só faz sentido sobre o que a pessoa está lendo.
        return palavras.isEmpty || !palavras.isDisjoint(with: doCapitulo)
    }

    /// Se a palavra aparece inteira no capítulo, em qualquer das duas versões.
    static func aparece(_ palavra: String, _ codigo: String, _ capitulo: Int) -> Bool {
        [almeida, livre].contains { versao in
            let textos = versao.first { $0.codigo == codigo }?.capitulos[safe: capitulo - 1] ?? []
            return (" " + normalizar(textos.joined(separator: " ")) + " ").contains(" " + normalizar(palavra) + " ")
        }
    }

    /// Pro Teo, quando a pergunta cita alguém de fora da leitura ("quem foi Neemias?"): o capítulo da Bíblia
    /// que mais fala do nome, e os primeiros versículos dele ali.
    static func ondeMaisAparece(_ nome: String, limite: Int) -> [Achado] {
        let procurado = " " + normalizar(nome) + " "
        guard procurado.count >= 5 else { return [] }
        // A Almeida escreve "Rachel": se o nome não aparece na versão escolhida, procura na outra.
        let outra: Versao = versaoAtual == .almeida ? .livre : .almeida
        var todos = achados(em: versaoAtual, limite: 2000, umPorLivro: false) { $0.contains(procurado) }
        if todos.isEmpty { todos = achados(em: outra, limite: 2000, umPorLivro: false) { $0.contains(procurado) } }
        let capitulos = Dictionary(grouping: todos) { "\($0.codigo) \($0.capitulo)" }
        guard let maior = capitulos.values.map(\.count).max(),
              let primeiro = todos.first(where: { capitulos["\($0.codigo) \($0.capitulo)"]?.count == maior }) else { return [] }
        return Array(todos.filter { $0.codigo == primeiro.codigo && $0.capitulo == primeiro.capitulo }.prefix(limite))
    }

    /// O texto vem sempre da versão escolhida, mesmo quando a frase foi achada na outra.
    private static func achados(em versao: Versao, limite: Int, umPorLivro: Bool, onde bate: (String) -> Bool) -> [Achado] {
        let fonte = versao == .livre ? livre : almeida
        let indice = versao == .livre ? indiceLivre : indiceAlmeida
        var achados: [Achado] = []
        for linha in indice where bate(linha.texto)
            && !(umPorLivro && achados.last?.codigo == fonte[linha.livro].codigo) {
            guard let livro = livro(fonte[linha.livro].codigo),
                  let texto = livro.capitulos[safe: linha.capitulo - 1]?[safe: linha.versiculo - 1] else { continue }
            achados.append(Achado(codigo: livro.codigo, nome: livro.nome, capitulo: linha.capitulo,
                                  versiculo: linha.versiculo, texto: texto))
            if achados.count == limite { break }
        }
        return achados
    }

    private struct Arquivo: Decodable {
        let livros: [Livro]
    }

    private struct ArquivoGuias: Decodable {
        struct LivroGuias: Decodable {
            let codigo: String
            let capitulos: [Guia]
        }

        let livros: [LivroGuias]
    }
}

extension Array {
    subscript(safe i: Int) -> Element? { indices.contains(i) ? self[i] : nil }
}
