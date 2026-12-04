import Foundation
import SwiftData

/// Onde os registros do dia vivem (no App Group, pro widget ler depois) e os atalhos pra mexer neles.
enum Registros {
    static let container: ModelContainer = {
        let esquema = Schema([RegistroDoDia.self])
        let grupo = ModelConfiguration(schema: esquema, groupContainer: .identifier(AppGroup.id))
        if let container = try? ModelContainer(for: esquema, configurations: grupo) {
            return container
        }
        // Sem App Group (ex.: build sem assinatura), guarda no próprio app.
        return try! ModelContainer(for: esquema, configurations: ModelConfiguration(schema: esquema))
    }()

    /// O registro de um dia, se existir.
    static func registro(de dia: Date, em contexto: ModelContext) -> RegistroDoDia? {
        let inicio = Calendar.current.startOfDay(for: dia)
        let busca = FetchDescriptor<RegistroDoDia>(predicate: #Predicate { $0.data == inicio })
        return try? contexto.fetch(busca).first
    }

    /// "Terminei a leitura": marca o dia como feito com o capítulo e o tempo de leitura.
    @discardableResult
    static func concluirLeitura(livro: String, capitulo: Int, duracao: TimeInterval,
                                modo: RegistroDoDia.Modo = .app, em contexto: ModelContext) -> RegistroDoDia {
        let hoje = Date.now
        let registro = registro(de: hoje, em: contexto) ?? {
            let novo = RegistroDoDia(data: hoje, livro: livro, capitulo: capitulo)
            contexto.insert(novo)
            return novo
        }()
        registro.status = .feito
        registro.modo = modo
        registro.livro = livro
        registro.capitulo = capitulo
        registro.duracaoSegundos = Int(duracao)
        try? contexto.save()
        return registro
    }
}
