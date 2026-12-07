import DeviceActivity
import ManagedSettings

// O iOS chama essa extensão quando o horário do pouso começa e termina,
// mesmo com o app fechado.
class PousoMonitorExtension: DeviceActivityMonitor {
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        // O "um tempo" também começa um intervalo, mas ele não pausa nada.
        guard activity.rawValue != Pausa.atividadeUmTempo else { return }
        if !Pausa.leituraFeitaHoje {
            Pausa.ligar()
        }
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        if activity.rawValue == Pausa.atividadeUmTempo {
            // Acabou o tempo: volta a pausa se ainda não leu.
            if !Pausa.leituraFeitaHoje {
                Pausa.ligar()
            }
        } else {
            // Fim do dia (23:59): libera tudo.
            Pausa.desligar()
        }
    }
}
