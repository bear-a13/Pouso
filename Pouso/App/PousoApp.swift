import SwiftData
import SwiftUI

@main
struct PousoApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var ajustes = Ajustes.shared
    @Environment(\.scenePhase) private var fase

    var body: some Scene {
        WindowGroup {
            if ajustes.onboardingConcluido {
                Abas()
            } else {
                Onboarding()
            }
        }
        .modelContainer(Registros.container)
        // Ao abrir o app num dia novo, o plano passa pro próximo capítulo.
        .onChange(of: fase) { if fase == .active { Plano.avancarSeVirouODia() } }
    }
}
