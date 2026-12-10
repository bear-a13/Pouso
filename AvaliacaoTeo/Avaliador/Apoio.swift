import Foundation
@_exported import Observation

// O que o TeoIA.swift e o Biblia.swift usam do app, sem trazer o app inteiro pro Mac.
final class Ajustes {
    static let shared = Ajustes()
    /// "almeida" ou "livre". Muda com VERSAO_BIBLIA=livre no rodar.sh.
    var versaoBiblia = ProcessInfo.processInfo.environment["VERSAO_BIBLIA"] ?? "almeida"

    enum Nivel: String { case comecando, asVezes, sempre }
    /// O nível da O2. Muda com NIVEL=comecando ou NIVEL=sempre; sem ele, o tom padrão.
    var nivel = ProcessInfo.processInfo.environment["NIVEL"].flatMap(Nivel.init)
}
