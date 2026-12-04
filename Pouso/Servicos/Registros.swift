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

    /// Dias ativos seguidos com leitura feita, até hoje. Dias fora dos escolhidos não quebram.
    /// Hoje ainda sem leitura não quebra (o dia não acabou).
    static func sequencia(em contexto: ModelContext) -> Int {
        let busca = FetchDescriptor<RegistroDoDia>(sortBy: [SortDescriptor(\.data)])
        return sequencia(de: (try? contexto.fetch(busca)) ?? [])
    }

    /// Mesma conta, a partir dos registros já carregados (em ordem de data).
    static func sequencia(de registros: [RegistroDoDia], ate agora: Date = .now) -> Int {
        guard let primeiro = registros.first?.data else { return 0 }
        let feitos = Set(registros.filter { $0.status == .feito }.map(\.data))
        let calendario = Calendar.current
        let ativos = Ajustes.shared.dias
        let hoje = calendario.startOfDay(for: agora)
        var dia = hoje
        var total = 0
        while dia >= primeiro {
            if feitos.contains(dia) {
                total += 1
            } else if ativos.contains(calendario.component(.weekday, from: dia)), dia != hoje {
                break
            }
            guard let anterior = calendario.date(byAdding: .day, value: -1, to: dia) else { break }
            dia = anterior
        }
        return total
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
