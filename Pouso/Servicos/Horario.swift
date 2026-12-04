//
//  Horario.swift
//  Pouso
//
//  Created by Bernardo on 04/12/26.
//

import DeviceActivity
import Foundation
import UserNotifications

enum Horario {
    static let center = DeviceActivityCenter()

    /// Um agendamento por dia da semana (1 = domingo … 7 = sábado), do horário até 23:59.
    static func agendar(hora: Int, minuto: Int, dias: Set<Int> = Set(1...7)) throws {
        center.stopMonitoring()
        for dia in dias {
            let agenda = DeviceActivitySchedule(
                intervalStart: DateComponents(hour: hora, minute: minuto, weekday: dia),
                intervalEnd: DateComponents(hour: 23, minute: 59, weekday: dia),
                repeats: true
            )
            try center.startMonitoring(DeviceActivityName("pouso.dia.\(dia)"), during: agenda)
        }
    }

    /// "Preciso de um tempo": libera os apps agora e pede pro Monitor pausar de novo no fim.
    static func darUmTempo(minutos: Int) throws {
        Pausa.desligar()

        let calendario = Calendar.current
        let agora = Date.now
        let fim = agora.addingTimeInterval(TimeInterval(minutos * 60))

        // Se passar da meia-noite o dia já acabou: não tem pausa pra voltar.
        guard calendario.isDate(fim, inSameDayAs: agora) else { return }

        // O início vai sem segundos e o fim com segundos, pra nunca ficar abaixo
        // dos 15 min mínimos que a Apple exige.
        let agenda = DeviceActivitySchedule(
            intervalStart: calendario.dateComponents([.year, .month, .day, .hour, .minute], from: agora),
            intervalEnd: calendario.dateComponents([.year, .month, .day, .hour, .minute, .second], from: fim),
            repeats: false
        )
        let nome = DeviceActivityName(Pausa.atividadeUmTempo)
        center.stopMonitoring([nome])
        try center.startMonitoring(nome, during: agenda)

        avisarFimDoTempo(em: fim)
    }

    private static func avisarFimDoTempo(em data: Date) {
        let conteudo = UNMutableNotificationContent()
        conteudo.title = "Seu tempo acabou"
        conteudo.body = "A leitura de hoje continua te esperando."
        conteudo.sound = .default
        conteudo.userInfo = ["destino": "leitura"]

        let gatilho = UNTimeIntervalNotificationTrigger(timeInterval: data.timeIntervalSinceNow, repeats: false)
        let pedido = UNNotificationRequest(identifier: Pausa.avisoFimDoTempo, content: conteudo, trigger: gatilho)
        UNUserNotificationCenter.current().add(pedido)
    }
}
