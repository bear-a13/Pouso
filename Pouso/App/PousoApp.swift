import SwiftUI

@main
struct PousoApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var ajustes = Ajustes.shared

    var body: some Scene {
        WindowGroup {
            if ajustes.onboardingConcluido {
                Abas()
            } else {
                Onboarding()
            }
        }
    }
}
