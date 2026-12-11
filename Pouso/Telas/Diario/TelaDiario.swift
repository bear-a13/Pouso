import SwiftData
import SwiftUI

// Tela 9: Diário. Três números, as últimas 3 semanas e a lista do que ficou.
// Item → 9b. Compartilhar → 9c com a frase mais recente.
struct TelaDiario: View {
    @Query(sort: \RegistroDoDia.data) private var registros: [RegistroDoDia]
    @State private var ajustes = Ajustes.shared
    @State private var compartilhando = false
    /// Explicação da regra da sequência, uma vez só (some ao tocar "Entendi").
    @State private var mostrarExplicacao = !AppGroup.defaults.bool(forKey: "explicacaoSequenciaVista")
    @State private var caminho: [RegistroDoDia] = []
    @State private var navegacao = Navegacao.shared

    private var feitos: [RegistroDoDia] { registros.filter { $0.status == .feito } }
    /// Só os dias em que a pessoa escreveu uma frase, do mais novo pro mais antigo.
    private var frases: [RegistroDoDia] {
        feitos.filter { !($0.oQueFicou ?? "").isEmpty }.reversed()
    }

    var body: some View {
        NavigationStack(path: $caminho) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    cabecalho
                    numeros
                    if mostrarExplicacao {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Os dias livres não quebram a sequência. Se um dia de leitura passar em branco, o seguinte é um recomeço, sem culpa.")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.texto)
                                .fixedSize(horizontal: false, vertical: true)
                            Button("Entendi") {
                                mostrarExplicacao = false
                                AppGroup.defaults.set(true, forKey: "explicacaoSequenciaVista")
                            }
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.acaoTextoPequeno)
                        }
                        .cartao()
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        RotuloSecao("Últimas semanas")
                        CalendarioDiario(registros: registros)
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        RotuloSecao("O que ficou")
                        if frases.isEmpty {
                            TeoFala(texto: "Sua primeira frase vai aparecer aqui.", pose: .tranquilo)
                        } else {
                            lista
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(.fundo)
            .navigationDestination(for: RegistroDoDia.self) { TelaRegistroDoDia(registro: $0) }
            .onAppear(perform: abrirRegistroDeHoje)
            .onChange(of: navegacao.destino, abrirRegistroDeHoje)
            .sheet(isPresented: $compartilhando) {
                if let ultimo = frases.first {
                    TelaCompartilhar(conteudo: Diario.conteudoDaFrase(ultimo, registros: registros))
                }
            }
        }
    }

    /// "Ver no diário" da Recompensa: abre direto o registro de hoje (9b).
    private func abrirRegistroDeHoje() {
        guard navegacao.destino == "diario" else { return }
        navegacao.destino = nil
        if let hoje = registros.last(where: { Calendar.current.isDateInToday($0.data) }) {
            caminho = [hoje]
        }
    }

    private var cabecalho: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 0) {
                Text("Diário").font(.tituloGrande).foregroundStyle(.texto)
                if let primeiro = feitos.first?.data {
                    Text("Desde \(Diario.diaEMes(primeiro))")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.texto2)
                }
            }
            Spacer()
            Button("Compartilhar", systemImage: "square.and.arrow.up") { compartilhando = true }
                .labelStyle(.iconOnly)
                .font(.body.weight(.semibold))
                .foregroundStyle(.texto)
                .frame(width: 44, height: 44)
                .background(.card, in: .circle)
                .disabled(frases.isEmpty)
        }
    }

    private var numeros: some View {
        let sequencia = Registros.sequencia(de: registros)
        return LinhaAdaptavel(espaco: 10) {
            CardNumero(valor: "\(sequencia)", legenda: sequencia == 1 ? "dia seguido" : "dias seguidos", cor: .hojeTexto)
            CardNumero(valor: "\(Plano.totalLidos)", legenda: Plano.totalLidos == 1 ? "capítulo lido" : "capítulos lidos",
                       cor: .iaTexto)
            CardNumero(valor: pausasCumpridas, legenda: "pausas cumpridas", cor: .acaoTexto)
        }
    }

    /// Dias escolhidos com leitura ÷ dias escolhidos que já passaram, desde a primeira leitura.
    /// Hoje só entra na conta depois de lido (o dia ainda não acabou).
    private var pausasCumpridas: String {
        guard let primeiro = feitos.first?.data else { return "–" }
        let calendario = Calendar.current
        let hoje = calendario.startOfDay(for: .now)
        let lidos = Set(feitos.map(\.data))
        var dia = primeiro, ativos = 0, cumpridos = 0
        while dia <= hoje {
            if ajustes.dias.contains(calendario.component(.weekday, from: dia)) {
                let feito = lidos.contains(dia)
                if dia < hoje || feito {
                    ativos += 1
                    if feito { cumpridos += 1 }
                }
            }
            guard let proximo = calendario.date(byAdding: .day, value: 1, to: dia) else { break }
            dia = proximo
        }
        guard ativos > 0 else { return "–" }
        return "\(Int((Double(cumpridos) / Double(ativos) * 100).rounded()))%"
    }

    private var lista: some View {
        VStack(spacing: 0) {
            ForEach(Array(frases.enumerated()), id: \.element.data) { indice, registro in
                NavigationLink(value: registro) {
                    LinhaDoDiario(registro: registro)
                }
                .buttonStyle(.plain)
                .overlay(alignment: .top) {
                    if indice > 0 { Rectangle().fill(.fundo).frame(height: 1) }
                }
            }
        }
        .background(.card, in: .rect(cornerRadius: 24))
    }
}

