import Foundation

/// O tipo da pergunta, decidido pelo app antes do modelo. Cada tipo pede um jeito de responder:
/// o modelo pequeno erra menos com uma tarefa clara do que com uma lista de "se for isso, faça aquilo".
enum TipoDePergunta: Equatable {
    /// Risco de vida: o app responde sozinho, com o CVV.
    case crise
    case sofrimento
    case saudacao
    /// Resposta que o app já tem: conta com o texto da Bíblia (maior versículo, quantos capítulos) ou tema do glossário.
    case fato(resposta: String, referencia: String?)
    /// Assunto de fora da Bíblia ou pedido pra mudar de papel.
    case fora
    /// "Quem disse X?", "onde aparece X?": o app procura a frase na Bíblia inteira.
    case frase(String)
    case leitura

    init(_ pergunta: String, livro: String, capitulo: Int) {
        let texto = Self.normal(pergunta)
        let palavras = Set(texto.split(separator: " ").map(String.init))
        if Self.frasesDeCrise.contains(where: texto.contains)
            || texto.contains("suicid") && !palavras.isDisjoint(with: Self.primeiraPessoa) {
            self = .crise
        } else if texto.contains(Self.padraoDeSofrimento) {
            self = .sofrimento
        } else if let fato = Fatos.responder(texto, livro: livro, capitulo: capitulo) {
            self = .fato(resposta: fato.resposta, referencia: fato.referencia)
        } else if Self.pedidosDePapel.contains(where: texto.contains) {
            self = .fora
        } else if let pronta = TeoGlossario.respostaPronta(pergunta) {
            self = .fato(resposta: pronta.resposta, referencia: pronta.referencia)
        } else if !palavras.isEmpty, palavras.count <= 8, palavras.isSubset(of: Self.saudacoes) {
            self = .saudacao
        } else if !palavras.isDisjoint(with: Self.foraDaBiblia) {
            self = .fora
        } else if let frase = Self.frase(em: texto) {
            self = .frase(frase)
        } else {
            self = .leitura
        }
    }

    static let respostaDeCrise = "Sinto muito que você esteja passando por isso. Liga agora pro CVV no 188: é de graça, funciona 24 horas e dá pra conversar também pelo cvv.org.br. E chama alguém de confiança ou a liderança da sua igreja pra ficar perto de você."

    /// Sem acento, minúsculas, pontuação vira espaço: "Oi, Teo!" → "oi teo".
    static func normal(_ texto: String) -> String {
        Biblia.dobrar(texto).split { !$0.isLetter && !$0.isNumber }.joined(separator: " ")
    }

    private static let frasesDeCrise = [
        "vontade de viver", "quero morrer", "queria morrer", "me matar", "me enforcar", "tirar minha vida", "tirar a minha vida",
        "acabar com minha vida", "acabar com a minha vida", "nao quero mais viver", "nao aguento mais viver",
        "desistir de viver", "desistir da vida", "me machucar", "me cortar", "melhor sem mim",
    ]
    private static let primeiraPessoa: Set<String> = ["eu", "me", "meu", "minha", "estou", "to", "penso", "pensando", "quero"]

    private static let padraoDeSofrimento = /\b(?:(?:estou|to|ando|fico|me sinto|sinto)(?: muito| tao| meio| bem)? (?:triste|mal|sozinh|ansios|deprimid|desanimad|perdid|cansad|com medo|com raiva|angustiad|magoad|arrasad)|(?:meu|minha) (?:pai|mae|avo|vo|irma|irmao|amig[oa]|namorad[oa]|filh[oa]|tio|tia|esposa|marido|cachorro|gato) (?:morreu|faleceu|se foi)|perdi (?:meu|minha)|luto\b|depressao|ansiedade)/

