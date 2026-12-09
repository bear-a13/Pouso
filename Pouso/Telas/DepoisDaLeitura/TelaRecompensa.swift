import SwiftData
import SwiftUI

// Tela 8: Recompensa. Os apps já voltaram ao terminar a leitura; aqui só comemora.
// O Teo pula em loop (Teo / Pulando do Figma).
struct TelaRecompensa: View {
    let registro: RegistroDoDia
    var aoVoltar: () -> Void = {}
    /// Abre o registro de hoje no Diário (9b).
    var aoVerDiario: () -> Void = {}

    @Environment(\.modelContext) private var contexto
    @State private var sequencia = 0

    var body: some View {
        // A leitura que fecha o plano mostra a E5 no lugar da Recompensa.
        if Plano.concluido {
            TelaPlanoConcluido(aoVoltar: aoVoltar, aoVerDiario: aoVerDiario)
        } else {
            recompensa
        }
    }

    private var recompensa: some View {
        VStack(spacing: 0) {
            Celebracao {
                Teo(pose: .celebrando, tamanho: 250)
                    .movimento(.pulando, largura: 250)
            }
            .frame(width: 340, height: 328)
            .padding(.top, 8)

            Spacer(minLength: 16)

            VStack(spacing: 8) {
                Text("Leitura feita!")
                    .font(.tituloCelebracao)
                    .foregroundStyle(.hojeTexto)
                Text("\(sequencia) \(sequencia == 1 ? "dia seguido" : "dias seguidos"). Seus apps já voltaram.")
                    .font(.corpo)
                    .foregroundStyle(.texto)
            }
            .multilineTextAlignment(.center)

            LinhaAdaptavel(espaco: 14) {
                CardConquista(rotulo: "Sequência", icone: "bolt.fill", numero: "\(sequencia)",
                              unidade: sequencia == 1 ? "dia" : "dias", cor: .atos, miolo: .atosClaro, tinta: .atos7)
                CardConquista(rotulo: "Capítulos", icone: "book.fill", numero: "\(Plano.lidos.count)",
                              unidade: Plano.lidos.count == 1 ? "lido" : "lidos", cor: .freaks, miolo: .freaksClaro, tinta: .freaks7)
                CardConquista(rotulo: "Tempo", icone: "gauge.with.dots.needle.33percent",
                              numero: tempo, unidade: "min", cor: .hope, miolo: .hopeClaro, tinta: .hope6)
            }
            .padding(.top, 40)

            Spacer(minLength: 24)

            VStack(spacing: 12) {
                Button(action: aoVoltar) {
                    Label("Voltar pro Hoje", systemImage: "arrow.right")
                        .font(.botaoBricolage)
                }
                .buttonStyle(.principal(altura: 62, raio: 22))
                Button(action: aoVerDiario) {
                    Label("Ver no diário", systemImage: "calendar")
                        .font(.botaoBricolage)
                }
                .buttonStyle(.secundario(altura: 62, raio: 22))
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .rolaSeNaoCouber()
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
