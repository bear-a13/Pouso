import SwiftUI

// Tela 6: conversa com o Teo sobre o capítulo. Sem Apple Intelligence, mostra a E4.
// A conversa começa sempre vazia e não fica guardada.
struct TelaConversa: View {
    let livro: String
    let capitulo: Int
    /// Pergunta já enviada ao abrir (sugestões da aba Pombos).
    var perguntaInicial: String?
    /// Aberta de dentro da leitura: "Voltar pra leitura" só volta.
    var dentroDaLeitura = false

    @Environment(\.dismiss) private var dismiss
    @State private var teo: TeoIA
    @State private var pergunta = ""
    @State private var usadas: Set<String> = []
    @State private var posicao = ScrollPosition(edge: .bottom)
    @FocusState private var campoFocado: Bool
    private let disponivel = TeoIA.disponivel

    init(livro: String = Plano.livro, capitulo: Int = Plano.capituloDeHoje,
         perguntaInicial: String? = nil, dentroDaLeitura: Bool = false) {
        self.livro = livro
        self.capitulo = capitulo
        self.perguntaInicial = perguntaInicial
        self.dentroDaLeitura = dentroDaLeitura
        _teo = State(initialValue: TeoIA(livro: livro, capitulo: capitulo))
    }

    private var leitura: String { "\(Biblia.livro(livro)?.nome ?? "") \(capitulo)" }
    private var sugestoes: [String] {
        (Biblia.guia(livro, capitulo)?.perguntas ?? []).filter { !usadas.contains($0) }
    }

    var body: some View {
        Group {
            if disponivel {
                conversa
            } else {
                TeoIndisponivel(livro: livro, capitulo: capitulo) { voltarPraLeitura() }
            }
        }
        .background(.fundo)
        .navigationTitle("Teo")
        .navigationSubtitle("IA no seu iPhone")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .tabBar)
    }

    // MARK: - Conversa

    private var conversa: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("Sobre \(leitura)", systemImage: "book.fill")
                    .labelStyle(EtiquetaLivro())
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.texto)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(.card, in: .capsule)

                ForEach(teo.mensagens) { mensagem in
                    switch mensagem.autor {
                    case .voce: BalaoVoce(texto: mensagem.texto)
                    case .teo: BalaoTeo(mensagem: mensagem, leitura: leitura)
                    }
                }

                if !sugestoes.isEmpty {
                    Text("Perguntas sugeridas")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.texto2)
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(sugestoes, id: \.self) { sugestao in
                            Button(sugestao) { enviar(sugestao) }
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.texto)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(.card, in: .capsule)
                                .disabled(teo.respondendo)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollPosition($posicao)
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: teo.mensagens.last?.texto) { posicao.scrollTo(edge: .bottom) }
        .onChange(of: teo.mensagens.count) { posicao.scrollTo(edge: .bottom) }
        .safeAreaInset(edge: .bottom) { rodape }
        .task {
            teo.preparar()
            if let perguntaInicial, teo.mensagens.isEmpty { enviar(perguntaInicial) }
        }
    }

    private var rodape: some View {
        VStack(spacing: 8) {
            Text("O Teo é uma IA e pode errar. Dúvida maior? Fala com a sua liderança.")
                .font(.caption)
                .foregroundStyle(.texto2)
                .multilineTextAlignment(.center)
            HStack(alignment: .bottom, spacing: 10) {
                TextField("Pergunte sobre o texto…", text: $pergunta, axis: .vertical)
                    .lineLimit(1...4)
                    .font(.body)
                    .foregroundStyle(.texto)
                    .focused($campoFocado)
                    .submitLabel(.send)
                    .onSubmit { enviar(pergunta) }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                    .frame(minHeight: 50)
                    .background(.card, in: .rect(cornerRadius: 25))
                Button("Enviar", systemImage: "arrow.up") { enviar(pergunta) }
                    .labelStyle(.iconOnly)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.base)
                    .frame(width: 50, height: 50)
                    .background(.freaks, in: .circle)
                    .disabled(pergunta.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || teo.respondendo)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(.fundo)
    }

    private func enviar(_ texto: String) {
        guard !teo.respondendo, !texto.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        usadas.insert(texto)
        pergunta = ""
        Task { await teo.perguntar(texto) }
    }

    /// Dentro da leitura só volta. Fora dela, abre a leitura (as Abas vão pro Hoje).
    private func voltarPraLeitura() {
        dismiss()
        if !dentroDaLeitura { Navegacao.shared.destino = "leitura" }
    }
}

/// Ícone do livro em verde (acao-texto) e texto na cor normal.
private struct EtiquetaLivro: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            configuration.icon.foregroundStyle(.acaoTexto)
            configuration.title
        }
    }
}

/// Sua pergunta: balão lima à direita.
private struct BalaoVoce: View {
    let texto: String

    var body: some View {
        Text(texto)
            .font(.body)
            .lineSpacing(3)
            .foregroundStyle(.base)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(.freaks, in: UnevenRoundedRectangle(topLeadingRadius: 22, bottomLeadingRadius: 22,
                                                             bottomTrailingRadius: 6, topTrailingRadius: 22))
            .frame(maxWidth: 260, alignment: .trailing)
            .frame(maxWidth: .infinity, alignment: .trailing)
    }
}

/// A resposta do Teo: avatar + balão lilás com "IA · João 4.6" em cima.
private struct BalaoTeo: View {
    let mensagem: TeoIA.Mensagem
    let leitura: String

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            Teo(pose: .rostoCurioso, tamanho: 34)
                .frame(width: 36, height: 36)
                .background(.card, in: .circle)

            VStack(alignment: .leading, spacing: 6) {
                Text(mensagem.geral ? "IA" : "IA · \(mensagem.referencia ?? leitura)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.iaTexto)
                if mensagem.texto.isEmpty {
                    ProgressView()
                        .tint(.iaTexto)
                        .accessibilityLabel("Teo está pensando")
                } else {
                    Text(mensagem.texto)
                        .font(.body)
                        .lineSpacing(3)
                        .foregroundStyle(.texto)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: 310, alignment: .leading)
            .background(.iaSuperficie, in: UnevenRoundedRectangle(topLeadingRadius: 22, bottomLeadingRadius: 6,
                                                                  bottomTrailingRadius: 22, topTrailingRadius: 22))
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack { TelaConversa(livro: "JHN", capitulo: 4) }
}
