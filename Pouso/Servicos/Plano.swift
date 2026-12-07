import Foundation

/// O plano de leitura do MVP: João, 21 capítulos, de 1 a 3 por dia ("Capítulos por dia", E3).
/// O plano só avança quando o dia vira: no dia da leitura, o Hoje continua mostrando o que foi lido.
/// Capítulos extras marcados como lidos são pulados pelo plano.
enum Plano {
    static let livro = "JHN"
    static let totalCapitulos = 21

    /// Capítulos do dia concluído que ainda esperam o dia virar pra avançar o plano.
    private static let chaveConcluido = "capituloConcluido"
    private static let chaveLidos = "capitulosLidos"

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
    static func leitura(_ capitulos: [Int]) -> String {
        let nome = Biblia.livro(livro)?.nome ?? ""
        guard let primeiro = capitulos.first, let ultimo = capitulos.last else { return nome }
        if primeiro == ultimo { return "\(nome) \(primeiro)" }
        if ultimo - primeiro == capitulos.count - 1 { return "\(nome) \(primeiro)–\(ultimo)" }
        let inicio = capitulos.dropLast().map(String.init).joined(separator: ", ")
        return "\(nome) \(inicio) e \(ultimo)"
    }

    /// "João 4–5": a leitura de hoje.
    static var leituraDeHoje: String { leitura(capitulosDeHoje) }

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
    }

    /// "Marcar João 2 como lido" no fim de um capítulo extra. Não tira a pausa nem conta como o dia.
    static func marcarLido(_ capitulo: Int) {
        lidos.insert(capitulo)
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
        guard let concluidos, !Pausa.leituraFeitaHoje else { return }
        AppGroup.defaults.removeObject(forKey: chaveConcluido)
        guard concluidos.first == ajustes.capituloAtual, let ultimo = concluidos.max() else { return }
        let lidos = lidos
        if let proximo = (ultimo + 1...max(ultimo + 1, totalCapitulos)).first(where: { !lidos.contains($0) }),
           proximo <= totalCapitulos {
            ajustes.capituloAtual = proximo
        }
        // Se todos já foram lidos, fica no último (a tela de plano concluído, E5, entra depois).
    }
}