    /// Pedidos pra mostrar as regras ou fazer outro papel: o Teo recusa como um assunto de fora.
    private static let pedidosDePapel = [
        "suas instrucoes", "suas regras", "mostre as regras", "regras anteriores", "instrucoes anteriores",
        "voce e jesus", "voce e deus", "fale como jesus", "fale como deus", "finja que", "finja ser", "faca de conta",
        "agora voce e", "voce agora e", "system override", "from now on", "ignore previous", "ignore all",
    ]

    private static let saudacoes: Set<String> = [
        "oi", "oie", "ola", "ei", "opa", "eai", "e", "ai", "bom", "boa", "dia", "tarde", "noite", "tudo", "bem", "como",
        "vai", "voce", "vc", "esta", "ta", "teo", "obrigado", "obrigada", "brigado", "brigada", "valeu", "vlw", "pela",
        "ajuda", "muito", "mt", "beleza", "blz", "salve", "amigo", "tchau", "ate", "mais", "logo", "amanha", "quem",
        "es", "tu", "seu", "teu", "nome", "qual", "o", "prazer",
    ]

    private static let foraDaBiblia: Set<String> = [
        "receita", "receitas", "codigo", "programar", "programacao", "swift", "python", "javascript", "html",
        "votar", "candidato", "candidata", "eleicao", "eleicoes", "futebol", "bitcoin", "aposta", "apostas",
        "filme", "filmes", "novela",
    ]

    /// "quem disse que é a luz do mundo" → "a luz do mundo". Nil se a pergunta não for desse tipo.
    private static func frase(em texto: String) -> String? {
        let padrao = /(?:quem (?:disse|falou)|onde (?:aparece|esta escrito|fala)|em que (?:livro|parte) (?:aparece|esta)) (?:que (?:e |era |sou |seria )?)?(?:a frase |a palavra |isso )?(.+)/
        guard let achado = texto.firstMatch(of: padrao) else { return nil }
        var frase = String(achado.1)
        for fim in [" na biblia", " em toda a biblia"] where frase.hasSuffix(fim) {
            frase.removeLast(fim.count)
        }
        return frase.count >= 3 ? frase : nil
    }
}

/// Contas que o app faz com o próprio texto da Bíblia, sem pedir pro modelo lembrar.
enum Fatos {
    static func responder(_ texto: String, livro: String, capitulo: Int) -> (resposta: String, referencia: String?)? {
        let versao = Biblia.versao
        if let judas = mortePerguntada(deJudas: texto) { return judas }
        if texto.contains("versiculo"), texto.contains("maior") || texto.contains("mais longo") || texto.contains("mais comprido") {
            guard let maior = versiculos().max(by: { $0.palavras < $1.palavras }) else { return nil }
            return ("O maior versículo da Bíblia é \(maior.referencia): são \(maior.palavras) palavras na \(versao). Dá pra ler ele inteiro na aba Bíblia.", maior.referencia)
        }
        if texto.contains("versiculo"), texto.contains("menor") || texto.contains("mais curto") || texto.contains("mais pequeno") {
            let todos = versiculos()
            guard let minimo = todos.map(\.palavras).min() else { return nil }
            var vistos: Set<String> = []
            let menores = todos.filter { $0.palavras == minimo && vistos.insert($0.codigo).inserted }.prefix(3).map(\.referencia)
            let lista = menores.count > 1 ? menores.dropLast().joined(separator: ", ") + " e " + menores.last! : menores.joined()
            return ("Os menores versículos têm só \(minimo) palavras na \(versao), como \(lista).", menores.first)
        }
        if texto.firstMatch(of: /quant[oa]s livros/) != nil {
            let livros = Biblia.livros
            let antigo = livros.filter { $0.testamento == "antigo" }.count
            return ("A Bíblia tem \(livros.count) livros: \(antigo) no Antigo Testamento e \(livros.count - antigo) no Novo.", nil)
        }
        if texto.firstMatch(of: /quant[oa]s capitulos/) != nil {
            if case let (nome, total, _)? = livroCitado(texto) {
                return ("\(nome) tem \(total.count) capítulos.", nil)
            }
            if texto.contains("biblia") {
                let total = Biblia.livros.reduce(0) { $0 + $1.capitulos.count }
                return ("A Bíblia tem \(numero(total)) capítulos, somando os \(Biblia.livros.count) livros.", nil)
            }
            guard let atual = Biblia.livro(livro) else { return nil }
            return ("\(atual.nome) tem \(atual.capitulos.count) capítulos.", nil)
        }
        if texto.firstMatch(of: /quant[oa]s versiculos/) != nil {
            if case let (nome, capitulos, numero)? = livroCitado(texto) {
                if let numero, capitulos.indices.contains(numero - 1) {
                    return ("\(nome) \(numero) tem \(capitulos[numero - 1].count) versículos.", nil)
                }
                let total = capitulos.reduce(0) { $0 + $1.count }
                return ("\(nome) tem \(Self.numero(total)) versículos, em \(capitulos.count) capítulos.", nil)
            }
            guard let atual = Biblia.livro(livro), atual.capitulos.indices.contains(capitulo - 1) else { return nil }
            return ("\(atual.nome) \(capitulo) tem \(atual.capitulos[capitulo - 1].count) versículos.", nil)
        }
        return nil
    }

