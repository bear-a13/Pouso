import DeviceActivity
import ManagedSettings

// O iOS chama essa extensão quando o horário do pouso começa e termina,
// mesmo com o app fechado.
class PousoMonitorExtension: DeviceActivityMonitor {
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        // O "um tempo" também começa um intervalo, mas ele não pausa nada.
        guard activity.rawValue != Pausa.atividadeUmTempo else { return }
        // Trocar o horário no meio de "um tempo" recomeça o intervalo: os apps seguem livres até o tempo acabar.
        if !Pausa.leituraFeitaHoje, Pausa.umTempoAte == nil {
            Pausa.ligar()
        }
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        if activity.rawValue == Pausa.atividadeUmTempo {
            // Acabou o tempo: volta a pausa se ainda não leu (e se o tempo não foi cancelado).
            if !Pausa.leituraFeitaHoje, Pausa.temUmTempo {
                Pausa.ligar()
            }
        } else if !Pausa.noHorario() {
            // Fim do dia (23:59): libera tudo. No meio do dia é só o app trocando o horário, e ele cuida da pausa.
            Pausa.desligar()
        }
    }
}
