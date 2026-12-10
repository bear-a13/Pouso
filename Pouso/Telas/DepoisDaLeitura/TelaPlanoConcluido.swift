import SwiftData
import SwiftUI

// E5: Plano concluído. Aparece no lugar da Recompensa quando a última leitura fecha o plano.
struct TelaPlanoConcluido: View {
    var aoVoltar: () -> Void = {}
    /// Abre o Diário.
    var aoVerDiario: () -> Void = {}

    @Environment(\.modelContext) private var contexto
    @Query private var registros: [RegistroDoDia]
    @State private var sequencia = 0
    @State private var escolhendo = false

    private var nomeLivro: String { Biblia.livro(Plano.livro)?.nome ?? "" }
    private var frases: Int {
        registros.filter { $0.status == .feito && !($0.oQueFicou ?? "").isEmpty }.count
    }

    var body: some View {
        VStack(spacing: 0) {
            Celebracao {
                Teo(pose: .celebrando, tamanho: 250)
                    .movimento(.pulando, largura: 250)
            }
            .frame(width: 340, height: 328)
            .padding(.top, 8)

            Spacer(minLength: 16)

            VStack(spacing: 8) {
                Text("\(nomeLivro) completo!")
                    .font(.tituloCelebracao)
                    .foregroundStyle(.hojeTexto)
                Text("\(Plano.totalCapitulos) capítulos e \(frases) \(frases == 1 ? "frase tua" : "frases tuas"). Que caminhada!")
                    .font(.corpo)
                    .foregroundStyle(.texto)
            }
            .multilineTextAlignment(.center)

            LinhaAdaptavel(espaco: 14) {
                CardConquista(rotulo: "Capítulos", icone: "bolt.fill", numero: "\(Plano.totalCapitulos)",
                              unidade: "lidos", cor: .atos, miolo: .atosClaro, tinta: .atos7)
                CardConquista(rotulo: "Frases", icone: "book.fill", numero: "\(frases)",
                              unidade: frases == 1 ? "salva" : "salvas", cor: .freaks, miolo: .freaksClaro, tinta: .freaks7)
                CardConquista(rotulo: "Sequência", icone: "gauge.with.dots.needle.67percent", numero: "\(sequencia)",
                              unidade: sequencia == 1 ? "dia" : "dias", cor: .hope, miolo: .hopeClaro, tinta: .hope6)
            }
            .padding(.top, 24)

            Spacer(minLength: 24)

            VStack(spacing: 12) {
                Button { escolhendo = true } label: {
                    Label("Escolher o próximo plano", systemImage: "arrow.right")
                        .font(.botaoBricolage)
                }
                .buttonStyle(.principal(altura: 62, raio: 22))
                Button(action: aoVerDiario) {
                    Label("Ver meu diário de \(nomeLivro)", systemImage: "calendar")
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
        .navigationDestination(isPresented: $escolhendo) {
            TelaProximoPlano(aoComecar: aoVoltar)
        }
    }
}

#Preview {
    NavigationStack { TelaPlanoConcluido() }
        .modelContainer(for: RegistroDoDia.self, inMemory: true)
}
