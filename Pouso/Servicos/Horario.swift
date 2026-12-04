//
//  Horario.swift
//  Pouso
//
//  Created by Bernardo on 04/12/26.
//

import DeviceActivity
import Foundation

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
}
