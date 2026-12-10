import ManagedSettings
import UserNotifications

// Recebe o toque nos botões da tela de bloqueio.
// O iOS não deixa abrir o app daqui, então o "Ler agora" manda uma notificação
// que abre o Pouso direto na leitura ou na tela de um tempo (plano B, tela 1b).
class ShieldActionExtension: ShieldActionDelegate {
    override func handle(action: ShieldAction, for application: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        responder(action, completionHandler)
    }

    override func handle(action: ShieldAction, for category: ActivityCategoryToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        responder(action, completionHandler)
    }

    private func responder(_ action: ShieldAction, _ completionHandler: @escaping (ShieldActionResponse) -> Void) {
        // Sem notificação, a tela só tem o "Entendi": fecha o app bloqueado.
        if Pausa.semNotificacao { return completionHandler(.close) }
        switch action {
        case .primaryButtonPressed:
            notificar(titulo: "Hora do pouso", corpo: "Toca aqui pra abrir \(Pausa.leitura ?? "a leitura"). Os apps voltam depois.",
                      destino: "leitura", completionHandler)
        case .secondaryButtonPressed:
            notificar(titulo: "Precisa de um tempo?", corpo: "Toca aqui pra escolher quanto tempo.",
                      destino: "tempo", completionHandler)
        default:
            completionHandler(.close)
        }
    }

    /// Manda a notificação e fecha o app bloqueado pra ela aparecer.
    /// Se o iPhone recusar (a permissão foi tirada nos Ajustes), redesenha a tela mandando abrir o Pouso.
    private func notificar(titulo: String, corpo: String, destino: String,
                           _ completionHandler: @escaping (ShieldActionResponse) -> Void) {
        let conteudo = UNMutableNotificationContent()
        conteudo.title = titulo
        conteudo.body = corpo
        conteudo.sound = .default
        conteudo.userInfo = ["destino": destino]

        let pedido = UNNotificationRequest(identifier: "pouso.\(destino)", content: conteudo, trigger: nil)
        UNUserNotificationCenter.current().add(pedido) { erro in
            if (erro as? UNError)?.code == .notificationsNotAllowed {
                Pausa.semNotificacao = true
                completionHandler(.defer)
            } else {
                completionHandler(.close)
            }
        }
    }
}
