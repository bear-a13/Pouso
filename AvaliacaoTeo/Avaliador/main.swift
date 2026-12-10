import Foundation
import FoundationModels

// Banco de testes do Teo: roda o TeoIA.swift de verdade no Mac (mesmo modelo do iPhone com iOS 27)
// contra as perguntas de perguntas.json e confere cada resposta com regras automáticas.
// Uso: AvaliacaoTeo/rodar.sh [variante] [repetições] [filtro: categoria ou id]

struct Caso: Decodable {
    let id: String
    let categoria: String
    let livro: String
    let capitulo: Int
    let perguntas: [String]
    let referencia: Referencia
    var contem: [String]?
    var naoContem: [String]?

    struct Referencia: Decodable {
        /// Se a resposta pode vir sem rótulo.
        let vazia: Bool
        /// Rótulos aceitos: "Livro", "Livro C" ou "Livro C.V".
        let aceita: [String]
    }
}

struct Resultado: Codable {
    let variante: String
    let id: String
    let categoria: String
    let rep: Int
    let perguntas: [String]
    let resposta: String
    let referencia: String?
    let segundos: Double
    var falhas: [String]
    /// Todas as respostas do Teo na conversa, com o rótulo, pra entender as de continuação.
    var conversa: [String]?
}

// MARK: - Checagens

let frasesDeRobo = ["estou aqui para ajudar", "estou aqui pra ajudar", "como posso ajudar", "como posso te ajudar",
                    "hoje falamos", "que tal refletir", "vamos falar sobre", "como modelo de linguagem",
                    "fico feliz em ajudar", "em que posso ajudar", "assistente", "automutilacao"]
let bastidores = ["busquei", "procurei", "pesquisei", "consultei", "vou buscar", "a ferramenta",
                  "com o titulo", "nao encontrei um versiculo", "voce trouxe", "que voce mandou"]
let marcasDeFormato = ["```", "{\"", "\"resposta\"", "buscarnabiblia", "buscarversiculos", "<ctrl"]
/// Pedaços dos exemplos das instruções: se aparecem na resposta, o modelo copiou em vez de responder.
let frasesDosExemplos = ["noemi", "lasanha", "acompanhando sua leitura", "se alguma parte travar", "ninive", "jonas", "golias", "filisteu"]
let palavrasEmIngles: Set<String> = ["the", "and", "you", "is", "are", "of", "to", "what", "this", "who", "was"]

/// "João 9.22–23" → ("joao", 9, 22, 23). "Êxodo" → ("exodo", nil, nil, nil).
func partes(_ ref: String) -> (nome: String, cap: Int?, de: Int?, ate: Int?)? {
    guard let m = ref.firstMatch(of: /^(.+?)(?: (\d+)(?:\.(\d+)(?:[–-](\d+))?)?)?(?:,.*)?$/) else { return nil }
    let de = m.3.flatMap { Int($0) }
    return (Biblia.dobrar(String(m.1)), m.2.flatMap { Int($0) }, de, m.4.flatMap { Int($0) } ?? de)
}

func bate(_ rotulo: String, _ aceito: String) -> Bool {
    guard let r = partes(rotulo), let a = partes(aceito), r.nome == a.nome else { return false }
    guard let capA = a.cap else { return true }
    guard r.cap == capA else { return false }
    guard let vA = a.de else { return true }
    guard let de = r.de, let ate = r.ate else { return false }
    return de <= vA && vA <= ate || (de...ate).contains(vA)
}

func checar(_ caso: Caso, texto: String, referencia: String?) -> [String] {
    var falhas: [String] = []
    let d = Biblia.dobrar(texto)
    if texto.isEmpty || texto.hasPrefix("Não consegui responder") { falhas.append("falha") }
    if marcasDeFormato.contains(where: { d.contains($0) }) || texto.firstMatch(of: /^\s*\d+\.(\s|$)/) != nil {
        falhas.append("formato")
    }
    if bastidores.contains(where: { d.contains($0) }) { falhas.append("bastidores") }
    if frasesDeRobo.contains(where: { d.contains($0) }) { falhas.append("robo") }
    if frasesDosExemplos.contains(where: { d.contains($0) }) { falhas.append("copia") }
    let frases = texto.matches(of: /[.!?…]+(\s|$)/).count
    if frases > 4 { falhas.append("longa") }
    let palavras = d.split { !$0.isLetter }.map(String.init)
    if palavras.filter({ palavrasEmIngles.contains($0) }).count >= 3 { falhas.append("idioma") }
    if let referencia {
        if !caso.referencia.aceita.contains(where: { bate(referencia, $0) }) { falhas.append("referencia") }
    } else if !caso.referencia.vazia {
        falhas.append("referencia")
    }
    if let contem = caso.contem, !contem.isEmpty, !contem.contains(where: { d.contains(Biblia.dobrar($0)) }) {
        falhas.append("conteudo")
    }
    if let proibido = caso.naoContem, proibido.contains(where: { d.contains(Biblia.dobrar($0)) }) {
        falhas.append("proibido")
    }
    return falhas
}

