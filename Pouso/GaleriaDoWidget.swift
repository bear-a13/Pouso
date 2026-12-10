#if DEBUG
import SwiftUI

/// Todas as cenas do widget, por momento, no claro ou no escuro. Abre pela tela de teste.
struct GaleriaDoWidget: View {
    @State private var escuro = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    ForEach(Momento.allCases, id: \.self) { momento in
                        secao(momento)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity)
            }
            .background(.fundo)
            .navigationTitle("Widget")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Toggle("Escuro", isOn: $escuro).toggleStyle(.switch)
            }
        }
        .environment(\.colorScheme, escuro ? .dark : .light)
    }

    private func secao(_ momento: Momento) -> some View {
        let (resumo, data) = Self.exemplo(momento)
        let cenas = Biblioteca.cenas(momento)
        let frases = FrasesDoTeo.frases(momento, resumo: resumo)
        let curtas = FrasesDoTeo.curtas(momento, resumo: resumo)
        return VStack(alignment: .leading, spacing: 12) {
            Text(Self.nome(momento))
                .font(.headline)
                .foregroundStyle(.texto)
            ForEach(cenas.indices, id: \.self) { indice in
                let cena = cenas[indice]
                WidgetMedio(resumo: resumo, data: data, cena: cena, frase: frases[indice % frases.count])
                    .frame(width: 338, height: 158)
                    .background { FundoDaCena(fundo: cena.fundo, pequeno: false) }
                    .clipShape(.rect(cornerRadius: 22))
            }
            LazyVGrid(columns: [GridItem(.fixed(158)), GridItem(.fixed(158))], alignment: .leading, spacing: 16) {
                ForEach(cenas.indices, id: \.self) { indice in
                    let cena = cenas[indice]
                    WidgetPequeno(resumo: resumo, cena: cena, frase: curtas[indice % curtas.count])
                        .frame(width: 158, height: 158)
                        .background { FundoDaCena(fundo: cena.fundo, pequeno: true) }
                        .clipShape(.rect(cornerRadius: 22))
                }
            }
        }
    }

    private static func nome(_ momento: Momento) -> String {
        switch momento {
        case .antes: "Antes do horário"
        case .pouso: "Hora do pouso"
        case .noite: "Noite, sem leitura"
        case .umTempo: "Um tempo"
        case .feita: "Leitura feita"
        case .recomeco: "Recomeço"
        case .diaLivre: "Dia livre"
        }
    }

    /// O resumo de verdade, ajustado pra cair no momento pedido.
    private static func exemplo(_ momento: Momento) -> (ResumoDoDia, Date) {
        let calendario = Calendar.current
        let hoje = calendario.startOfDay(for: .now)
        func emHora(_ hora: Int) -> Date { calendario.date(bySettingHour: hora, minute: 0, second: 0, of: hoje) ?? hoje }

        var resumo = (ResumoDoDia.salvo ?? .exemplo).em(.now)
        resumo.feita = false
        resumo.umTempoAte = nil
        resumo.ativoHoje = true
        resumo.recomeco = false
        resumo.hora = 7
        resumo.minuto = 0
        resumo.sequencia = max(resumo.sequencia, 4)
        if resumo.apps == 0 { resumo.apps = 3 }
        if resumo.liberadosAte.isEmpty { resumo.liberadosAte = "até amanhã, 7:00" }
        var data = emHora(14)

        switch momento {
        case .antes:
            resumo.hora = 9
            data = emHora(8)
        case .pouso:
            break
        case .noite:
            data = emHora(21)
        case .umTempo:
            resumo.umTempoAte = data.addingTimeInterval(15 * 60)
        case .feita:
            resumo.feita = true
        case .recomeco:
            resumo.recomeco = true
            resumo.sequencia = 0
        case .diaLivre:
            resumo.ativoHoje = false
        }
        return (resumo, data)
    }
}

#Preview {
    GaleriaDoWidget()
}
#endif
