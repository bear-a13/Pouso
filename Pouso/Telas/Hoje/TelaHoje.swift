import FamilyControls
import SwiftData
import SwiftUI

// Tela 2 · Hoje, com os 4 estados: normal (2), leitura feita (2b), um tempo (2c) e recomeço (E1).
struct TelaHoje: View {
    /// Pill de sequência → Diário.
    var aoVerDiario: () -> Void = {}

    @Query(sort: \RegistroDoDia.data) private var registros: [RegistroDoDia]
    @Environment(\.scenePhase) private var fase
    @State private var ajustes = Ajustes.shared
    @State private var navegacao = Navegacao.shared
    @State private var atualizacao = 0
    /// Quando tocou "Voltar" na escolha do próximo plano: só volta a abrir no outro dia (ou reabrindo o app).
    @State private var escolhaAdiadaEm: Date?
    /// A Hoje é a aba da frente (de outra aba, a escolha do plano não conseguiria abrir).
    @State private var naTela = false
    @State private var mostrarProximoPlano = false
    /// O Tempo de Uso continua autorizado? (as notificações, `semNotificacao`)
    @State private var tempoDeUsoOK = AuthorizationCenter.shared.authorizationStatus == .approved
    @State private var semNotificacao = Pausa.semNotificacao
    @State private var mostrarTeste = false
    @State private var abrirAjustes = false
    @State private var conversarComTeo = false
    @Environment(\.dynamicTypeSize) private var tamanhoDoTexto

    private enum Estado {
        case normal, feita, umTempo(fim: Date), recomeco
    }

    var body: some View {
        // Revê o estado a cada 30 s (fim do "um tempo", horário da pausa, virada do dia).
        TimelineView(.periodic(from: .now, by: 30)) { contexto in
            let _ = atualizacao
            conteudo(agora: contexto.date)
        }
        .background(.fundo)
        .fullScreenCover(isPresented: abrir("tempo"), onDismiss: atualizar) { TelaUmTempo() }
        .fullScreenCover(isPresented: abrir("leitura"), onDismiss: atualizar) { TelaLeitura() }
        .fullScreenCover(isPresented: abrir("bibliaFisica"), onDismiss: atualizar) { TelaBibliaFisica() }
        // Plano terminado e nenhum seguinte escolhido: dia seguinte abre a E6.
        .fullScreenCover(isPresented: $mostrarProximoPlano, onDismiss: fecharEscolhaDoPlano) {
            NavigationStack { TelaProximoPlano { mostrarProximoPlano = false } }
        }
        .onAppear {
            naTela = true
            escolherPlanoSePreciso()
        }
        .onDisappear { naTela = false }
        // Ferramentas de teste do bloqueio: toque longo no avatar, só em build de desenvolvimento.
        .sheet(isPresented: $mostrarTeste, onDismiss: atualizar) { ContentView() }
        .navigationDestination(isPresented: $abrirAjustes) { TelaAjustes() }
        .onChange(of: fase) { if fase == .active { atualizar() } }
        // A permissão chega depois que o app abre: ler uma vez só podia dar "não autorizado" e mostrar o aviso à toa.
        .onReceive(AuthorizationCenter.shared.$authorizationStatus) { tempoDeUsoOK = $0 == .approved }
        // Confere ao abrir e ao voltar dos Ajustes do iPhone.
        .task(id: fase) { if fase == .active { semNotificacao = await Notificacoes.conferirPermissao() } }
        // O widget (E7) acompanha a Hoje.
        .onChange(of: atualizacao, initial: true) { ResumoWidget.atualizar(registros: registros) }
        .onChange(of: registros.map(\.status)) { ResumoWidget.atualizar(registros: registros) }
        .navigationDestination(isPresented: $conversarComTeo) { TelaConversa() }
    }

