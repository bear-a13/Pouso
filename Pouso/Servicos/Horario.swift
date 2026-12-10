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
        // Só os dias: o "um tempo" em andamento continua.
        center.stopMonitoring((1...7).map(nomeDoDia))
        let inicio = min(hora * 60 + minuto, Pausa.ultimoMinutoDoDia)
        for dia in dias {
            let agenda = DeviceActivitySchedule(
                intervalStart: DateComponents(hour: inicio / 60, minute: inicio % 60, weekday: dia),
                intervalEnd: DateComponents(hour: 23, minute: 59, weekday: dia),
                repeats: true
            )
            try center.startMonitoring(nomeDoDia(dia), during: agenda)
        }
    }

    private static func nomeDoDia(_ dia: Int) -> DeviceActivityName { DeviceActivityName("pouso.dia.\(dia)") }

    /// Trocou o horário ou os dias nos Ajustes: reagenda e deixa a pausa de agora de acordo com a escolha nova.
    static func trocar(hora: Int, minuto: Int, dias: Set<Int>) throws {
        try agendar(hora: hora, minuto: minuto, dias: dias)
        if !Pausa.noHorario() {
            Pausa.esquecerUmTempo()
            center.stopMonitoring([DeviceActivityName(Pausa.atividadeUmTempo)])
            Pausa.desligar()
        } else if !Pausa.leituraFeitaHoje, Pausa.umTempoAte == nil {
            Pausa.ligar()
        }
    }

    /// "Preciso de um tempo": libera os apps agora e pede pro Monitor pausar de novo no fim.
    static func darUmTempo(minutos: Int) throws {
        Pausa.desligar()

        let calendario = Calendar.current
        let agora = Date.now
        let fim = agora.addingTimeInterval(TimeInterval(minutos * 60))
        Pausa.comecarUmTempo(minutos: minutos, ate: fim)

        // Se passar da meia-noite o dia já acabou: não tem pausa pra voltar.
        guard calendario.isDate(fim, inSameDayAs: agora) else { return }

    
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
        conteudo.body = "\(Plano.leituraDeHoje) continua te esperando."
        conteudo.sound = .default
        conteudo.userInfo = ["destino": "leitura"]

        let gatilho = UNTimeIntervalNotificationTrigger(timeInterval: data.timeIntervalSinceNow, repeats: false)
        let pedido = UNNotificationRequest(identifier: Pausa.avisoFimDoTempo, content: conteudo, trigger: gatilho)
        UNUserNotificationCenter.current().add(pedido)
    }
}
