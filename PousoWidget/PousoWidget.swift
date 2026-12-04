import SwiftUI
import WidgetKit

// Widget provisório: só existe pra o target compilar. O de verdade vem depois.
struct Entrada: TimelineEntry { let date: Date }

struct Provedor: TimelineProvider {
    func placeholder(in context: Context) -> Entrada { Entrada(date: .now) }
    func getSnapshot(in context: Context, completion: @escaping (Entrada) -> Void) { completion(Entrada(date: .now)) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entrada>) -> Void) {
        completion(Timeline(entries: [Entrada(date: .now)], policy: .never))
    }
}

@main
struct PousoWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PousoWidget", provider: Provedor()) { _ in
            Text("Pouso").containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Pouso")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
