import DeviceActivity
import ManagedSettings

// Roda quando o horário do pouso começa e termina.
// A lógica de pausar os apps entra no próximo passo.
class PousoMonitorExtension: DeviceActivityMonitor {
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
    }
}
