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
    private static let chaveUmTempoAte = "umTempoAte"
    private static let chaveUmTempoMinutos = "umTempoMinutos"

    /// Nome do monitoramento do "um tempo" (o Monitor usa pra saber quando reativar a pausa).
    static let atividadeUmTempo = "pouso.umtempo"
    static let avisoFimDoTempo = "pouso.fimDoTempo"

    /// "Permitir pedir um tempo" (Ajustes). Padrão: ligado.
    static var permitirUmTempo: Bool {
        get { AppGroup.defaults.object(forKey: chavePermitirUmTempo) as? Bool ?? true }
        set { AppGroup.defaults.set(newValue, forKey: chavePermitirUmTempo) }
    }

    /// Fim do "um tempo" em andamento (nil se não tem nenhum).
    static var umTempoAte: Date? {
        guard let fim = AppGroup.defaults.object(forKey: chaveUmTempoAte) as? Date, fim > .now else { return nil }
        return fim
    }

    /// Quantos minutos a pessoa pediu no último "um tempo" (15, 30 ou 60).
    static var umTempoMinutos: Int { AppGroup.defaults.integer(forKey: chaveUmTempoMinutos) }

    static func comecarUmTempo(minutos: Int, ate fim: Date) {
        AppGroup.defaults.set(fim, forKey: chaveUmTempoAte)
        AppGroup.defaults.set(minutos, forKey: chaveUmTempoMinutos)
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

    /// Trocou os apps com a pausa valendo: aplica a nova escolha na hora.
    static func atualizarSeAtiva() {
        guard store.shield.applications != nil || store.shield.applicationCategories != nil else { return }
        ligar()
    }

    static func desligar() {
        store.clearAllSettings()
    }
    /// true se o "Terminei a leitura" foi tocado hoje.
    static var leituraFeitaHoje: Bool {
        guard let data = AppGroup.defaults.object(forKey: chaveLeitura) as? Date else { return false }
        return Calendar.current.isDateInToday(data)
    }

    /// Quando o "Terminei a leitura" foi tocado pela última vez.
    static var ultimaLeitura: Date? {
        AppGroup.defaults.object(forKey: chaveLeitura) as? Date
    }

    static func terminarLeitura() {
        AppGroup.defaults.set(Date(), forKey: chaveLeitura)
        AppGroup.defaults.removeObject(forKey: chaveUmTempoAte)
        desligar()
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [avisoFimDoTempo])
    }

    /// Só pra teste: esquece que a leitura de hoje foi feita.
    static func zerarDia() {
        AppGroup.defaults.removeObject(forKey: chaveLeitura)
    }
}
