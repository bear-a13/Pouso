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

    /// false depois que o "um tempo" foi cancelado (leitura feita ou horário trocado).
    static var temUmTempo: Bool { AppGroup.defaults.object(forKey: chaveUmTempoAte) != nil }

    /// Esquece o "um tempo" em andamento e o aviso do fim dele.
    static func esquecerUmTempo() {
        AppGroup.defaults.removeObject(forKey: chaveUmTempoAte)
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [avisoFimDoTempo])
    }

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

    // MARK: Horário

    /// Último horário que dá pra escolher (23:44): a Apple exige 15 minutos até o fim do dia (23:59).
    static let ultimoMinutoDoDia = 23 * 60 + 44

    /// true se `agora` está entre o horário do pouso e o fim de um dia de leitura.
    /// Para um minuto antes das 23:59: se o iOS avisar o fim do dia um pouco cedo, a pausa sai mesmo assim.
    static func noHorario(_ agora: Date = .now, calendario: Calendar = .current) -> Bool {
        let d = AppGroup.defaults
        return noHorario(agora, hora: d.object(forKey: "hora") as? Int ?? 7, minuto: d.object(forKey: "minuto") as? Int ?? 0,
                         dias: Set(d.array(forKey: "dias") as? [Int] ?? Array(1...7)), calendario: calendario)
    }

    static func noHorario(_ agora: Date, hora: Int, minuto: Int, dias: Set<Int>, calendario: Calendar) -> Bool {
        let partes = calendario.dateComponents([.weekday, .hour, .minute], from: agora)
        let minutos = (partes.hour ?? 0) * 60 + (partes.minute ?? 0)
        let inicio = min(hora * 60 + minuto, ultimoMinutoDoDia)
        return dias.contains(partes.weekday ?? 0) && minutos >= inicio && minutos < 23 * 60 + 58
    }

    // MARK: Textos do bloqueio

    /// A próxima leitura a fazer ("João 4") e o tempo dela ("São só 5 minutos."), gravados pelo app.
    /// A tela de bloqueio e as notificações das extensões não leem a Bíblia: só isto.
    static var leitura: String? { AppGroup.defaults.string(forKey: "pausaLeitura") }
    static var tempoDaLeitura: String? { AppGroup.defaults.string(forKey: "pausaTempo") }

    static func guardarLeitura(_ leitura: String, tempo: String) {
        AppGroup.defaults.set(leitura, forKey: "pausaLeitura")
        AppGroup.defaults.set(tempo, forKey: "pausaTempo")
    }

    /// Sem permissão de notificação, os botões do bloqueio não conseguem chamar o Pouso: a tela muda de texto.
    /// O app confere ao abrir; o bloqueio marca se uma notificação for recusada.
    static var semNotificacao: Bool {
        get { AppGroup.defaults.bool(forKey: "semNotificacao") }
        set { AppGroup.defaults.set(newValue, forKey: "semNotificacao") }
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
        esquecerUmTempo()
        desligar()
    }

    /// Só pra teste: esquece que a leitura de hoje foi feita.
    static func zerarDia() {
        AppGroup.defaults.removeObject(forKey: chaveLeitura)
    }
}
