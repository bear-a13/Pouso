import Foundation

/// Tudo que o app e as extensões dividem passa por aqui.
enum AppGroup {
    static let id = "group.ber.Pouso"
    static let defaults = UserDefaults(suiteName: id)!
}
