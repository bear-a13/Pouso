#if DEBUG
import SwiftUI

/// Os widgets em cada estado, no claro ou no escuro. Abre pela tela de teste.
struct GaleriaDoWidget: View {
    @State private var escuro = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    sequencia
                    versiculo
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

    /// Os 4 estados do pequeno e o médio de dia, às 20h e depois de ler.
    private var sequencia: some View {
        VStack(alignment: .leading, spacing: 12) {
            titulo("Sequência")
            LazyVGrid(columns: [GridItem(.fixed(158)), GridItem(.fixed(158))], alignment: .leading, spacing: 16) {
                ForEach(Exemplo.allCases, id: \.self) { exemplo in
                    let (resumo, data) = exemplo.resumo
                    SequenciaPequeno(resumo: resumo, data: data)
                        .frame(width: 158, height: 158)
                        .background { FundoDaSequencia(resumo: resumo, data: data, medio: false) }
                        .clipShape(.rect(cornerRadius: 22))
                }
            }
            ForEach([Exemplo.antes, .noite, .feita], id: \.self) { exemplo in
                let (resumo, data) = exemplo.resumo
                SequenciaMedio(resumo: resumo, data: data)
                    .frame(width: 338, height: 158)
                    .background { FundoDaSequencia(resumo: resumo, data: data, medio: true) }
                    .clipShape(.rect(cornerRadius: 22))
            }
        }
    }

    private var versiculo: some View {
        VStack(alignment: .leading, spacing: 12) {
            titulo("Versículo do dia")
            VersiculoMedio(resumo: Exemplo.antes.resumo.0)
                .frame(width: 338, height: 158)
                .background(.card)
                .clipShape(.rect(cornerRadius: 22))
        }
    }

    private func titulo(_ texto: String) -> some View {
        Text(texto)
            .font(.headline)
            .foregroundStyle(.texto)
    }

    /// O resumo de verdade, ajustado pra cair em cada estado.
    private enum Exemplo: CaseIterable {
        case antes, feita, noite, recomeco

        var resumo: (ResumoDoDia, Date) {
            let calendario = Calendar.current
            let hoje = calendario.startOfDay(for: .now)
            func emHora(_ hora: Int) -> Date { calendario.date(bySettingHour: hora, minute: 0, second: 0, of: hoje) ?? hoje }

            var resumo = (ResumoDoDia.salvo ?? .exemplo).em(.now)
            resumo.feita = false
            resumo.umTempoAte = nil
            resumo.ativoHoje = true
            resumo.recomeco = false
            resumo.sequencia = max(resumo.sequencia, 4)
            var data = emHora(14)

            switch self {
            case .antes:
                data = emHora(8)
            case .feita:
                resumo.feita = true
            case .noite:
                data = emHora(21)
            case .recomeco:
                resumo.recomeco = true
                resumo.sequencia = 0
            }
            return (resumo, data)
        }
    }
}

#Preview {
    GaleriaDoWidget()
}
#endif
