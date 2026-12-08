import Foundation
@_exported import Observation

// O que o TeoIA.swift e o Biblia.swift usam do app, sem trazer o app inteiro pro Mac.
final class Ajustes {
    static let shared = Ajustes()
    /// "almeida" ou "livre". Muda com VERSAO_BIBLIA=livre no rodar.sh.
    var versaoBiblia = ProcessInfo.processInfo.environment["VERSAO_BIBLIA"] ?? "almeida"
}
