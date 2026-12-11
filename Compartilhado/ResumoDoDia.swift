import Foundation

/// O que o widget mostra, calculado pelo app e guardado no App Group.
/// O widget não lê a Bíblia nem os registros: só este resumo.
/// Se o dia virar antes de o app abrir de novo, o widget usa os campos `proxima…` e empurra a semana.
nonisolated struct ResumoDoDia: Codable {
    /// Início do dia a que o resumo se refere.
    var dia: Date
    /// "João 4" ou "João 4–5".
    var leitura: String
    /// "A mulher samaritana".
    var titulo: String
    var minutos: Int
    var feita: Bool
    var ativoHoje: Bool
    /// A leitura do próximo dia (pro widget, se o dia virar antes de o app abrir).
    var proximaLeitura: String
    var proximoTitulo: String
    var proximosMinutos: Int
    /// Apps e categorias escolhidos.
    var apps: Int
    var sequencia: Int
    /// Os últimos 7 dias, de 6 dias atrás até hoje: true se teve leitura.
    var ultimos7: [Bool]
    /// "até amanhã, 7:00".
    var liberadosAte: String
    /// Fim do "um tempo" em andamento.
    var umTempoAte: Date?
    var umTempoMinutos: Int
    /// Primeiro nome, pras frases do Teo.
    var nome: String
    /// Ontem era dia de leitura e ficou sem (mesma regra da Hoje).
    var recomeco: Bool
    /// Horário do pouso.
    var hora: Int
    var minuto: Int
    /// Dias de leitura: 1 = domingo … 7 = sábado.
    var diasAtivos: [Int]

    // Opcionais: um resumo gravado antes deles ainda abre.
    /// O primeiro capítulo de hoje e do próximo dia, e quantos o livro tem (a barra "faltam 17").
    var capitulo: Int?
    var proximoCapitulo: Int?
    var totalCapitulos: Int?
    /// A maior sequência que a pessoa já fez.
    var recorde: Int?
    /// "amanhã" ou o próximo dia de leitura ("segunda").
    var voltaQuando: String?
    /// O versículo do dia e o do próximo dia, já na versão escolhida.
    var versiculo: String?
    var versiculoReferencia: String?
    var proximoVersiculo: String?
    var proximaReferencia: String?

    private static let chave = "resumoDoDia"

    static var salvo: ResumoDoDia? {
        guard let dados = AppGroup.defaults.data(forKey: chave) else { return nil }
        return try? JSONDecoder().decode(ResumoDoDia.self, from: dados)
    }

    func salvar() {
        AppGroup.defaults.set(try? JSONEncoder().encode(self), forKey: Self.chave)
    }

    /// O resumo visto num outro dia (o widget roda à meia-noite sem o app abrir).
    func em(_ data: Date, calendario: Calendar = .current) -> ResumoDoDia {
        let outroDia = calendario.startOfDay(for: data)
        let dias = calendario.dateComponents([.day], from: dia, to: outroDia).day ?? 0
        guard dias > 0 else { return self }
        func ativo(_ dias: Int) -> Bool {
            guard let data = calendario.date(byAdding: .day, value: dias, to: dia) else { return false }
            return diasAtivos.contains(calendario.component(.weekday, from: data))
        }
        var novo = self
        novo.dia = outroDia
        if feita {
            novo.leitura = proximaLeitura
            novo.titulo = proximoTitulo
            novo.minutos = proximosMinutos
            novo.capitulo = proximoCapitulo
        }
        if let proximoVersiculo, let proximaReferencia {
            novo.versiculo = proximoVersiculo
            novo.versiculoReferencia = proximaReferencia
        }
        // Sem leitura num dia ativo, a sequência acaba (igual à conta do app).
        let ficouSem = !feita && ativoHoje
        let pulouAlgum = dias > 1 && (1..<dias).contains(where: ativo)
        if ficouSem || pulouAlgum { novo.sequencia = 0 }
        novo.ativoHoje = ativo(dias)
        // Recomeço: o dia anterior ao novo era ativo e ficou sem leitura.
        novo.recomeco = dias == 1 ? ficouSem : ativo(dias - 1)
        novo.feita = false
        novo.umTempoAte = nil
        let vazios = Array(repeating: false, count: min(dias, 7))
        novo.ultimos7 = Array((ultimos7 + vazios).suffix(7))
        return novo
    }

    /// Quando os apps pausam no dia de `data`.
    func horaDaPausa(em data: Date, calendario: Calendar = .current) -> Date {
        calendario.date(bySettingHour: hora, minute: minuto, second: 0, of: data) ?? data
    }
}
