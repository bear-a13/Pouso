import ManagedSettings
import ManagedSettingsUI
import UIKit

// Desenha a tela de bloqueio. Por enquanto só o texto, sem o Teo.
class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        configuracao()
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        configuracao()
    }

    private func configuracao() -> ShieldConfiguration {
        ShieldConfiguration(
            icon: UIImage(named: "teo-icone"),
            title: ShieldConfiguration.Label(text: "Hora do pouso", color: .label),
            subtitle: ShieldConfiguration.Label(text: "Seus apps voltam depois da leitura.", color: .secondaryLabel),
            primaryButtonLabel: ShieldConfiguration.Label(text: "Ler agora", color: .black),
            primaryButtonBackgroundColor: UIColor(red: 0.71, green: 1, blue: 0.23, alpha: 1),
            // Some quando "Permitir pedir um tempo" estiver desligado.
            secondaryButtonLabel: Pausa.permitirUmTempo
                ? ShieldConfiguration.Label(text: "Preciso de um tempo", color: .label)
                : nil
        )
    }
}
