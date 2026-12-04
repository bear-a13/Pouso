import Foundation

/// O plano de leitura do MVP: João, 1 capítulo por dia, 21 dias.
/// O capítulo só avança quando o dia vira: no dia da leitura, o Hoje continua mostrando o capítulo lido.
/// Capítulos extras marcados como lidos são pulados pelo plano.
enum Plano {
    static let livro = "JHN"
    static let totalCapitulos = 21

    /// Capítulo do dia concluído que ainda espera o dia virar pra avançar o plano.
    private static let chaveConcluido = "capituloConcluido"
    private static let chaveLidos = "capitulosLidos"

    /// Todos os capítulos do plano já marcados como lidos (o do dia e os extras).
    static var lidos: Set<Int> {
        get { Set(AppGroup.defaults.array(forKey: chaveLidos) as? [Int] ?? []) }
        set { AppGroup.defaults.set(newValue.sorted(), forKey: chaveLidos) }
    }

    /// O capítulo de hoje (já avançado, se a última leitura foi num dia anterior).
    static var capituloDeHoje: Int {
        avancarSeVirouODia()
        return Ajustes.shared.capituloAtual
    }

    /// "Terminei a leitura": tira a pausa e guarda o capítulo lido. O plano avança amanhã.
    static func concluirHoje() {
        let atual = Ajustes.shared.capituloAtual
        if !Pausa.leituraFeitaHoje {
            AppGroup.defaults.set(atual, forKey: chaveConcluido)
        }
        lidos.insert(atual)
        Pausa.terminarLeitura()
    }

    /// "Marcar João 2 como lido" no fim de um capítulo extra. Não tira a pausa nem conta como o dia.
    static func marcarLido(_ capitulo: Int) {
        lidos.insert(capitulo)
    }

    /// Se o capítulo do dia foi concluído num dia anterior, vai pro próximo ainda não lido.
    static func avancarSeVirouODia() {
        let ajustes = Ajustes.shared
        guard let concluido = AppGroup.defaults.object(forKey: chaveConcluido) as? Int,
              !Pausa.leituraFeitaHoje
        else { return }
        AppGroup.defaults.removeObject(forKey: chaveConcluido)
        guard concluido == ajustes.capituloAtual else { return }
        let lidos = lidos
        if let proximo = (concluido + 1...max(concluido + 1, totalCapitulos)).first(where: { !lidos.contains($0) }),
           proximo <= totalCapitulos {
            ajustes.capituloAtual = proximo
        }
        // Se todos já foram lidos, fica no último (a tela de plano concluído, E5, entra depois).
    }
}
