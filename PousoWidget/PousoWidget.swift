import SwiftUI
import WidgetKit

// E7 · Widget. Médio: a leitura de hoje (toque abre a leitura). Pequeno: a sequência (toque abre o Diário).
// Os dados vêm do ResumoDoDia que o app grava no App Group. As cenas e frases do Teo
// ficam em CenasDoWidget, junto com a galeria de teste do app.

struct Entrada: TimelineEntry {
    let date: Date
    let resumo: ResumoDoDia
}

struct Provedor: TimelineProvider {
    func placeholder(in context: Context) -> Entrada { Entrada(date: .now, resumo: .exemplo) }

    func getSnapshot(in context: Context, completion: @escaping (Entrada) -> Void) {
        completion(Entrada(date: .now, resumo: (ResumoDoDia.salvo ?? .exemplo).em(.now)))
    }

    /// Uma entrada a cada troca de cena (blocos de 3 horas), no horário do pouso, na hora da noite,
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
            if let noite = calendario.date(bySettingHour: Momento.horaDaNoite, minute: 0, second: 0, of: dia) {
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

struct VistaDoWidget: View {
    let entrada: Entrada
    @Environment(\.widgetFamily) private var familia

    var body: some View {
        let pequeno = familia == .systemSmall
        let sorteio = Sorteio(resumo: entrada.resumo, data: entrada.date, pequeno: pequeno)
        Group {
            if pequeno {
                WidgetPequeno(resumo: entrada.resumo, cena: sorteio.cena, frase: sorteio.frase)
                    .widgetURL(URL(string: "pouso://diario"))
            } else {
                WidgetMedio(resumo: entrada.resumo, data: entrada.date, cena: sorteio.cena, frase: sorteio.frase)
                    .widgetURL(URL(string: entrada.resumo.feita ? "pouso://hoje" : "pouso://leitura"))
            }
        }
        .containerBackground(for: .widget) {
            FundoDaCena(fundo: sorteio.cena.fundo, pequeno: pequeno)
        }
    }
}

@main
struct PousoWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PousoWidget", provider: Provedor()) { entrada in
            VistaDoWidget(entrada: entrada)
        }
        .configurationDisplayName("Pouso")
        .description("O Teo com a leitura de hoje e a sua sequência.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

#Preview(as: .systemMedium) {
    PousoWidget()
} timeline: {
    Entrada(date: .now, resumo: .exemplo)
}

#Preview(as: .systemSmall) {
    PousoWidget()
} timeline: {
    Entrada(date: .now, resumo: .exemplo)
}
