import ManagedSettings
import ManagedSettingsUI
import UIKit

// Desenha a tela de bloqueio (tela 1). O sistema só deixa mudar fundo, ícone, textos e botões.
class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        configuracao(app: application.localizedDisplayName)
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        configuracao(app: application.localizedDisplayName)
    }

    private func configuracao(app: String?) -> ShieldConfiguration {
        // Cópias das cores do tema: a extensão não enxerga o catálogo do app.
        let texto = UIColor(named: "texto") ?? .label
        let nome = (AppGroup.defaults.string(forKey: "nome") ?? "").trimmingCharacters(in: .whitespaces)
        let depois = Pausa.leitura.map { "de \($0)" } ?? "da leitura"
        let tempo = Pausa.tempoDaLeitura.map { " \($0)" } ?? ""
        // Sem notificação, os botões não conseguem chamar o Pouso: o texto manda abrir e sobra um botão só.
        let semNotificacao = Pausa.semNotificacao
        let subtitulo = semNotificacao
            ? "Abra o Pouso pra ler \(Pausa.leitura ?? "o capítulo de hoje"). O \(app ?? "app") volta depois."
            : "O \(app ?? "app") volta depois \(depois).\(tempo)"

        return ShieldConfiguration(
            backgroundColor: UIColor(named: "fundo"),
            icon: UIImage(named: "teo-icone"),
            title: ShieldConfiguration.Label(text: nome.isEmpty ? "Calma!" : "Calma, \(nome)!", color: texto),
            subtitle: ShieldConfiguration.Label(text: subtitulo,
                                                color: UIColor(named: "texto2") ?? .secondaryLabel),
            primaryButtonLabel: ShieldConfiguration.Label(text: semNotificacao ? "Entendi" : "Ler agora", color: UIColor(named: "base") ?? .black),
            primaryButtonBackgroundColor: UIColor(named: "freaks"),
            // Some quando "Permitir pedir um tempo" estiver desligado.
            secondaryButtonLabel: Pausa.permitirUmTempo && !semNotificacao
                ? ShieldConfiguration.Label(text: "Preciso de um tempo", color: texto)
                : nil
        )
    }
}
