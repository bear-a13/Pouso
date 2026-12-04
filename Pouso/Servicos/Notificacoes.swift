import Foundation
import UserNotifications

/// Lembrete diário "Hora do pouso".
enum Notificacoes {
    static func pedirPermissao() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    /// Um lembrete por dia ativo, no horário da pausa. Apaga os antigos antes.
    static func agendarLembrete(hora: Int, minuto: Int, dias: Set<Int>) {
        let central = UNUserNotificationCenter.current()
        central.removePendingNotificationRequests(withIdentifiers: (1...7).map { "pouso.lembrete.\($0)" })

        let conteudo = UNMutableNotificationContent()
        conteudo.title = "Hora do pouso"
        conteudo.body = "João 1 te espera. São só 5 minutos." // o capítulo vira dinâmico quando o plano existir
        conteudo.sound = .default
        conteudo.userInfo = ["destino": "leitura"]

        for dia in dias {
            let quando = DateComponents(hour: hora, minute: minuto, weekday: dia)
            let gatilho = UNCalendarNotificationTrigger(dateMatching: quando, repeats: true)
            central.add(UNNotificationRequest(identifier: "pouso.lembrete.\(dia)", content: conteudo, trigger: gatilho))
        }
    }
}
