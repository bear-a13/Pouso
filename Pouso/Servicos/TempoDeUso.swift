import FamilyControls
import Foundation

/// A permissão do Tempo de Uso, sem a qual a pausa não liga.
enum TempoDeUso {
    /// Pede de novo, como o "Tentar de novo" da O4. Os Ajustes do iPhone não têm essa opção na página do app.
    static func pedir() async {
        try? await AuthorizationCenter.shared.requestAuthorization(for: .individual)
    }
}
