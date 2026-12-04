import ManagedSettings
import UserNotifications

// Recebe o toque nos botões da tela de bloqueio.
// O iOS não deixa abrir o app daqui, então o "Ler agora" manda uma notificação
// que abre o Pouso direto na leitura (plano B, tela 1b).
class ShieldActionExtension: ShieldActionDelegate {
    override func handle(action: ShieldAction, for application: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        responder(action, completionHandler)
    }

    override func handle(action: ShieldAction, for category: ActivityCategoryToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        responder(action, completionHandler)
    }

    private func responder(_ action: ShieldAction, _ completionHandler: @escaping (ShieldActionResponse) -> Void) {
        guard action == .primaryButtonPressed else {
            completionHandler(.close)
            return
        }

        let conteudo = UNMutableNotificationContent()
        conteudo.title = "Hora do pouso"
        conteudo.body = "Toca aqui pra abrir a leitura. Os apps voltam depois."
        conteudo.sound = .default
        conteudo.userInfo = ["destino": "leitura"]

        let pedido = UNNotificationRequest(identifier: "pouso.lerAgora", content: conteudo, trigger: nil)
        UNUserNotificationCenter.current().add(pedido) { _ in
            completionHandler(.close)
        }
    }
}
