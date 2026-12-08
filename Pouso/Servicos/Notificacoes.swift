import Foundation
import UserNotifications

/// Lembrete diário "Hora do pouso", com a próxima leitura do plano.
/// Um lembrete por dia, para os próximos 30 dias (o iPhone guarda até 64 por app): assim o de hoje some
/// quando a leitura é feita antes do horário. O app reagenda ao abrir e sempre que a próxima leitura muda.
enum Notificacoes {
    static let diasAgendados = 30

    static func pedirPermissao() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    static func reagendar() {
        let ajustes = Ajustes.shared
        apagarLembretes()
        if ajustes.lembreteAtivo {
            agendarLembretes(hora: ajustes.hora, minuto: ajustes.minuto, dias: ajustes.dias, antes: ajustes.lembreteAntes)
        }
        if ajustes.versiculoDoDia { agendarVersiculos() }
    }

    private static func apagarLembretes() {
        let calendario = Calendar.current
        let hoje = calendario.startOfDay(for: .now)
        let datas = (-2...diasAgendados + 1).compactMap { calendario.date(byAdding: .day, value: $0, to: hoje) }
        let porData = datas.map { identificador($0) } + datas.map { identificador($0, "versiculo") }
        let antigos = (1...7).map { "pouso.lembrete.\($0)" }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: porData + antigos)
    }

    private static func identificador(_ dia: Date, _ tipo: String = "lembrete") -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: dia)
        return String(format: "pouso.%@.%04d-%02d-%02d", tipo, c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    
    static func agendarLembretes(hora: Int, minuto: Int, dias: Set<Int>, antes: Bool = false) {
        let central = UNUserNotificationCenter.current()
        let calendario = Calendar.current
        let hoje = calendario.startOfDay(for: .now)

        let conteudo = UNMutableNotificationContent()
        conteudo.title = "Hora do pouso"
        conteudo.body = texto
        conteudo.sound = .default
        conteudo.userInfo = ["destino": "leitura"]

        for deslocamento in 0..<diasAgendados {
            guard let dia = calendario.date(byAdding: .day, value: deslocamento, to: hoje),
                  dias.contains(calendario.component(.weekday, from: dia)),
                  !(deslocamento == 0 && Pausa.leituraFeitaHoje),
                  let horario = calendario.date(bySettingHour: hora, minute: minuto, second: 0, of: dia)
            else { continue }
            let quando = antes ? horario.addingTimeInterval(-10 * 60) : horario
            guard quando > .now else { continue }
            let componentes = calendario.dateComponents([.year, .month, .day, .hour, .minute], from: quando)
            let gatilho = UNCalendarNotificationTrigger(dateMatching: componentes, repeats: false)
            central.add(UNNotificationRequest(identifier: identificador(dia), content: conteudo, trigger: gatilho))
        }
    }

    static var texto: String {
        let capitulos = Plano.proximaLeitura
        let minutos = Plano.minutos(capitulos)
        return "\(Plano.leitura(capitulos)) te espera. " + (minutos == 1 ? "É só 1 minuto." : "São só \(minutos) minutos.")
    }

    // MARK: - Versículo do dia

    /// Um versículo por dia no horário fixo, pelos próximos 30 dias. Pula o dia em que o lembrete da leitura
    /// toca a menos de 1 hora dele, pra não chegarem duas notificações juntas.
    /// Quem ficou dias sem ler recebe um de recomeço; ao ler, o app reagenda e volta ao rodízio normal.
    private static func agendarVersiculos() {
        let ajustes = Ajustes.shared
        let central = UNUserNotificationCenter.current()
        let calendario = Calendar.current
        let hoje = calendario.startOfDay(for: .now)
        let ultimaLeitura = Pausa.ultimaLeitura.map { calendario.startOfDay(for: $0) }

        for deslocamento in 0..<diasAgendados {
            guard let dia = calendario.date(byAdding: .day, value: deslocamento, to: hoje),
                  let quando = calendario.date(bySettingHour: VersiculoDoDia.hora, minute: VersiculoDoDia.minuto, second: 0, of: dia),
                  quando > .now,
                  !lembretePerto(de: quando, dia: dia, hoje: deslocamento == 0, ajustes: ajustes),
                  let versiculo = VersiculoDoDia.doDia(dia, recomecando: faltou(desde: ultimaLeitura, ate: dia, dias: ajustes.dias)),
                  let texto = versiculo.texto
            else { continue }

            let conteudo = UNMutableNotificationContent()
            conteudo.title = "Versículo do dia"
            conteudo.subtitle = versiculo.referencia
            conteudo.body = texto
            conteudo.sound = .default
            conteudo.userInfo = ["destino": "versiculo:\(versiculo.codigo).\(versiculo.capitulo)"]

            let componentes = calendario.dateComponents([.year, .month, .day, .hour, .minute], from: quando)
            let gatilho = UNCalendarNotificationTrigger(dateMatching: componentes, repeats: false)
            central.add(UNNotificationRequest(identifier: identificador(dia, "versiculo"), content: conteudo, trigger: gatilho))
        }
    }

    /// true se o lembrete da leitura toca nesse dia a menos de 1 hora do versículo.
    private static func lembretePerto(de versiculo: Date, dia: Date, hoje: Bool, ajustes: Ajustes) -> Bool {
        guard ajustes.lembreteAtivo,
              ajustes.dias.contains(Calendar.current.component(.weekday, from: dia)),
              !(hoje && Pausa.leituraFeitaHoje),
              var lembrete = Calendar.current.date(bySettingHour: ajustes.hora, minute: ajustes.minuto, second: 0, of: dia)
        else { return false }
        if ajustes.lembreteAntes { lembrete.addTimeInterval(-10 * 60) }
        return abs(lembrete.timeIntervalSince(versiculo)) < 60 * 60
    }

    /// true se, entre a última leitura e esse dia, passou algum dia de leitura sem ler.
    private static func faltou(desde ultimaLeitura: Date?, ate dia: Date, dias: Set<Int>) -> Bool {
        guard let ultimaLeitura else { return false }
        let calendario = Calendar.current
        var data = calendario.date(byAdding: .day, value: 1, to: ultimaLeitura) ?? dia
        while data < dia {
            if dias.contains(calendario.component(.weekday, from: data)) { return true }
            data = calendario.date(byAdding: .day, value: 1, to: data) ?? dia
        }
        return false
    }
}
