import Foundation

/// O plano de leitura: começa em João (21 capítulos) e depois vem o escolhido na E6. De 1 a 3 capítulos por dia ("Capítulos por dia", E3).
/// O plano só avança quando o dia vira: no dia da leitura, o Hoje continua mostrando o que foi lido.
/// Capítulos extras marcados como lidos são pulados pelo plano.
enum Plano {
    /// Os planos que dá pra fazer (E6). Salmos pro dia a dia são os salmos 1 a 30.
    struct Opcao: Identifiable {
        let livro: String
        let titulo: String
        let resumo: String
        let total: Int
        var id: String { livro }
    }

    static let opcoes = [
        Opcao(livro: "JHN", titulo: "João", resumo: "21 capítulos · a vida de Jesus", total: 21),
        Opcao(livro: "ACT", titulo: "Atos", resumo: "28 capítulos · a igreja começando", total: 28),
        Opcao(livro: "MRK", titulo: "Marcos", resumo: "16 capítulos · Jesus em ação", total: 16),
        Opcao(livro: "PSA", titulo: "Salmos pro dia a dia", resumo: "30 dias · orações curtas", total: 30),
    ]

    private static let chaveLivro = "planoLivro"
    /// O plano escolhido no dia em que o anterior terminou. Entra quando o dia vira.
    private static let chaveSeguinte = "planoSeguinte"

    static var livro: String { AppGroup.defaults.string(forKey: chaveLivro) ?? "JHN" }
    static var totalCapitulos: Int { opcoes.first { $0.livro == livro }?.total ?? 21 }

    /// Todos os capítulos do plano já lidos.
    static var concluido: Bool { lidos.isSuperset(of: 1...totalCapitulos) }

    /// O plano que entra amanhã, se já foi escolhido.
    static var seguinte: String? { AppGroup.defaults.string(forKey: chaveSeguinte) }

    /// "Começar Marcos" (E6). Se a leitura de hoje já foi feita, o plano novo entra quando o dia virar.
    static func comecar(_ codigo: String) {
        AppGroup.defaults.set(codigo, forKey: chaveSeguinte)
        avancarSeVirouODia()
        Notificacoes.reagendar()
    }

    /// Capítulos do dia concluído que ainda esperam o dia virar pra avançar o plano.
    private static let chaveConcluido = "capituloConcluido"
    private static let chaveLidos = "capitulosLidos"
    private static let chaveLidosAntes = "capitulosDePlanosAnteriores"

    /// Todos os capítulos já lidos, somando os planos anteriores (Diário e Recompensa).
    static var totalLidos: Int { AppGroup.defaults.integer(forKey: chaveLidosAntes) + lidos.count }

    /// Todos os capítulos do plano já marcados como lidos (os do dia e os extras).
    static var lidos: Set<Int> {
        get { Set(AppGroup.defaults.array(forKey: chaveLidos) as? [Int] ?? []) }
        set { AppGroup.defaults.set(newValue.sorted(), forKey: chaveLidos) }
    }

    /// O primeiro capítulo de hoje (já avançado, se a última leitura foi num dia anterior).
    static var capituloDeHoje: Int {
        capitulosDeHoje[0]
    }

    /// Os capítulos de hoje, em ordem: o atual e os próximos ainda não lidos, até "Capítulos por dia".
    /// Depois do "Terminei a leitura", são os que foram lidos hoje.
    static var capitulosDeHoje: [Int] {
        avancarSeVirouODia()
        if Pausa.leituraFeitaHoje, let feitos = concluidos, !feitos.isEmpty { return feitos }
        let atual = Ajustes.shared.capituloAtual
        let lidos = lidos
        let quantos = min(max(Ajustes.shared.capitulosPorDia, 1), 3)
        var lista = [atual]
        var proximo = atual + 1
        while lista.count < quantos, proximo <= totalCapitulos {
            if !lidos.contains(proximo) { lista.append(proximo) }
            proximo += 1
        }
        return lista
    }

    /// "João 4", "João 4–5", "João 4 e 6".
    static func leitura(_ capitulos: [Int], livro codigo: String = livro) -> String {
        let nome = Biblia.livro(codigo)?.nome ?? ""
        guard let primeiro = capitulos.first, let ultimo = capitulos.last else { return nome }
        if primeiro == ultimo { return "\(nome) \(primeiro)" }
        if ultimo - primeiro == capitulos.count - 1 { return "\(nome) \(primeiro)–\(ultimo)" }
        let inicio = capitulos.dropLast().map(String.init).joined(separator: ", ")
        return "\(nome) \(inicio) e \(ultimo)"
    }