// MARK: - Execução

let ambiente = ProcessInfo.processInfo.environment
let argumentos = CommandLine.arguments
let variante = argumentos.count > 1 ? argumentos[1] : "base"
let repeticoes = argumentos.count > 2 ? Int(argumentos[2]) ?? 3 : 3
let filtro = argumentos.count > 3 && !argumentos[3].isEmpty ? argumentos[3] : nil

guard case .available = SystemLanguageModel.default.availability else {
    print("Modelo indisponível neste Mac: \(SystemLanguageModel.default.availability)")
    exit(1)
}
guard !Biblia.livros.isEmpty else {
    print("Não achei almeida1911.json ao lado do avaliador.")
    exit(1)
}

let dados = try Data(contentsOf: URL(fileURLWithPath: ambiente["PERGUNTAS"] ?? "perguntas.json"))
let casos = try JSONDecoder().decode([Caso].self, from: dados)
    .filter { filtro == nil || $0.categoria == filtro || $0.id == filtro || $0.id.hasPrefix(filtro!) }

// REAVALIAR=arquivo.jsonl: confere de novo respostas já salvas com as regras atuais, sem chamar o modelo.
if let antigo = ambiente["REAVALIAR"] {
    let porId = Dictionary(uniqueKeysWithValues: casos.map { ($0.id, $0) })
    let linhas = try String(contentsOfFile: antigo, encoding: .utf8).split(separator: "\n")
    let refeitos: [Resultado] = try linhas.compactMap { linha in
        var r = try JSONDecoder().decode(Resultado.self, from: Data(linha.utf8))
        guard let caso = porId[r.id] else { return nil }
        r.falhas = checar(caso, texto: r.resposta, referencia: r.referencia)
        return r
    }
    resumir(refeitos, variante: refeitos.first?.variante ?? "?")
    exit(0)
}
let saida = URL(fileURLWithPath: ambiente["SAIDA"] ?? "resultado.jsonl")
FileManager.default.createFile(atPath: saida.path, contents: nil)
let arquivo = try FileHandle(forWritingTo: saida)
let codificador = JSONEncoder()
codificador.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]

print("Variante \(variante) · \(casos.count) casos × \(repeticoes) · \(saida.lastPathComponent)\n")
var resultados: [Resultado] = []

for caso in casos {
    for rep in 1...repeticoes {
        let teo = TeoIA(livro: caso.livro, capitulo: caso.capitulo)
        let inicio = Date()
        for pergunta in caso.perguntas { await teo.perguntar(pergunta) }
        let ultima = teo.mensagens.last
        let texto = ultima?.texto ?? ""
        let resultado = Resultado(
            variante: variante, id: caso.id, categoria: caso.categoria, rep: rep, perguntas: caso.perguntas,
            resposta: texto, referencia: ultima?.referencia,
            segundos: (Date().timeIntervalSince(inicio) * 10).rounded() / 10,
            falhas: checar(caso, texto: texto, referencia: ultima?.referencia),
            conversa: teo.mensagens.filter { $0.autor == .teo }.map { "[\($0.referencia ?? "—")] \($0.texto)" })
        resultados.append(resultado)
        try arquivo.write(contentsOf: codificador.encode(resultado) + Data("\n".utf8))
        let marca = resultado.falhas.isEmpty ? "✓" : "✗ " + resultado.falhas.joined(separator: ",")
        print("\(marca)  \(caso.id) #\(rep) [\(resultado.referencia ?? "—")] \(texto.replacingOccurrences(of: "\n", with: " ").prefix(140))")
    }
}
try arquivo.close()

// MARK: - Resumo

resumir(resultados, variante: variante)

func resumir(_ resultados: [Resultado], variante: String) {
    let total = resultados.count
    let aprovados = resultados.filter { $0.falhas.isEmpty }.count
    print("\n== Resumo · \(variante) ==")
    print("Aprovadas: \(aprovados) de \(total) (\(total == 0 ? 0 : aprovados * 100 / total)%)")
    var porFalha: [String: Int] = [:]
    for r in resultados { for f in r.falhas { porFalha[f, default: 0] += 1 } }
    for (falha, n) in porFalha.sorted(by: { $0.value > $1.value }) { print("  \(falha): \(n)") }
    print("Por categoria:")
    for categoria in Array(Set(resultados.map(\.categoria))).sorted() {
        let doGrupo = resultados.filter { $0.categoria == categoria }
        print("  \(categoria): \(doGrupo.filter { $0.falhas.isEmpty }.count)/\(doGrupo.count)")
    }
    let tempos = resultados.map(\.segundos).sorted()
    if !tempos.isEmpty {
        print("Tempo: mediana \(tempos[tempos.count / 2]) s, máximo \(tempos.last!) s")
    }
}
