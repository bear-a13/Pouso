import SwiftData
import SwiftUI

// Tela 5: a leitura do capítulo. "Aa" abre a aparência (5b), o título abre a versão (5c).
// Depois que a leitura do dia foi feita, o botão "Terminei a leitura" some e a leitura fica livre:
// cada capítulo é uma página. Puxando além do fim (ou do topo) e soltando, passa pro próximo
// (ou volta pro anterior), como no TikTok. Não mexe no plano.
// Com mais de um capítulo por dia, o mesmo puxão passa pro próximo capítulo do dia,
// e o "Terminei a leitura" só aparece no último.
struct TelaLeitura: View {
    var livro = Plano.livro
    /// Os capítulos de hoje. O primeiro abre a tela.
    var capitulosDoDia = Plano.capitulosDeHoje
    private var capitulo: Int { capitulosDoDia[0] }
    /// Aberta pela aba Bíblia fora do plano do dia: lê qualquer capítulo, sem "Terminei a leitura".
    var livre = false
    /// Chamado no fim do fluxo (provisório: depois da tela 7 volta pro Hoje até a tela 8 chegar).
    var aoTerminar: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var contexto
    /// Quando a tela abriu: o tempo de leitura vai daqui até o "Terminei a leitura".
    @State private var abertaEm = Date.now
    /// O registro de hoje, criado no "Terminei a leitura". Abre a tela 7.
    @State private var registroFeito: RegistroDoDia?
    @State private var mostrarRecompensa = false
    @State private var ajustes = Ajustes.shared
    @State private var mostrarAparencia = false
    @State private var mostrarVersao = false
    /// Lido na abertura da tela: se já leu hoje, a leitura fica livre.
    @State private var leituraFeita = Pausa.leituraFeitaHoje
    @State private var lidos = Plano.lidos
    /// O capítulo na tela. Começa no capítulo de hoje.
    @State private var exibido: Int?
    @State private var rolagem = Rolagem()
    @State private var indoPraFrente = true
    /// Se o dedo está na tela (só troca sozinho enquanto a pessoa puxa, não num deslize rápido).
    @State private var arrastando = false
    /// Versículos tocados (sublinhados), à espera de cor ou compartilhar na folha.
    @State private var selecionados: Set<Int> = []
    /// A 9c com os versículos escolhidos. A folha desce enquanto ela está aberta e volta depois.
    @State private var compartilhando = false
    /// Cores dos versículos marcados do capítulo na tela.
    @State private var marcas: [Int: VersiculoMarcado.Cor] = [:]
    @State private var conversarComTeo = false

    /// A partir daqui o iPhone começa a vibrar (forte, várias vezes seguidas enquanto puxa).
    private let inicioDaVibracao: CGFloat = 5
    /// A partir daqui aparece o aviso "Puxe pra ir pro João 3".
    private let inicioDoAviso: CGFloat = 10
    /// A partir daqui, soltar troca de capítulo ("Solte pra ir pro João 3").
    private let limiar: CGFloat = 60
    /// Puxando até aqui, troca sozinho, sem precisar soltar.
    private let trocaAutomatica: CGFloat = 150

    private var atual: Int { exibido ?? capitulo }
    private var nomeLivro: String { Biblia.livro(livro)?.nome ?? "" }
    private var totalCapitulos: Int { Biblia.livro(livro)?.capitulos.count ?? capitulo }
    /// Pra onde o puxão leva: qualquer capítulo depois da leitura feita; antes, só os capítulos do dia.
    private var proximo: Int? {
        if leituraFeita || livre { return atual < totalCapitulos ? atual + 1 : nil }
        return capitulosDoDia.first { $0 > atual }
    }
    private var anterior: Int? {
        if leituraFeita || livre { return atual > 1 ? atual - 1 : nil }
        return capitulosDoDia.last { $0 < atual }
    }
    private var temProximo: Bool { proximo != nil }
    private var temAnterior: Bool { anterior != nil }
    /// O "Terminei a leitura" fica no último capítulo do dia.
    private var noUltimoDoDia: Bool { atual == capitulosDoDia.last }
    /// Quanto puxou além do fim ou do topo (só onde tem capítulo pra ir).
    private var puxao: CGFloat {
        max(temProximo ? rolagem.baixo : 0, temAnterior ? rolagem.cima : 0)
    }

