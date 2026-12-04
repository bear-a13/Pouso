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
    var onboardingConcluido: Bool { didSet { defaults.set(onboardingConcluido, forKey: "onboardingConcluido") } }

    @ObservationIgnored private let defaults = AppGroup.defaults

    private init() {
        let d = AppGroup.defaults
        nome = d.string(forKey: "nome") ?? ""
        nivel = d.string(forKey: "nivel").flatMap(Nivel.init)
        hora = d.object(forKey: "hora") as? Int ?? 7
        minuto = d.object(forKey: "minuto") as? Int ?? 0
        dias = Set(d.array(forKey: "dias") as? [Int] ?? Array(1...7))
        lembreteAtivo = d.bool(forKey: "lembreteAtivo")
        onboardingConcluido = d.bool(forKey: "onboardingConcluido")
    }

    /// "7:00"
    var horarioTexto: String {
        String(format: "%d:%02d", hora, minuto)
    }

    /// "todo dia", "dias úteis", "3 dias por semana"
    var diasTexto: String {
        switch dias {
        case Set(1...7): "todo dia"
        case Set(2...6): "dias úteis"
        default: dias.count == 1 ? "1 dia por semana" : "\(dias.count) dias por semana"
        }
    }
}
