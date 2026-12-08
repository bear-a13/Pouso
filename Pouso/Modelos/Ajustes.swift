import Foundation
import Observation

/// As escolhas do usuário. Ficam no App Group pra as extensões também lerem (ex.: nome no bloqueio).
@Observable
final class Ajustes {
    static let shared = Ajustes()

    enum Nivel: String, CaseIterable {
        case comecando, asVezes, sempre
    }

    var nome: String { didSet { defaults.set(nome, forKey: "nome") } }
    var nivel: Nivel? { didSet { defaults.set(nivel?.rawValue, forKey: "nivel") } }
    var hora: Int { didSet { defaults.set(hora, forKey: "hora") } }
    var minuto: Int { didSet { defaults.set(minuto, forKey: "minuto") } }
    /// 1 = domingo … 7 = sábado.
    var dias: Set<Int> { didSet { defaults.set(Array(dias), forKey: "dias") } }
    var lembreteAtivo: Bool { didSet { defaults.set(lembreteAtivo, forKey: "lembreteAtivo") } }
    /// "Lembrete 10 min antes" (E3): o lembrete chega 10 min antes do horário, em vez de no horário.
    var lembreteAntes: Bool { didSet { defaults.set(lembreteAntes, forKey: "lembreteAntes") } }
    /// Versículo do dia (notificação ao meio-dia). Desligado até a pessoa ligar nos Ajustes.
    var versiculoDoDia: Bool { didSet { defaults.set(versiculoDoDia, forKey: "versiculoDoDia") } }
    var onboardingConcluido: Bool { didSet { defaults.set(onboardingConcluido, forKey: "onboardingConcluido") } }


    /// Capítulo de João que o usuário lê hoje (1…21).
    var capituloAtual: Int { didSet { defaults.set(capituloAtual, forKey: "capituloAtual") } }
    /// "Capítulos por dia" (E3), de 1 a 3. Vale a partir da próxima leitura ainda não feita.
    var capitulosPorDia: Int { didSet { defaults.set(capitulosPorDia, forKey: "capitulosPorDia") } }

    // MARK: Aparência da leitura (5b)

    enum FundoLeitura: String, CaseIterable {
        case sistema, escuro, sepia, claro
    }

    /// 0…4. O padrão (2) é o tamanho do Figma.
    var tamanhoTexto: Int { didSet { defaults.set(tamanhoTexto, forKey: "tamanhoTexto") } }
    var serifa: Bool { didSet { defaults.set(serifa, forKey: "serifa") } }
    var fundoLeitura: FundoLeitura { didSet { defaults.set(fundoLeitura.rawValue, forKey: "fundoLeitura") } }
    var mostrarNumeros: Bool { didSet { defaults.set(mostrarNumeros, forKey: "mostrarNumeros") } }
    var teoNaLeitura: Bool { didSet { defaults.set(teoNaLeitura, forKey: "teoNaLeitura") } }
    /// Versão da Bíblia escolhida na 5c ("almeida" ou "livre").
    var versaoBiblia: String { didSet { defaults.set(versaoBiblia, forKey: "versaoBiblia") } }

    @ObservationIgnored private let defaults = AppGroup.defaults

    private init() {
        let d = AppGroup.defaults
        nome = d.string(forKey: "nome") ?? ""
        nivel = d.string(forKey: "nivel").flatMap(Nivel.init)
        hora = d.object(forKey: "hora") as? Int ?? 7
        minuto = d.object(forKey: "minuto") as? Int ?? 0
        dias = Set(d.array(forKey: "dias") as? [Int] ?? Array(1...7))
        lembreteAtivo = d.bool(forKey: "lembreteAtivo")
        lembreteAntes = d.bool(forKey: "lembreteAntes")
        versiculoDoDia = d.bool(forKey: "versiculoDoDia")
        onboardingConcluido = d.bool(forKey: "onboardingConcluido")
        capituloAtual = d.object(forKey: "capituloAtual") as? Int ?? 1
        capitulosPorDia = d.object(forKey: "capitulosPorDia") as? Int ?? 1
        tamanhoTexto = d.object(forKey: "tamanhoTexto") as? Int ?? 2
        serifa = d.bool(forKey: "serifa")
        fundoLeitura = d.string(forKey: "fundoLeitura").flatMap(FundoLeitura.init) ?? .sistema
        mostrarNumeros = d.object(forKey: "mostrarNumeros") as? Bool ?? true
        teoNaLeitura = d.object(forKey: "teoNaLeitura") as? Bool ?? true
        versaoBiblia = d.string(forKey: "versaoBiblia") ?? "almeida"
    }

    // "7:00"
    var horarioTexto: String {
        String(format: "%d:%02d", hora, minuto)
    }

    // "07:00" (card de horário dos Ajustes).
    var horarioComZero: String {
        String(format: "%02d:%02d", hora, minuto)
    }

    // "todo dia", "dias úteis", "3 dias por semana"
    var diasTexto: String {
        switch dias {
        case Set(1...7): "todo dia"
        case Set(2...6): "dias úteis"
        default: dias.count == 1 ? "1 dia por semana" : "\(dias.count) dias por semana"
        }
    }
}