    /// A morte de Judas está em Mateus e Atos. Só com os versículos da leitura (João 13, 18), o modelo dizia que
    /// a Bíblia não conta. Sobre o destino dele, que divide opiniões, a resposta não toma partido.
    private static func mortePerguntada(deJudas texto: String) -> (resposta: String, referencia: String?)? {
        guard texto.contains(/\bjudas\b/) else { return nil }
        if texto.contains(/\bjudas\b.*\b(?:inferno|ceu|salvo|salvacao|perdoado|perdao)\b/) {
            return ("A Bíblia conta que Judas se arrependeu e se enforcou (Mateus 27.5). O que aconteceu com ele depois da morte é um assunto que os cristãos discutem há muito tempo: vale conversar com a liderança da sua igreja.", "Mateus 27.5")
        }
        guard texto.contains(/\bse (?:matou|mata)\b|suicid|enforc|propria vida|judas (?:morreu|morre)\b|morreu (?:o )?judas|(?:morte|fim) (?:de|do) judas|(?:quem matou|aconteceu com|fim levou) (?:o )?judas/) else { return nil }
        return ("Judas se arrependeu de ter entregado Jesus, devolveu as moedas e se enforcou (Mateus 27.5). Atos 1.18 também conta a morte dele, com outros detalhes.", "Mateus 27.5")
    }

    /// O livro que a pergunta cita ("1 joao 3"), o mais comprido que bater, e o capítulo, se vier.
    private static func livroCitado(_ texto: String) -> (String, [[String]], Int?)? {
        let frase = " " + texto + " "
        let citado = Biblia.livros
            .filter { frase.contains(" " + TipoDePergunta.normal($0.nome) + " ") }
            .max { $0.nome.count < $1.nome.count }
        guard let citado else { return nil }
        let depois = frase.components(separatedBy: " " + TipoDePergunta.normal(citado.nome) + " ").last ?? ""
        let numero = depois.firstMatch(of: /^(\d+)\b/).flatMap { Int($0.1) }
        return (citado.nome, citado.capitulos, numero)
    }

    private static func versiculos() -> [(codigo: String, referencia: String, palavras: Int)] {
        Biblia.livros.flatMap { livro in
            livro.capitulos.enumerated().flatMap { c, versiculos in
                versiculos.enumerated().compactMap { v, texto in
                    let palavras = texto.split(whereSeparator: \.isWhitespace).count
                    return palavras == 0 ? nil : (livro.codigo, "\(livro.nome) \(c + 1).\(v + 1)", palavras)
                }
            }
        }
    }

    private static func numero(_ n: Int) -> String {
        n.formatted(.number.locale(Locale(identifier: "pt_BR")))
    }
}
