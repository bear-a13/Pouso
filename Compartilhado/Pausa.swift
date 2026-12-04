import FamilyControls
import Foundation
import ManagedSettings
import UserNotifications

/// Liga e desliga a pausa dos apps. Usado pelo app e pelas extensões.
enum Pausa {
    static let store = ManagedSettingsStore()
    private static let chave = "selecaoDeApps"
    private static let chaveLeitura = "leituraFeitaEm"
    private static let chavePermitirUmTempo = "permitirUmTempo"

    /// Nome do monitoramento do "um tempo" (o Monitor usa pra saber quando reativar a pausa).
    static let atividadeUmTempo = "pouso.umtempo"
    static let avisoFimDoTempo = "pouso.fimDoTempo"

    /// "Permitir pedir um tempo" (Ajustes). Padrão: ligado.
    static var permitirUmTempo: Bool {
        get { AppGroup.defaults.object(forKey: chavePermitirUmTempo) as? Bool ?? true }
        set { AppGroup.defaults.set(newValue, forKey: chavePermitirUmTempo) }
    }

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
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [avisoFimDoTempo])
    }

    /// Só pra teste: esquece que a leitura de hoje foi feita.
    static func zerarDia() {
        AppGroup.defaults.removeObject(forKey: chaveLeitura)
    }
}
