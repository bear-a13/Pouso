import SwiftUI

// Tela 10: Pombos, a aba do Teo. A conversa não fica guardada,
// então a linha do Teo mostra a fala dele de hoje (a mesma do Hoje).
struct TelaPombos: View {
    @State private var caminho: [Abertura] = []
    /// Ressalva de uma vez por sessão: o Teo é IA e pode errar.
    @State private var mostrarRessalva = true

    /// O que abre a conversa: o botão (sem pergunta) ou uma sugestão (já enviada).
    struct Abertura: Hashable {
        var pergunta: String?
    }

    private var livro: String { Plano.livro }
    private var capitulo: Int { Plano.capituloDeHoje }
    private var guia: Guia? { Biblia.guia(livro, capitulo) }
    private var leitura: String { "\(Biblia.livro(livro)?.nome ?? "") \(capitulo)" }

    private var tituloPombos: some View {
        Text("Pombos")
            .font(.tituloGrande)
            .foregroundStyle(.texto)
    }

    var body: some View {
        NavigationStack(path: $caminho) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Com texto grande, o selo desce pra baixo do título em vez de quebrar "Pombos".
                    ViewThatFits(in: .horizontal) {
                        HStack {
                            tituloPombos
                            Spacer()
                            SeloIA()
                        }
                        VStack(alignment: .leading, spacing: 10) {
                            tituloPombos
                            SeloIA()
                        }
                    }

                    if mostrarRessalva {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("O Teo é uma IA e pode errar. Dúvida maior? Fala com a sua liderança.")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.texto2)
                                .fixedSize(horizontal: false, vertical: true)
                            Button("Entendi") { mostrarRessalva = false }
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.iaTextoPequeno)
                        }
                        .cartao()
                    }

                    VStack(spacing: 16) {
                        linhaDoTeo
                        Button {
                            caminho.append(Abertura())
                        } label: {
                            Label("Conversar com o Teo", systemImage: "quote.bubble.fill")
                                .font(.headline)
                                .foregroundStyle(.base)
                                .frame(maxWidth: .infinity, minHeight: 52)
                                .background(.hope, in: .capsule)
                        }
                    }

                    if let perguntas = guia?.perguntas, !perguntas.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Pergunta pro Teo sobre \(leitura)")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.texto2)
                            ForEach(perguntas, id: \.self) { pergunta in
                                sugestao(pergunta)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(.fundo)
            .navigationDestination(for: Abertura.self) { abertura in
                TelaConversa(livro: livro, capitulo: capitulo, perguntaInicial: abertura.pergunta)
            }
        }
    }

    private var linhaDoTeo: some View {
        HStack(alignment: .top, spacing: 14) {
            MiniaturaTeo(pose: .rostoCurioso, tamanho: 48, fundo: .hopeClaro)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text("Teo")
                        .font(.headline)
                        .foregroundStyle(.texto)
                    Text("seu pombo")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.iaCardTexto)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(.iaCard, in: .capsule)
                }
                if let fala = guia?.teo {
                    Text(fala)
                        .font(.subheadline)
                        .foregroundStyle(.texto2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    private func sugestao(_ pergunta: String) -> some View {
        Button {
            caminho.append(Abertura(pergunta: pergunta))
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "sparkles")
                    .foregroundStyle(.iaTexto)
                Text(pergunta)
                    .font(.body)
                    .foregroundStyle(.texto)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.texto2)
            }
            .padding(16)
            .background(.card, in: .rect(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

struct SeloIA: View {
    var body: some View {
        Label("IA no seu iPhone", systemImage: "sparkles")
            .labelStyle(SeloLabel())
            .font(.caption.weight(.semibold))
            .foregroundStyle(.iaTextoPequeno)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color.hope.opacity(0.18), in: .capsule)
    }

    private struct SeloLabel: LabelStyle {
        func makeBody(configuration: Configuration) -> some View {
            HStack(spacing: 4) { configuration.icon; configuration.title }
        }
    }
}

#Preview {
    TelaPombos()
}