    private func conteudo(agora: Date) -> some View {
        let dia = Dia(agora: agora, registros: registros, ajustes: ajustes)
        let estado = estado(dia)

        return ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                cabecalho(dia, estado: estado)

                switch estado {
                case .umTempo:
                    TeoFala(texto: "Tudo bem tirar um tempo. Daqui a \(duracaoDoTempo) eu te chamo, \(dia.leitura) continua aqui.",
                            pose: .tranquilo)
                    card(dia, estado: estado)
                    semana(dia, estado: estado)
                    metricas(dia, estado: estado)
                case .recomeco:
                    TeoFala(texto: "Faltou ontem? Relaxa, hoje é um recomeço.", pose: .tranquilo)
                    card(dia, estado: estado)
                    semana(dia, estado: estado)
                    metricas(dia, estado: estado)
                case .feita:
                    card(dia, estado: estado)
                    semana(dia, estado: estado)
                    TeoFala(texto: dia.proximoGuia?.teoAmanha ?? "Mandou bem!", pose: .celebrando) { conversarComTeo = true }
                    metricas(dia, estado: estado)
                case .normal:
                    card(dia, estado: estado)
                    semana(dia, estado: estado)
                    if let teo = dia.guia?.teo {
                        TeoFala(texto: teo) { conversarComTeo = true }
                    }
                    metricas(dia, estado: estado)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
    }

    // MARK: - Estado

    private func estado(_ dia: Dia) -> Estado {
        if Pausa.leituraFeitaHoje { return .feita }
        if let fim = Pausa.umTempoAte { return .umTempo(fim: fim) }
        if dia.faltouOntem { return .recomeco }
        return .normal
    }

    private var duracaoDoTempo: String {
        let minutos = Pausa.umTempoMinutos
        return minutos == 60 ? "1 hora" : "\(minutos) minutos"
    }

    // MARK: - Partes

    /// No texto grande de acessibilidade, a saudação desce pra baixo do avatar e da sequência e não corta.
    @ViewBuilder
    private func cabecalho(_ dia: Dia, estado: Estado) -> some View {
        if tamanhoDoTexto.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    avatar
                    Spacer(minLength: 0)
                    sequencia(dia, estado: estado)
                }
                saudacao(dia, quebra: true)
            }
        } else {
            HStack(spacing: 12) {
                avatar
                saudacao(dia, quebra: false)
                Spacer(minLength: 0)
                sequencia(dia, estado: estado)
            }
        }
    }

    private var avatar: some View {
        Button {
            // Soltar depois do toque longo também dispara o toque: aí só a tela de teste abre.
            if !mostrarTeste { abrirAjustes = true }
        } label: {
            Text(ajustes.nome.prefix(1).uppercased())
                .font(.botaoBricolage)
                .foregroundStyle(.base)
                .frame(width: 44, height: 44)
                .background(.avatar, in: .circle)
        }
        .accessibilityLabel("Ajustes")
        #if DEBUG
        .simultaneousGesture(LongPressGesture().onEnded { _ in mostrarTeste = true })
        #endif
    }

    private func saudacao(_ dia: Dia, quebra: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(dia.dataTexto)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.texto2)
            Text("Oi, \(ajustes.nome)")
                .font(.saudacao)
                .foregroundStyle(.texto)
                .lineLimit(quebra ? nil : 1)
                .minimumScaleFactor(quebra ? 1 : 0.8)
        }
    }

    private func sequencia(_ dia: Dia, estado: Estado) -> some View {
        Button(action: aoVerDiario) {
            HStack(spacing: 6) {
                if case .recomeco = estado {
                    Text("recomeço")
                } else {
                    Image(systemName: "bolt.fill").foregroundStyle(.hojeTraco)
                    Text(dia.sequencia == 1 ? "1 dia" : "\(dia.sequencia) dias")
                }
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.texto)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(.card, in: .capsule)
        }
        .accessibilityLabel(sequenciaFalada(dia, estado: estado))
        .accessibilityHint("Abre o diário")
    }

    private func sequenciaFalada(_ dia: Dia, estado: Estado) -> String {
        if case .recomeco = estado { return "Recomeço" }
        return dia.sequencia == 1 ? "Sequência de 1 dia" : "Sequência de \(dia.sequencia) dias"
    }

    private func card(_ dia: Dia, estado: Estado) -> some View {
        let cardEstado: CardLeitura.Estado = switch estado {
        case .feita:
            .feita(frase: dia.registroDeHoje?.oQueFicou, amanha: dia.amanha)
        case .umTempo:
            .umTempo(selo: Pausa.umTempoMinutos == 60 ? "Livre por 1 hora" : "Livre por \(Pausa.umTempoMinutos) min")
        case .normal, .recomeco:
            .hoje
        }
        return CardLeitura(estado: cardEstado,
                           livro: dia.nomeLivro,
                           capitulo: dia.capitulo,
                           ate: dia.capitulos.count > 1 ? dia.capitulos.last : nil,
                           titulo: dia.guia?.tituloCurto ?? "",
                           versiculo: dia.guia.map { "“\($0.destaque.texto(Biblia.versaoAtual))”" } ?? "",
                           minutos: dia.minutosDeLeitura,
                           aoLer: { navegacao.destino = "leitura" },
                           aoLerNaBiblia: { navegacao.destino = "bibliaFisica" })
    }

    /// A semana e, pra quem tem apps em pausa e está sem notificações, o aviso.
    @ViewBuilder
    private func semana(_ dia: Dia, estado: Estado) -> some View {
        linhaDaSemana(dia, estado: estado)
        if semNotificacao, appsEscolhidos > 0 {
            AvisoNotificacoes {
                Task {
                    await Notificacoes.abrirAjustes()
                    semNotificacao = Pausa.semNotificacao
                }
            }
        }
        if !tempoDeUsoOK, appsEscolhidos > 0 {
            AvisoTempoDeUso { Task { await TempoDeUso.pedir() } }
        }
    }

    private var appsEscolhidos: Int { Pausa.selecao.applicationTokens.count + Pausa.selecao.categoryTokens.count }

    private func linhaDaSemana(_ dia: Dia, estado: Estado) -> some View {
        HStack(spacing: 8) {
            ForEach(dia.semana, id: \.data) { item in
                let estadoDoDia: DiaDaSemana.Estado = if item.data == dia.hoje {
                    switch estado {
                    case .feita: .feito
                    case .umTempo: .hojeLivre
                    default: .hoje
                    }
                } else {
                    item.estado
                }
                DiaDaSemana(letra: item.letra, numero: item.numero, estado: estadoDoDia)
            }
        }
    }

    private func metricas(_ dia: Dia, estado: Estado) -> some View {
        LinhaAdaptavel(espaco: 12) {
            apps(dia, estado: estado)
            CardMetrica(icone: "book.fill", rotulo: "Plano · \(dia.nomeLivro)",
                        valor: "\(dia.lidos) de \(Plano.totalCapitulos)",
                        progresso: Double(dia.lidos) / Double(Plano.totalCapitulos))
        }
    }

    @ViewBuilder
    private func apps(_ dia: Dia, estado: Estado) -> some View {
        let total = appsEscolhidos
        let quantos = total == 1 ? "1 app" : "\(total) apps"
        switch estado {
        case .feita:
            CardMetrica(icone: "checkmark.circle.fill", corIcone: .iconeLima, rotulo: "Apps",
                        valor: total == 1 ? "Liberado" : "Liberados",
                        legenda: "até \(dia.proximoDiaAtivo.lowercased()), \(ajustes.horarioTexto)")
        case .umTempo(let fim):
            CardMetrica(icone: "lock.open.fill", corIcone: .iconeLima, rotulo: "Apps",
                        valor: total == 1 ? "Liberado" : "Liberados",
                        legenda: "\(total == 1 ? "pausa" : "pausam") de novo às \(fim.formatted(date: .omitted, time: .shortened))")
        case .normal, .recomeco:
            if !dia.ativoHoje {
                CardMetrica(icone: "checkmark.circle.fill", corIcone: .iconeLima, rotulo: "Apps",
                            valor: total == 1 ? "Liberado" : "Liberados",
                            legenda: "hoje é dia livre")
            } else if dia.antesDaPausa {
                CardMetrica(icone: "lock.open.fill", corIcone: .acaoTexto, rotulo: "Apps", valor: quantos,
                            legenda: "\(total == 1 ? "pausa" : "pausam") às \(ajustes.horarioTexto)")
            } else {
                CardMetrica(icone: "lock.fill", corIcone: .acaoTexto, rotulo: "Em pausa", valor: quantos,
                            legenda: "\(total == 1 ? "volta" : "voltam") depois da leitura")
            }
        }
    }

    // MARK: - Navegação

    private func atualizar() {
        Plano.avancarSeVirouODia()
        atualizacao += 1
        escolherPlanoSePreciso()
    }

    /// Ao abrir o app, ao voltar pra ele e ao voltar pra Hoje.
    private func escolherPlanoSePreciso() {
        let adiada = escolhaAdiadaEm.map { Calendar.current.isDateInToday($0) } ?? false
        if naTela, !adiada, navegacao.destino == nil, planoTerminadoSemSeguinte { mostrarProximoPlano = true }
    }

    /// O plano já terminou (não foi hoje) e nenhum seguinte foi escolhido.
    private var planoTerminadoSemSeguinte: Bool {
        !Pausa.leituraFeitaHoje && Plano.concluido && Plano.seguinte == nil
    }

    /// Fechou a E6 sem escolher ("Voltar"): não reabre hoje.
    /// Escolher um plano troca o livro na hora, então a condição some sozinha.
    private func fecharEscolhaDoPlano() {
        if planoTerminadoSemSeguinte { escolhaAdiadaEm = .now }
        atualizar()
    }

    /// Abre a tela certa quando uma notificação do Pouso é tocada (ou "Ler agora").
    private func abrir(_ destino: String) -> Binding<Bool> {
        Binding(
            get: { navegacao.destino == destino },
            set: { if !$0 { navegacao.destino = nil } }
        )
    }
}

