import SwiftData
import SwiftUI

@main
struct PousoApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var ajustes = Ajustes.shared
    @Environment(\.scenePhase) private var fase

    var body: some Scene {
        WindowGroup {
            Group {
                if ajustes.onboardingConcluido {
                    Abas()
                } else {
                    Onboarding()
                }
            }
            // Toque no widget: pouso://leitura, pouso://diario ou pouso://hoje.
            .onOpenURL { url in
                guard url.scheme == "pouso", ajustes.onboardingConcluido else { return }
                switch url.host {
                case "leitura": Navegacao.shared.destino = "leitura"
                case "diario": Navegacao.shared.destino = "abaDiario"
                default: Navegacao.shared.destino = "abaHoje"
                }
            }
        }
        .modelContainer(Registros.container)
        // Ao abrir o app num dia novo, o plano passa pro próximo capítulo (e o lembrete acompanha).
        // initial: também na primeira abertura, que não conta como mudança de fase.
        .onChange(of: fase, initial: true) {
            guard fase == .active else { return }
            Plano.avancarSeVirouODia()
            Notificacoes.reagendar()
            Task { await Notificacoes.conferirPermissao() }
        }
    }
}