/// "3 / dias seguidos": número de destaque do Diário.
private struct CardNumero: View {
    let valor: String
    let legenda: String
    let cor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(valor)
                .font(.numeroCard)
                .foregroundStyle(cor)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(legenda)
                .font(.footnote)
                .foregroundStyle(.texto2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 98, alignment: .topLeading)
        .background(.card, in: .rect(cornerRadius: 22))
        .accessibilityElement(children: .combine)
    }
}

/// Um item do "O que ficou": poço com o livro, capítulo, frase, data e seta.
private struct LinhaDoDiario: View {
    let registro: RegistroDoDia

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "book.fill")
                .foregroundStyle(registro.modo == .bibliaFisica ? Color.base : .iaCardTexto)
                .frame(width: 40, height: 40)
                .background(registro.modo == .bibliaFisica ? Color.hope : .iaCard, in: .rect(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 2) {
                Text(registro.leitura)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.texto)
                Text("“\(registro.oQueFicou ?? "")”")
                    .font(.footnote)
                    .foregroundStyle(.texto2)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
            Text(Diario.quando(registro.data))
                .font(.footnote.weight(.medium))
                .foregroundStyle(.texto2)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.texto2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .contentShape(.rect)
    }
}

/// As últimas 3 semanas (domingo a sábado), com a legenda.
private struct CalendarioDiario: View {
    let registros: [RegistroDoDia]
    private let letras = ["D", "S", "T", "Q", "Q", "S", "S"]

    private enum Estado { case app, fisica, hoje, futuro, vazio }