    /// Muda a cada 2 pontos de puxão a partir do 5: cada mudança é uma vibração.
    private var degrau: Int {
        puxao >= inicioDaVibracao ? Int(puxao / 2) : 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("\(nomeLivro) \(atual)")
                        .font(.tituloCapitulo)
                        .frame(maxWidth: .infinity)
                    if let titulo = Biblia.guia(livro, atual)?.titulo {
                        Text(titulo).font(.subtituloCapitulo)
                    }
                    TextoDoCapitulo(versiculos: Biblia.capitulo(livro, atual), marcas: marcas,
                                    selecionados: selecionados) { numero in
                        if selecionados.contains(numero) { selecionados.remove(numero) }
                        else { selecionados.insert(numero) }
                    }
                    // "Marcar como lido" só vale pro livro do plano.
                    if leituraFeita, livro == Plano.livro {
                        marcarLido(atual)
                            .padding(.top, 8)
                    }
                }
                .foregroundStyle(.texto)
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 40)
                // Os avisos ficam colados no topo e no fim do texto: aparecem quando a pessoa puxa além.
                .overlay(alignment: .top) {
                    if temAnterior {
                        AvisoDePuxar(texto: rolagem.cima >= limiar ? "Solte pra voltar pro \(nomeLivro) \(anterior ?? 0)" : "Puxe pra voltar pro \(nomeLivro) \(anterior ?? 0)",
                                     seta: "arrow.down", visivel: rolagem.cima >= inicioDoAviso)
                            .offset(y: -36)
                    }
                }
                .overlay(alignment: .bottom) {
                    if temProximo {
                        AvisoDePuxar(texto: rolagem.baixo >= limiar ? "Solte pra ir pro \(nomeLivro) \(proximo ?? 0)" : "Puxe pra ir pro \(nomeLivro) \(proximo ?? 0)",
                                     seta: "arrow.up", visivel: rolagem.baixo >= inicioDoAviso)
                            .offset(y: 20)
                    }
                }
            }
            .id(atual)
            .transition(.push(from: indoPraFrente ? .bottom : .top))
            .onScrollGeometryChange(for: Rolagem.self) { Rolagem($0) } action: { _, nova in
                rolagem = nova
                guard arrastando else { return }
                if let proximo, nova.baixo >= trocaAutomatica { trocar(para: proximo) }
                else if let anterior, nova.cima >= trocaAutomatica { trocar(para: anterior) }
            }
            // Vibra forte a cada 2 pontos de puxão; a partir do 60 (pode soltar), no máximo.
            .sensoryFeedback(trigger: degrau) { antes, agora in
                guard agora > antes else { return nil }
                return puxao >= limiar
                    ? .impact(weight: .heavy, intensity: 1)
                    : .impact(flexibility: .rigid, intensity: 0.85)
            }
            .onScrollPhaseChange { antes, agora in
                arrastando = agora == .interacting
                // Soltou o dedo: se puxou o bastante, troca de capítulo.
                guard antes == .interacting else { return }
                if let proximo, rolagem.baixo >= limiar { trocar(para: proximo) }
                else if let anterior, rolagem.cima >= limiar { trocar(para: anterior) }
            }
            .overlay(alignment: .bottom) { degrade }
            .safeAreaInset(edge: .top, spacing: 0) { BarraDeLeitura(progresso: rolagem.progresso) }
            .safeAreaInset(edge: .bottom) { rodape }
            .background(fundo)
            .toolbar { barra }
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $mostrarAparencia) { AparenciaLeitura() }
            .sheet(isPresented: $mostrarVersao) { VersaoBiblia() }
            .sheet(isPresented: folhaAberta) {
                FolhaVersiculos(livro: livro, capitulo: atual, selecionados: selecionados,
                                marcadas: Set(selecionados.compactMap { marcas[$0] == nil ? nil : $0 })) { cor in
                    Registros.marcar(selecionados, cor: cor, livro: livro, capitulo: atual, em: contexto)
                    carregarMarcas()
                    selecionados = []
                } aoCompartilhar: {
                    compartilhando = true
                } aoFechar: {
                    selecionados = []
                }
            }
            .sheet(isPresented: $compartilhando) {
                TelaCompartilhar(conteudo: .versiculos(livro: livro, capitulo: atual, numeros: selecionados))
            }
            .onAppear(perform: carregarMarcas)
            .onChange(of: atual) {
                selecionados = []
                carregarMarcas()
            }
            .navigationDestination(isPresented: $conversarComTeo) {
                TelaConversa(livro: livro, capitulo: atual, dentroDaLeitura: true)
            }
            .navigationDestination(item: $registroFeito) { registro in
                TelaOQueFicou(registro: registro) { mostrarRecompensa = true }
                    .navigationDestination(isPresented: $mostrarRecompensa) {
                        TelaRecompensa(registro: registro) {
                            aoTerminar()
                            dismiss()
                        } aoVerDiario: {
                            aoTerminar()
                            // Trocar o destino fecha a leitura; as Abas vão pro Diário.
                            Navegacao.shared.destino = "diario"
                        }
                    }
            }
        }
        .preferredColorScheme(esquema)
    }

    /// Uma sheet por vez: com a leitura tocável atrás da folha, o iOS fecha sozinho
    /// o que abrir por cima dela. Descer pra compartilhar não desfaz a escolha.
    private var folhaAberta: Binding<Bool> {
        Binding(get: { !selecionados.isEmpty && !compartilhando },
                set: { if !$0, !compartilhando { selecionados = [] } })
    }

    private func carregarMarcas() {
        marcas = Dictionary(Registros.marcados(livro, atual, em: contexto).map { ($0.versiculo, $0.cor) },
                            uniquingKeysWith: { a, _ in a })
    }

    private func trocar(para numero: Int) {
        arrastando = false
        indoPraFrente = numero > atual
        rolagem = Rolagem()
        withAnimation(.snappy(duration: 0.22)) { exibido = numero }
    }

    @ToolbarContentBuilder
    private var barra: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button("Voltar", systemImage: "chevron.left") { dismiss() }
        }
        ToolbarItem(placement: .principal) {
            Button { mostrarVersao = true } label: {
                Text("\(nomeLivro) \(atual) · \(Biblia.versao)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.texto)
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button { mostrarAparencia = true } label: {
                Image(systemName: "textformat.alt")
            }
            .accessibilityLabel("Aparência")
        }
    }

    /// No fim de cada capítulo da leitura contínua: "Marcar João 2 como lido" → "✓ João 2 lido".
    @ViewBuilder
    private func marcarLido(_ numero: Int) -> some View {
        if lidos.contains(numero) {
            Button("✓ \(nomeLivro) \(numero) lido") {}
                .buttonStyle(.secundario)
                .allowsHitTesting(false)
        } else {
            Button("Marcar \(nomeLivro) \(numero) como lido") {
                Plano.marcarLido(numero)
                lidos = Plano.lidos
            }
            .buttonStyle(.secundario)
        }
    }

    private var rodape: some View {
        VStack(spacing: 18) {
            if ajustes.teoNaLeitura {
                Button { conversarComTeo = true } label: { PerguntaProTeo() }
                    .buttonStyle(.plain)
            }
            if !leituraFeita, !livre, noUltimoDoDia {
                Button {
                    Plano.concluirHoje()
                    registroFeito = Registros.concluirLeitura(
                        livro: livro, capitulos: capitulosDoDia,
                        duracao: Date.now.timeIntervalSince(abertaEm), em: contexto)
                } label: {
                    Text("Terminei a leitura")
                }
                .buttonStyle(.principal)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .background(fundo)
    }

    /// Degradê pro fundo no fim da área visível.
    private var degrade: some View {
        LinearGradient(colors: [fundo.opacity(0), fundo], startPoint: .top, endPoint: .bottom)
            .frame(height: 60)
            .allowsHitTesting(false)
    }

    // MARK: Fundo (5b)

    private var fundo: Color {
        switch ajustes.fundoLeitura {
        case .sistema: .fundo
        case .escuro: Color(red: 0x1F / 255, green: 0x1B / 255, blue: 0x2E / 255)
        case .sepia: Color(red: 0xFF / 255, green: 0xF4 / 255, blue: 0xC7 / 255)
        case .claro: Color(red: 0xFB / 255, green: 0xFB / 255, blue: 0xFB / 255)
        }
    }

    /// Escuro força o modo escuro; sépia e claro, o claro. Assim as cores do tema acompanham.
    private var esquema: ColorScheme? {
        switch ajustes.fundoLeitura {
        case .sistema: nil
        case .escuro: .dark
        case .sepia, .claro: .light
        }
    }
}

/// Onde a rolagem está: progresso do capítulo (0…1) e quanto a pessoa puxou além do fim/topo.
private struct Rolagem: Equatable {
    var progresso: CGFloat = 0
    var baixo: CGFloat = 0
    var cima: CGFloat = 0

    init() {}

    init(_ geo: ScrollGeometry) {
        let topo = -geo.contentInsets.top
        // containerSize já vem sem as margens (barra de cima e rodapé), então o fim é só isso:
        let fim = max(geo.contentSize.height - geo.containerSize.height - geo.contentInsets.top, topo)
        let y = geo.contentOffset.y
        progresso = fim > topo ? min(max((y - topo) / (fim - topo), 0), 1) : 1
        baixo = max(y - fim, 0)
        cima = max(topo - y, 0)
    }
}

/// "Puxe pra ir pro João 3" / "Solte pra ir pro João 3", com seta. Aparece conforme a pessoa puxa.
private struct AvisoDePuxar: View {
    let texto: String
    let seta: String
    /// Aparece a partir do 10 de puxão.
    let visivel: Bool

    var body: some View {
        Label(texto, systemImage: seta)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.texto2)
            .opacity(visivel ? 1 : 0)
            .frame(maxWidth: .infinity)
            .allowsHitTesting(false)
    }
}

/// Barra fina de progresso em lima, logo abaixo da toolbar.
private struct BarraDeLeitura: View {
    let progresso: CGFloat

    var body: some View {
        GeometryReader { geo in
            Capsule()
                .fill(.freaks)
                .frame(width: max(geo.size.width * progresso, 48), height: 3)
        }
        .frame(height: 3)
        .padding(.horizontal, 24)
    }
}

/// Os versículos num texto corrido, com o número em `acaoTexto`.
/// Cada versículo é tocável: sublinha (selecionado) e pode ter fundo de cor (marcado).
private struct TextoDoCapitulo: View {
    let versiculos: [String]
    var marcas: [Int: VersiculoMarcado.Cor] = [:]
    var selecionados: Set<Int> = []
    var aoTocar: (Int) -> Void = { _ in }
    @State private var ajustes = Ajustes.shared
    /// Tamanho do Figma (20), que cresce com o Dynamic Type.
    @ScaledMetric(relativeTo: .title3) private var base: CGFloat = 20

    /// Os 5 passos do "Tamanho do texto". O do meio é o padrão.
    private static let escalas: [CGFloat] = [0.8, 0.9, 1, 1.15, 1.3]

    private var tamanho: CGFloat { base * Self.escalas[min(max(ajustes.tamanhoTexto, 0), 4)] }

    var body: some View {
        Text(texto)
            // 20/32 no Figma: entrelinha = 60% do tamanho.
            .lineSpacing(tamanho * 0.6)
            .frame(maxWidth: .infinity, alignment: .leading)
            // Os versículos são links "pouso-versiculo:N": o toque chega aqui.
            .tint(.texto)
            .environment(\.openURL, OpenURLAction { url in
                if url.scheme == "pouso-versiculo", let numero = Int(url.absoluteString.dropFirst("pouso-versiculo:".count)) {
                    aoTocar(numero)
                }
                return .handled
            })
    }

    private var texto: AttributedString {
        let fonte: Font = ajustes.serifa
            ? .custom(Fonte.sourceSerif, fixedSize: tamanho)
            : .system(size: tamanho, weight: .medium)
        var resultado = AttributedString()
        // Versículo vazio (a Bíblia Livre não tem Marcos 5.19 nem Atos 28.29 separados): fica de fora.
        for (i, versiculo) in versiculos.enumerated() where !versiculo.isEmpty && versiculo != "''" {
            if ajustes.mostrarNumeros {
                var numero = AttributedString("\(i + 1) ")
                numero.font = .system(size: tamanho * 0.75, weight: .semibold)
                numero.foregroundColor = .acaoTextoPequeno
                resultado += numero
            }
            var corpo = AttributedString(versiculo)
            corpo.font = fonte
            corpo.link = URL(string: "pouso-versiculo:\(i + 1)")
            if let cor = marcas[i + 1] { corpo.backgroundColor = cor.marca }
            if selecionados.contains(i + 1) {
                corpo.underlineStyle = Text.LineStyle(pattern: .solid, color: .texto)
            }
            resultado += corpo
            var espaco = AttributedString(" ")
            espaco.font = fonte
            resultado += espaco
        }
        return resultado
    }
}

/// Pill tracejada lilás "Ficou com dúvida? Pergunta pro Teo" → conversa (6).
private struct PerguntaProTeo: View {
    var body: some View {
        HStack(spacing: 10) {
            Teo(pose: .icone, tamanho: 30)
                .clipShape(.circle)
                .frame(width: 32, height: 32)
                .background(.card, in: .circle)
            Text("Ficou com dúvida? Pergunta pro Teo")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.iaTextoPequeno)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(.hope, style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
        }
    }
}

#Preview {
    TelaLeitura(capitulosDoDia: [4])
}
