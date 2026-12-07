import Foundation
import SwiftData
import SwiftUI

/// Um versículo que a pessoa marcou com cor durante a leitura.
/// Um por versículo: marcar de novo troca a cor.
@Model
final class VersiculoMarcado {
    enum Cor: String, Codable, CaseIterable {
        case lima, amarelo, lilas

        var nome: String {
            switch self {
            case .lima: "Lima"
            case .amarelo: "Amarelo"
            case .lilas: "Lilás"
            }
        }

        /// A cor cheia (bolinha da folha).
        var cor: Color {
            switch self {
            case .lima: .freaks
            case .amarelo: .atos
            case .lilas: .hope
            }
        }

        /// O fundo suave atrás do versículo, nos dois modos.
        var marca: Color { cor.opacity(0.4) }
    }

    #Unique<VersiculoMarcado>([\.livro, \.capitulo, \.versiculo])

    var livro: String
    var capitulo: Int
    var versiculo: Int
    var cor: Cor
    var marcadoEm: Date

    init(livro: String, capitulo: Int, versiculo: Int, cor: Cor, marcadoEm: Date = .now) {
        self.livro = livro
        self.capitulo = capitulo
        self.versiculo = versiculo
        self.cor = cor
        self.marcadoEm = marcadoEm
    }
}
