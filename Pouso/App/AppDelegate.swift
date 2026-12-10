import SwiftUI
import UserNotifications

/// Para onde o app deve ir quando abre por uma notificação.
@Observable
final class Navegacao {
    static let shared = Navegacao()
    var destino: String?
}

/// Recebe o toque nas notificações do Pouso.
final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    // Tocou na notificação: guarda o destino pra tela abrir.
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        Navegacao.shared.destino = response.notification.request.content.userInfo["destino"] as? String
    }

    // Chegou com o app aberto: mostra o banner mesmo assim e guarda na Central de Notificações.
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