/// Tudo que a Hoje precisa saber sobre o dia, calculado uma vez por atualização.
private struct Dia {
    struct ItemSemana {
        let data: Date
        let letra: String
        let numero: Int
        let estado: DiaDaSemana.Estado
    }

    let hoje: Date
    let ativoHoje: Bool
    let antesDaPausa: Bool
    let faltouOntem: Bool
    let sequencia: Int
    let capitulo: Int
    /// Os capítulos de hoje (mais de um com "Capítulos por dia" acima de 1).
    let capitulos: [Int]
    /// "João 4" ou "João 4–5".
    let leitura: String
    let lidos: Int
    let nomeLivro: String
    let guia: Guia?
    let proximoGuia: Guia?
    let amanha: CardLeitura.Amanha?
    let proximoDiaAtivo: String
    let registroDeHoje: RegistroDoDia?
    let semana: [ItemSemana]
    let dataTexto: String
    let minutosDeLeitura: Int

    private static let diasDaSemana = ["Domingo", "Segunda", "Terça", "Quarta", "Quinta", "Sexta", "Sábado"]

    init(agora: Date, registros: [RegistroDoDia], ajustes: Ajustes) {
        let calendario = Calendar.current
        let hoje = calendario.startOfDay(for: agora)
        let ativos = ajustes.dias
        func ativo(_ data: Date) -> Bool { ativos.contains(calendario.component(.weekday, from: data)) }
        func somar(_ dias: Int, _ data: Date) -> Date { calendario.date(byAdding: .day, value: dias, to: data) ?? data }

        let feitos = Set(registros.filter { $0.status == .feito }.map(\.data))
        let primeiro = registros.first?.data
        let ontem = somar(-1, hoje)

        self.hoje = hoje
        ativoHoje = ativo(hoje)
        let horaDaPausa = calendario.date(bySettingHour: ajustes.hora, minute: ajustes.minuto, second: 0, of: agora) ?? agora
        antesDaPausa = agora < horaDaPausa
        // Ontem era dia ativo, ficou sem leitura, e a pessoa já tinha começado antes disso.
        faltouOntem = ativo(ontem) && !feitos.contains(ontem) && (primeiro.map { $0 < ontem } ?? false)
        registroDeHoje = registros.first { $0.data == hoje }

        sequencia = Registros.sequencia(de: registros, ate: agora)

        let plano = Plano.livro
        capitulos = Plano.capitulosDeHoje
        capitulo = capitulos[0]
        leitura = Plano.leitura(capitulos)
        let lidos = Plano.lidos
        self.lidos = lidos.count
        nomeLivro = Biblia.livro(plano)?.nome ?? ""
        guia = Biblia.guia(plano, capitulo)

        // Próximo capítulo do plano e o próximo dia ativo depois de hoje.
        let proximos = Plano.depois(de: capitulos)
        let proximo = proximos.first
        proximoGuia = proximo.flatMap { Biblia.guia(plano, $0) }
        let diaSeguinte = (1...7).map { somar($0, hoje) }.first(where: ativo) ?? somar(1, hoje)
        let quando = diaSeguinte == somar(1, hoje)
            ? "Amanhã"
            : Self.diasDaSemana[calendario.component(.weekday, from: diaSeguinte) - 1]
        proximoDiaAtivo = quando
        let nomeLivro = nomeLivro
        amanha = proximo.map {
            CardLeitura.Amanha(quando: quando,
                               leitura: proximos.count > 1
                                   ? Plano.leitura(proximos)
                                   : "\(nomeLivro) \($0) · \(Biblia.guia(plano, $0)?.tituloCurto ?? "")",
                               hora: ajustes.horarioTexto)
        }

        // Semana atual, de domingo a sábado.
        let inicioDaSemana = somar(-(calendario.component(.weekday, from: hoje) - 1), hoje)
        let letras = ["D", "S", "T", "Q", "Q", "S", "S"]
        semana = (0..<7).map { i in
            let data = somar(i, inicioDaSemana)
            let estado: DiaDaSemana.Estado =
                if data > hoje { .futuro }
                else if feitos.contains(data) { .feito }
                else if ativo(data), data != hoje, let primeiro, data > primeiro { .semLeitura }
                else if data == hoje { .hoje }
                else { .futuro }
            return ItemSemana(data: data, letra: letras[i], numero: calendario.component(.day, from: data), estado: estado)
        }

        let mes = agora.formatted(.dateTime.month(.wide).locale(Locale(identifier: "pt_BR")))
        dataTexto = "\(Self.diasDaSemana[calendario.component(.weekday, from: hoje) - 1]), \(calendario.component(.day, from: hoje)) de \(mes)"

        minutosDeLeitura = Plano.minutos(capitulos)
    }
}

#Preview {
    TelaHoje()
        .modelContainer(for: RegistroDoDia.self, inMemory: true)
}
