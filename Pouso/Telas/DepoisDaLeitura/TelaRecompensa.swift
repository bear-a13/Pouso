import SwiftData
import SwiftUI

// Tela 8: Recompensa. Os apps já voltaram ao terminar a leitura; aqui só comemora.
// O Teo pulando e o confete animado ficam pro polimento (por enquanto parados).
struct TelaRecompensa: View {
    let registro: RegistroDoDia
    /// "Voltar pro Hoje" e, por enquanto, "Ver no diário" (até a 9b existir).
    var aoVoltar: () -> Void = {}

    @Environment(\.modelContext) private var contexto
    @State private var sequencia = 0

    var body: some View {
        VStack(spacing: 0) {
            Celebracao {
                Teo(pose: .celebrando, tamanho: 250)
            }
            .frame(width: 340, height: 328)
            .padding(.top, 8)

            Spacer(minLength: 16)

            VStack(spacing: 10) {
                Text("Leitura feita!")
                    .font(.tituloCelebracao)
                    .foregroundStyle(.hojeTexto)
                Text("\(sequencia) \(sequencia == 1 ? "dia seguido" : "dias seguidos"). Seus apps já voltaram.")
                    .font(.corpo)
                    .foregroundStyle(.texto)
            }
            .multilineTextAlignment(.center)

            HStack(spacing: 14) {
                CardConquista(rotulo: "Sequência", icone: "bolt.fill", numero: "\(sequencia)",
                              unidade: sequencia == 1 ? "dia" : "dias", cor: .atos, miolo: .atosClaro)
                CardConquista(rotulo: "Capítulos", icone: "book.fill", numero: "\(Plano.lidos.count)",
                              unidade: Plano.lidos.count == 1 ? "lido" : "lidos", cor: .freaks, miolo: .freaksClaro)
                CardConquista(rotulo: "Tempo", icone: "gauge.with.dots.needle.33percent",
                              numero: tempo, unidade: "min", cor: .hope, miolo: .hopeClaro)
            }
            .padding(.top, 24)

            Spacer(minLength: 24)

            VStack(spacing: 12) {
                Button(action: aoVoltar) {
                    Label("Voltar pro Hoje", systemImage: "arrow.right")
                        .font(.botaoBricolage)
                }
                .buttonStyle(.principal)
                Button(action: aoVoltar) {
                    Label("Ver no diário", systemImage: "calendar")
                        .font(.botaoBricolage)
                }
                .buttonStyle(.secundario)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.fundo)
        .navigationBarBackButtonHidden()
        .onAppear { sequencia = Registros.sequencia(em: contexto) }
    }

    /// Minutos:segundos, mesmo passando de 1 hora (ex.: 72:05).
    private var tempo: String {
        let s = registro.duracaoSegundos
        return "\(s / 60):" + String(format: "%02d", s % 60)
    }
}

#Preview {
    let registro = RegistroDoDia(data: .now, livro: "JHN", capitulo: 4, duracaoSegundos: 312)
    return NavigationStack { TelaRecompensa(registro: registro) }
        .modelContainer(for: RegistroDoDia.self, inMemory: true)
}
