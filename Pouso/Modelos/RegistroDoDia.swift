import Foundation
import SwiftData

/// Um dia do Pouso: o que foi lido, como, quanto tempo e o que ficou.
/// É daqui que saem a sequência, os capítulos lidos, o tempo e o Diário.
@Model
final class RegistroDoDia {
    enum Status: String, Codable { case feito, semLeitura }
    enum Modo: String, Codable { case app, bibliaFisica }

    /// Início do dia (00:00). Um registro por dia.
    @Attribute(.unique) var data: Date
    var status: Status
    var modo: Modo
    var livro: String
    var capitulo: Int
    /// Todos os capítulos lidos no dia, quando foram mais de um ("Capítulos por dia", E3).
    var capitulos: [Int]?
    var duracaoSegundos: Int
    /// A frase do "O que ficou?" (opcional).
    var oQueFicou: String?
    /// Foto opcional do "O que ficou?" (JPEG). Fica fora do banco, como arquivo.
    @Attribute(.externalStorage) var foto: Data?
    var pausaComecou: Bool

    init(data: Date, status: Status = .feito, modo: Modo = .app, livro: String, capitulo: Int,
         duracaoSegundos: Int = 0, pausaComecou: Bool = false) {
        self.data = Calendar.current.startOfDay(for: data)
        self.status = status
        self.modo = modo
        self.livro = livro
        self.capitulo = capitulo
        self.duracaoSegundos = duracaoSegundos
        self.pausaComecou = pausaComecou
    }

    /// "João 4" ou "João 4–5".
    var leitura: String {
        guard let capitulos, capitulos.count > 1 else { return "\(Biblia.livro(livro)?.nome ?? "") \(capitulo)" }
        return Plano.leitura(capitulos, livro: livro)
    }
}
