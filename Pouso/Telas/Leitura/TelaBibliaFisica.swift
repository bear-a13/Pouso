import SwiftData
import SwiftUI

// Tela E2: ler na Bíblia de papel. Cronômetro só pra acompanhar, sem cobrança:
// "Terminei a leitura" conclui o dia igual à leitura no app (modo "Bíblia física") e segue pra 7.
struct TelaBibliaFisica: View {
    var livro = Plano.livro
    var capitulos = Plano.capitulosDeHoje

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var contexto
    @State private var cronometro = Cronometro()
    @State private var registroFeito: RegistroDoDia?
    @State private var mostrarRecompensa = false

    private var nomeLivro: String { Biblia.livro(livro)?.nome ?? "" }
    private var capitulo: Int { capitulos[0] }
    private var totalVersiculos: Int { Biblia.capitulo(livro, capitulo).count }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        abraEm
                        tempo
                        Text("Sem cobrança: quando terminar, é só confirmar. O dia conta igual.")
                            .font(.callout)
                            .lineSpacing(3)
                            .foregroundStyle(.texto2)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
                }
                .scrollBounceBehavior(.basedOnSize)

                Button("Terminei a leitura", action: terminar)
                    .buttonStyle(.principal)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
            }
            .background(.fundo)
            .navigationTitle("Bíblia física")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Voltar", systemImage: "chevron.left") { dismiss() }
                }
            }
            .navigationDestination(item: $registroFeito) { registro in
                TelaOQueFicou(registro: registro) { mostrarRecompensa = true }
                    .navigationDestination(isPresented: $mostrarRecompensa) {
                        TelaRecompensa(registro: registro) {
                            dismiss()
                        } aoVerDiario: {
                            // Trocar o destino fecha esta tela; as Abas vão pro Diário.
                            Navegacao.shared.destino = "diario"
                        }
                    }
            }
        }
    }

    /// "abra sua Bíblia em / João 4 / versículos 1 a 42", com o Teo lendo saindo pelo canto.
    private var abraEm: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("abra sua Bíblia em\u{202F}")
                .font(.teoManuscrito(26))
                .foregroundStyle(.atos4)
            Text(capitulos.count > 1 ? "\(nomeLivro) \(capitulo)–\(capitulos.last ?? capitulo)" : "\(nomeLivro) \(capitulo)")
                .font(.tituloBibliaFisica)
                .foregroundStyle(.texto)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(capitulos.count > 1 ? "capítulos \(capitulo) a \(capitulos.last ?? capitulo)" : "versículos 1 a \(totalVersiculos)")
                .font(.callout.weight(.medium))
                .foregroundStyle(.texto)
        }
        .padding(22)
        .frame(maxWidth: .infinity, minHeight: 300, alignment: .topLeading)
        .background(alignment: .bottomTrailing) {
            Teo(pose: .lendo, tamanho: 170)
                .offset(x: -4, y: 27)
                .accessibilityHidden(true)
        }
        .background(.iaSuperficie)
        .clipShape(.rect(cornerRadius: 30))
        .accessibilityElement(children: .combine)
    }

    /// Card amarelo "lendo há 04:32" com pausar/continuar.
    private var tempo: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text("lendo há\u{202F}")
                    .font(.teoManuscrito(22))
                TimelineView(.periodic(from: .now, by: 1)) { contexto in
                    Text(Self.formatar(cronometro.decorrido(em: contexto.date)))
                        .font(.cronometro)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                }
            }
            .foregroundStyle(.atos7)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)

            Button {
                cronometro.alternar()
            } label: {
                Group {
                    if cronometro.rodando {
                        Text("II").font(.title3.bold())
                    } else {
                        Image(systemName: "play.fill").font(.title3)
                    }
                }
                .foregroundStyle(.hojeTexto)
                .frame(width: 52, height: 52)
                .background(.sobreCor, in: .circle)
            }
            .accessibilityLabel(cronometro.rodando ? "Pausar" : "Continuar")
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 18)
        .background(.atos, in: .rect(cornerRadius: 28))
    }

    private func terminar() {
        Plano.concluirHoje()
        registroFeito = Registros.concluirLeitura(
            livro: livro, capitulos: capitulos,
            duracao: cronometro.decorrido(em: .now),
            modo: .bibliaFisica, em: contexto)
    }

    /// "04:32"; passando de uma hora, "1:04:32".
    static func formatar(_ segundos: TimeInterval) -> String {
        let total = Int(segundos)
        let (h, m, s) = (total / 3600, total / 60 % 60, total % 60)
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%02d:%02d", m, s)
    }
}

/// Tempo de leitura com pausa: soma os trechos em que estava rodando.
private struct Cronometro {
    private var acumulado: TimeInterval = 0
    private var desde: Date? = .now

    var rodando: Bool { desde != nil }

    func decorrido(em agora: Date) -> TimeInterval {
        acumulado + (desde.map { agora.timeIntervalSince($0) } ?? 0)
    }

    mutating func alternar() {
        if let desde {
            acumulado += Date.now.timeIntervalSince(desde)
            self.desde = nil
        } else {
            desde = .now
        }
    }
}

#Preview {
    TelaBibliaFisica()
}
