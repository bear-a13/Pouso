import FamilyControls
import Foundation
import ManagedSettings

/// Liga e desliga a pausa dos apps. Usado pelo app e pelas extensões.
enum Pausa {
    static let store = ManagedSettingsStore()
    private static let chave = "selecaoDeApps"
    private static let chaveLeitura = "leituraFeitaEm"
    /// Os apps que o usuário escolheu, salvos no App Group.
    static var selecao: FamilyActivitySelection {
        get {
            guard let dados = AppGroup.defaults.data(forKey: chave),
                  let selecao = try? JSONDecoder().decode(FamilyActivitySelection.self, from: dados)
            else { return FamilyActivitySelection() }
            return selecao
        }
        set {
            let dados = try? JSONEncoder().encode(newValue)
            AppGroup.defaults.set(dados, forKey: chave)
        }
    }

    static func ligar() {
        let selecao = selecao
        store.shield.applications = selecao.applicationTokens.isEmpty ? nil : selecao.applicationTokens
        store.shield.applicationCategories = selecao.categoryTokens.isEmpty ? nil : .specific(selecao.categoryTokens)
    }

    static func desligar() {
        store.clearAllSettings()
    }
    /// true se o "Terminei a leitura" foi tocado hoje.
    static var leituraFeitaHoje: Bool {
        guard let data = AppGroup.defaults.object(forKey: chaveLeitura) as? Date else { return false }
        return Calendar.current.isDateInToday(data)
    }

    static func terminarLeitura() {
        AppGroup.defaults.set(Date(), forKey: chaveLeitura)
        desligar()
    }

    /// Só pra teste: esquece que a leitura de hoje foi feita.
    static func zerarDia() {
        AppGroup.defaults.removeObject(forKey: chaveLeitura)
    }
}
