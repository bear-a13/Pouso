import DeviceActivity
import ManagedSettings

// O iOS chama essa extensão quando o horário do pouso começa e termina,
// mesmo com o app fechado.
class PousoMonitorExtension: DeviceActivityMonitor {
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        if !Pausa.leituraFeitaHoje {
            Pausa.ligar()
        }
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        Pausa.desligar()
    }
}
