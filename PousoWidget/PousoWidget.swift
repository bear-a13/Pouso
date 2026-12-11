import SwiftUI
import WidgetKit

// E7 · Widgets (proposta 2B do Figma): a Sequência (pequeno, médio e tela bloqueada) e o Versículo do dia.
// Os dados vêm do ResumoDoDia que o app grava no App Group. As vistas ficam em CenasDoWidget,
// junto com a galeria de teste do app.

struct Entrada: TimelineEntry {
    let date: Date
    let resumo: ResumoDoDia
}

struct Provedor: TimelineProvider {
    func placeholder(in context: Context) -> Entrada { Entrada(date: .now, resumo: .exemplo) }

    func getSnapshot(in context: Context, completion: @escaping (Entrada) -> Void) {
        completion(Entrada(date: .now, resumo: (ResumoDoDia.salvo ?? .exemplo).em(.now)))
    }

    /// Uma entrada a cada 3 horas, no horário do pouso, às 20h ("acaba hoje"),
    /// no fim do "um tempo" e na virada do dia. O iOS recebe o dia inteiro de uma vez.
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entrada>) -> Void) {
        let resumo = ResumoDoDia.salvo ?? .exemplo
        let agora = Date.now
        let calendario = Calendar.current
        let hoje = calendario.startOfDay(for: agora)
        let amanha = calendario.date(byAdding: .day, value: 1, to: hoje) ?? agora.addingTimeInterval(86_400)
        let limite = calendario.date(byAdding: .hour, value: 4, to: amanha) ?? amanha

        var datas: Set<Date> = [agora, amanha]
        for dia in [hoje, amanha] {
            for hora in stride(from: 0, to: 24, by: 3) {
                if let data = calendario.date(bySettingHour: hora, minute: 0, second: 0, of: dia) { datas.insert(data) }
            }
            datas.insert(resumo.horaDaPausa(em: dia, calendario: calendario))
            if let noite = calendario.date(bySettingHour: EstadoDaSequencia.horaDaNoite, minute: 0, second: 0, of: dia) {
                datas.insert(noite)
            }
        }
        if let fim = resumo.umTempoAte { datas.insert(fim) }

        let entradas = datas
            .filter { $0 >= agora && $0 <= limite }
            .sorted()
            .map { Entrada(date: $0, resumo: resumo.em($0, calendario: calendario)) }
        completion(Timeline(entries: entradas, policy: .atEnd))
    }
}

@main
struct WidgetsDoPouso: WidgetBundle {
    var body: some Widget {
        WidgetDaSequencia()
        WidgetDoVersiculo()
    }
}

// MARK: - Sequência (proposta 2B)

struct VistaDaSequencia: View {
    let entrada: Entrada
    @Environment(\.widgetFamily) private var familia

    var body: some View {
        let resumo = entrada.resumo
        Group {
            switch familia {
            case .systemSmall:
                SequenciaPequeno(resumo: resumo, data: entrada.date)
                    .widgetURL(URL(string: "pouso://diario"))
            case .systemMedium:
                SequenciaMedio(resumo: resumo, data: entrada.date)
                    .widgetURL(URL(string: resumo.feita ? "pouso://hoje" : "pouso://leitura"))
            case .accessoryCircular:
                SequenciaCircular(resumo: resumo)
            case .accessoryInline:
                SequenciaEmLinha(resumo: resumo)
            default:
                SequenciaRetangular(resumo: resumo, data: entrada.date)
            }
        }
        .containerBackground(for: .widget) {
            FundoDaSequencia(resumo: resumo, data: entrada.date, medio: familia == .systemMedium)
        }
    }
}

struct WidgetDaSequencia: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PousoSequencia", provider: Provedor()) { entrada in
            VistaDaSequencia(entrada: entrada)
        }
        .configurationDisplayName("Sequência")
        .description("Não deixa seu pouso acabar hoje.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline])
        .contentMarginsDisabled()
    }
}

// MARK: - Versículo do dia

struct VistaDoVersiculo: View {
    let entrada: Entrada
    @Environment(\.widgetFamily) private var familia

    var body: some View {
        Group {
            if familia == .accessoryRectangular {
                VersiculoRetangular(resumo: entrada.resumo)
            } else {
                VersiculoMedio(resumo: entrada.resumo)
            }
        }
        .widgetURL(URL(string: "pouso://hoje"))
        .containerBackground(for: .widget) { Color.card }
    }
}

struct WidgetDoVersiculo: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PousoVersiculo", provider: Provedor()) { entrada in
            VistaDoVersiculo(entrada: entrada)
        }
        .configurationDisplayName("Versículo do dia")
        .description("Um versículo por dia, na versão que você escolheu.")
        .supportedFamilies([.systemMedium, .accessoryRectangular])
        .contentMarginsDisabled()
    }
}

#Preview(as: .systemSmall) {
    WidgetDaSequencia()
} timeline: {
    Entrada(date: .now, resumo: .exemplo)
}