    /// "João 4–5": a leitura de hoje.
    static var leituraDeHoje: String { leitura(capitulosDeHoje) }

    /// A próxima leitura a fazer: a de hoje, ou a do próximo dia se a de hoje já foi feita.
    /// No fim do plano, fica a última até o próximo plano entrar.
    static var proximaLeitura: [Int] {
        guard Pausa.leituraFeitaHoje else { return capitulosDeHoje }
        let proximos = depois(de: capitulosDeHoje)
        return proximos.isEmpty ? capitulosDeHoje : proximos
    }

    /// Tempo estimado de leitura, a ~200 palavras por minuto.
    /// Soma capítulo por capítulo: com flatMap o Swift escolhia a versão que devolve os capítulos inteiros,
    /// e a conta dava 1 palavra por capítulo ("Ler agora · 1 min" em João 6).
    static func minutos(_ capitulos: [Int], livro: String = livro) -> Int {
        let palavras = capitulos.reduce(0) { total, capitulo in
            total + Biblia.capitulo(livro, capitulo).reduce(0) { $0 + $1.split(whereSeparator: \.isWhitespace).count }
        }
        return max(1, Int((Double(palavras) / 200).rounded(.up)))
    }

    /// Os próximos capítulos depois de `capitulos`, do jeito que o plano vai montar o próximo dia.
    static func depois(de capitulos: [Int]) -> [Int] {
        let lidos = lidos.union(capitulos)
        let quantos = min(max(Ajustes.shared.capitulosPorDia, 1), 3)
        return Array(((capitulos.max() ?? 0) + 1...max((capitulos.max() ?? 0) + 1, totalCapitulos))
            .filter { $0 <= totalCapitulos && !lidos.contains($0) }
            .prefix(quantos))
    }

    /// "Terminei a leitura": tira a pausa e guarda os capítulos lidos. O plano avança amanhã.
    static func concluirHoje() {
        let capitulos = capitulosDeHoje
        if !Pausa.leituraFeitaHoje {
            AppGroup.defaults.set(capitulos, forKey: chaveConcluido)
        }
        lidos.formUnion(capitulos)
        Pausa.terminarLeitura()
        Notificacoes.reagendar()
    }

    /// "Marcar João 2 como lido" no fim de um capítulo extra. Não tira a pausa nem conta como o dia.
    static func marcarLido(_ capitulo: Int) {
        lidos.insert(capitulo)
        Notificacoes.reagendar()
    }

    /// Os capítulos do último dia concluído (antes era um número só).
    private static var concluidos: [Int]? {
        let valor = AppGroup.defaults.object(forKey: chaveConcluido)
        if let lista = valor as? [Int] { return lista }
        if let numero = valor as? Int { return [numero] }
        return nil
    }

    /// Se os capítulos do dia foram concluídos num dia anterior, vai pro próximo ainda não lido.
    static func avancarSeVirouODia() {
        let ajustes = Ajustes.shared
        if let seguinte, !Pausa.leituraFeitaHoje {
            AppGroup.defaults.set(seguinte, forKey: chaveLivro)
            AppGroup.defaults.removeObject(forKey: chaveSeguinte)
            AppGroup.defaults.removeObject(forKey: chaveConcluido)
            AppGroup.defaults.set(totalLidos, forKey: chaveLidosAntes)
            lidos = []
            ajustes.capituloAtual = 1
            return
        }
        guard let concluidos, !Pausa.leituraFeitaHoje else { return }
        AppGroup.defaults.removeObject(forKey: chaveConcluido)
        guard concluidos.first == ajustes.capituloAtual, let ultimo = concluidos.max() else { return }
        let lidos = lidos
        if let proximo = (ultimo + 1...max(ultimo + 1, totalCapitulos)).first(where: { !lidos.contains($0) }),
           proximo <= totalCapitulos {
            ajustes.capituloAtual = proximo
        }
        // Se todos já foram lidos, fica no último até escolher o próximo plano (E5 → E6).
    }
}
