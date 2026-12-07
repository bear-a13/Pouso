import Foundation
import UserNotifications

/// Lembrete diário "Hora do pouso".
enum Notificacoes {
    static func pedirPermissao() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    /// Agenda (ou apaga) o lembrete conforme os Ajustes: ligado ou não, no horário ou 10 min antes.
    static func reagendar() {
        let ajustes = Ajustes.shared
        guard ajustes.lembreteAtivo else {
            apagarLembretes()
            return
        }
        agendarLembrete(hora: ajustes.hora, minuto: ajustes.minuto, dias: ajustes.dias, antes: ajustes.lembreteAntes)
    }

    private static func apagarLembretes() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: (1...7).map { "pouso.lembrete.\($0)" })
    }

    /// Um lembrete por dia ativo, no horário da pausa (ou 10 min antes). Apaga os antigos antes.
    static func agendarLembrete(hora: Int, minuto: Int, dias: Set<Int>, antes: Bool = false) {
        let central = UNUserNotificationCenter.current()
        apagarLembretes()

        let conteudo = UNMutableNotificationContent()
        conteudo.title = "Hora do pouso"
        conteudo.body = "João 1 te espera. São só 5 minutos." // o capítulo vira dinâmico quando o plano existir
        conteudo.sound = .default
        conteudo.userInfo = ["destino": "leitura"]

        for dia in dias {
            // 10 min antes das 0:05 cai no dia anterior, às 23:55.
            var total = hora * 60 + minuto - (antes ? 10 : 0)
            var diaDoLembrete = dia
            if total < 0 {
                total += 24 * 60
                diaDoLembrete = dia == 1 ? 7 : dia - 1
            }
            let quando = DateComponents(hour: total / 60, minute: total % 60, weekday: diaDoLembrete)
            let gatilho = UNCalendarNotificationTrigger(dateMatching: quando, repeats: true)
            central.add(UNNotificationRequest(identifier: "pouso.lembrete.\(dia)", content: conteudo, trigger: gatilho))
        }
    }
}