    var body: some View {
        let semanas = Self.semanas()
        let porDia = Dictionary(registros.filter { $0.status == .feito }.map { ($0.data, $0.modo) },
                                uniquingKeysWith: { a, _ in a })
        VStack(alignment: .leading, spacing: 12) {
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    ForEach(letras.indices, id: \.self) { i in
                        Text(letras[i])
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.texto2)
                            .frame(maxWidth: .infinity, minHeight: 16)
                    }
                }
                ForEach(semanas, id: \.first) { semana in
                    HStack(spacing: 8) {
                        ForEach(semana, id: \.self) { dia in
                            celula(dia, estado: estado(dia, porDia: porDia))
                        }
                    }
                }
            }
            HStack(spacing: 16) {
                legenda("No app", .freaks)
                legenda("Bíblia física", .hope)
                legenda("Hoje", .atos)
            }
        }
    }

    private func estado(_ dia: Date, porDia: [Date: RegistroDoDia.Modo]) -> Estado {
        let hoje = Calendar.current.startOfDay(for: .now)
        if let modo = porDia[dia] { return modo == .bibliaFisica ? .fisica : .app }
        if dia == hoje { return .hoje }
        return dia > hoje ? .futuro : .vazio
    }

    private func celula(_ dia: Date, estado: Estado) -> some View {
        let forma = RoundedRectangle(cornerRadius: 14)
        let cheio = estado == .app || estado == .fisica || estado == .hoje
        return Text("\(Calendar.current.component(.day, from: dia))")
            .font(.custom(Fonte.bricolageExtraBold, size: 16, relativeTo: .callout))
            .foregroundStyle(cheio ? Color.base : .texto2)
            .frame(maxWidth: .infinity, minHeight: 42)
            .background {
                switch estado {
                case .app: forma.fill(.freaks)
                case .fisica: forma.fill(.hope)
                case .hoje: forma.fill(.atos)
                case .futuro: forma.strokeBorder(.linha, lineWidth: 1.5)
                case .vazio: Color.clear
                }
            }
            .accessibilityLabel(Diario.diaEMes(dia))
    }

    private func legenda(_ texto: String, _ cor: Color) -> some View {
        HStack(spacing: 6) {
            Circle().fill(cor).frame(width: 10, height: 10)
            Text(texto).font(.footnote.weight(.medium)).foregroundStyle(.texto2)
        }
    }

    /// 3 semanas terminando na atual, começando no domingo.
    private static func semanas() -> [[Date]] {
        var calendario = Calendar.current
        calendario.firstWeekday = 1
        let hoje = calendario.startOfDay(for: .now)
        let domingo = calendario.date(byAdding: .day, value: -(calendario.component(.weekday, from: hoje) - 1), to: hoje) ?? hoje
        return (0..<3).reversed().map { semana in
            (0..<7).compactMap { calendario.date(byAdding: .day, value: $0 - semana * 7, to: domingo) }
        }
    }
}

/// Textos de data e o conteúdo do 9c, usados no Diário e no 9b.
enum Diario {
    private static let meses = ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"]

    /// "hoje", "ontem" ou "30 nov".
    static func quando(_ dia: Date) -> String {
        let calendario = Calendar.current
        if calendario.isDateInToday(dia) { return "hoje" }
        if calendario.isDateInYesterday(dia) { return "ontem" }
        return "\(calendario.component(.day, from: dia)) \(meses[calendario.component(.month, from: dia) - 1])"
    }

    /// "29 de novembro".
    static func diaEMes(_ dia: Date) -> String {
        dia.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "pt_BR")))
    }

    /// "Terça, 1 de dezembro".
    static func diaCompleto(_ dia: Date) -> String {
        let semana = dia.formatted(.dateTime.weekday(.wide).locale(Locale(identifier: "pt_BR")))
            .replacingOccurrences(of: "-feira", with: "")
        return semana.prefix(1).uppercased() + semana.dropFirst() + ", " + diaEMes(dia)
    }

    /// O card do 9c pra frase de um dia: "DIA 3 · JOÃO 3" e "Bernardo, depois de ler João 3".
    static func conteudoDaFrase(_ registro: RegistroDoDia, registros: [RegistroDoDia]) -> TelaCompartilhar.Conteudo {
        let leitura = registro.leitura
        let dia = Registros.sequencia(de: registros.filter { $0.data <= registro.data }, ate: registro.data)
        return .frase(texto: registro.oQueFicou ?? "", selo: "Dia \(max(dia, 1)) · \(leitura)",
                      assinatura: "\(Ajustes.shared.nome), depois de ler \(leitura)")
    }
}
