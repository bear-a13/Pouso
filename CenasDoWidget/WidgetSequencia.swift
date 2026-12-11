import SwiftUI
import UIKit
import WidgetKit

// Proposta 2B do Figma ("Não deixa seu pouso acabar hoje."): a sequência é o herói do widget,
// como a ofensiva do Duolingo, com a pegada no lugar do fogo. A trilha do livro fica em segundo plano.
// Pequeno em 4 estados, médio com a semana e quanto falta, tela bloqueada, e o versículo do dia.

/// Os 4 estados do pequeno: 7h antes de ler, depois de ler, 20h ainda sem ler, e quando a sequência quebrou.
nonisolated enum EstadoDaSequencia {
    case neutro
    case mantida
    case risco
    case recomeco

    /// A hora em que o widget entra no "acaba hoje".
    static let horaDaNoite = 20

    /// Às 20h é o único momento de urgência do dia. Sem sequência não tem o que perder.
    init(resumo: ResumoDoDia, data: Date, calendario: Calendar = .current) {
        if resumo.feita {
            self = .mantida
        } else if !resumo.ativoHoje {
            self = .neutro
        } else if resumo.recomeco {
            self = .recomeco
        } else if resumo.sequencia > 0, calendario.component(.hour, from: data) >= Self.horaDaNoite {
            self = .risco
        } else {
            self = .neutro
        }
    }
}

// MARK: - Cores

extension Color {
    /// Claro no claro, base no escuro: no light não tem superfície escura.
    fileprivate static let widgetNeutro = Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(.base) : .white })
    /// A pegada e as bolinhas feitas: lima no escuro, um lima mais fechado no claro (freaks-3).
    fileprivate static let widgetLima = Color(UIColor {
        $0.userInterfaceStyle == .dark ? UIColor(.freaks) : UIColor(red: 0x92 / 255, green: 0xCC / 255, blue: 0x2F / 255, alpha: 1)
    })
}

private struct Estilo {
    let fundo: Color
    let texto: Color
    /// A pegada grande.
    let pegada: Color
    /// "dias seguidos".
    let rotulo: Color
    /// Bolinha feita da semana e a pegada dentro dela.
    let feito: Color
    let feitoPegada: Color
    /// O anel tracejado de hoje.
    let hoje: Color
    /// Dias sem leitura, futuros e o trilho da barra.
    let apagado: Color

    static func de(_ estado: EstadoDaSequencia) -> Estilo {
        switch estado {
        case .neutro:
            Estilo(fundo: .widgetNeutro, texto: .texto, pegada: .widgetLima, rotulo: .iaTexto,
                   feito: .widgetLima, feitoPegada: .base, hoje: .hojeTexto, apagado: .texto.opacity(0.08))
        case .mantida:
            Estilo(fundo: .freaks, texto: .base, pegada: .base, rotulo: .base,
                   feito: .base, feitoPegada: .freaks, hoje: .base, apagado: .base.opacity(0.15))
        case .risco:
            Estilo(fundo: .atos, texto: .base, pegada: .base, rotulo: .base,
                   feito: .base, feitoPegada: .atos, hoje: .base, apagado: .base.opacity(0.15))
        case .recomeco:
            Estilo(fundo: .hope, texto: .base, pegada: .base, rotulo: .base,
                   feito: .base, feitoPegada: .hope, hoje: .base, apagado: .base.opacity(0.15))
        }
    }
}

private enum FonteDaSequencia {
    static func bricolage(_ tamanho: CGFloat) -> Font { .custom("BricolageGrotesque-ExtraBold", fixedSize: tamanho) }
    static func caveat(_ tamanho: CGFloat) -> Font { .custom("Caveat-Bold", fixedSize: tamanho) }
    static func serifa(_ tamanho: CGFloat) -> Font { .custom("SourceSerif4-Regular", fixedSize: tamanho) }
    /// No Figma é Space Mono; no widget vai a mono do sistema pra não carregar mais uma fonte.
    static func mono(_ tamanho: CGFloat) -> Font { .system(size: tamanho, weight: .bold, design: .monospaced) }
}

// MARK: - Pegada

/// A marca do Pouso: três dedos e o calcanhar, em traço redondo. Do estudo "pegada · estudo" do Figma.
/// Traço grosso demais vira cacto, por isso o traço é fino e o desenho muda com o tamanho.
struct Pegada: Shape {
    enum Desenho {
        /// "B": o desenho do Figma (15 × 21,875), pra pegada grande ao lado do número.
        case grande
        /// "D": dedos mais abertos e calcanhar curto (17 × 20), pras pegadas pequenas da semana.
        case aberta

        /// Os pontos no quadro do desenho: o centro e as quatro pontas.
        var centro: CGPoint { self == .grande ? CGPoint(x: 7.5, y: 14.375) : CGPoint(x: 8.5, y: 13) }
        var pontas: [CGPoint] {
            switch self {
            case .grande: [CGPoint(x: 7.5, y: 0), CGPoint(x: 0, y: 5.625), CGPoint(x: 15, y: 5.625), CGPoint(x: 7.5, y: 21.875)]
            case .aberta: [CGPoint(x: 8.5, y: 0), CGPoint(x: 0, y: 7), CGPoint(x: 17, y: 7), CGPoint(x: 8.5, y: 20)]
            }
        }
        var tamanho: CGSize { self == .grande ? CGSize(width: 15, height: 21.875) : CGSize(width: 17, height: 20) }
        /// O traço numa pegada de 22 de altura: 4 na grande, 3,5 na aberta.
        var traco: CGFloat { self == .grande ? 4 : 3.5 }
    }

    var desenho: Desenho

    func path(in rect: CGRect) -> Path {
        let x = rect.width / desenho.tamanho.width
        let y = rect.height / desenho.tamanho.height
        func ponto(_ p: CGPoint) -> CGPoint { CGPoint(x: rect.minX + p.x * x, y: rect.minY + p.y * y) }
        var caminho = Path()
        for fim in desenho.pontas {
            caminho.move(to: ponto(desenho.centro))
            caminho.addLine(to: ponto(fim))
        }
        return caminho
    }
}

/// A pegada cabendo em `altura`, com a ponta redonda inteira. Pequena (até 16) usa o desenho aberto.
struct IconePegada: View {
    var altura: CGFloat
    var cor: Color

    var body: some View {
        let desenho: Pegada.Desenho = altura <= 16 ? .aberta : .grande
        let escala = (altura - desenho.traco) / 22
        let traco = desenho.traco * escala
        Pegada(desenho: desenho)
            .stroke(cor, style: StrokeStyle(lineWidth: traco, lineCap: .round, lineJoin: .round))
            .frame(width: desenho.tamanho.width * escala, height: desenho.tamanho.height * escala)
            .padding(traco / 2)
            .accessibilityHidden(true)
    }
}

// MARK: - Textos

extension ResumoDoDia {
    /// No recomeço o número já é o dia 1, sem tela de fracasso.
    fileprivate var numeroDaSequencia: Int { recomeco && !feita ? max(sequencia, 1) : sequencia }

    fileprivate var rotuloDaSequencia: String {
        if recomeco && !feita { return "dia. bora de novo." }
        return numeroDaSequencia == 1 ? "dia seguido" : "dias seguidos"
    }

    fileprivate var volta: String { "volta \(voltaQuando ?? "amanhã")" }

    /// "João 4 de 21 · faltam 17".
    fileprivate var trilha: (texto: String, progresso: Double)? {
        guard let capitulo, let totalCapitulos, totalCapitulos > 0 else { return nil }
        let faltam = max(totalCapitulos - capitulo, 0)
        return ("\(leitura) de \(totalCapitulos) · faltam \(faltam)", Double(capitulo) / Double(totalCapitulos))
    }
}

// MARK: - Pequeno

/// Do pequeno "manhã" do Figma: o número grande com "dias", uma frase de duas linhas,
/// o rosto do Teo saindo do canto de baixo à esquerda e a ação no canto de baixo à direita.
struct SequenciaPequeno: View {
    let resumo: ResumoDoDia
    let data: Date

    var body: some View {
        let estado = EstadoDaSequencia(resumo: resumo, data: data)
        let estilo = Estilo.de(estado)
        ZStack {
            teo(estado)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    IconePegada(altura: 28, cor: estilo.pegada)
                        .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 6 }
                    Text("\(resumo.numeroDaSequencia)")
                        .font(FonteDaSequencia.bricolage(60))
                    Text(resumo.numeroDaSequencia == 1 ? "dia" : "dias")
                        .font(FonteDaSequencia.bricolage(30))
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.leading, -9)
                .frame(height: 58, alignment: .bottom)
                Text(frase(estado))
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: 136, alignment: .leading)
                Spacer(minLength: 0)
                Text(acao(estado))
                    .font(.system(size: 11, weight: .medium))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .foregroundStyle(estilo.texto)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(.horizontal, 16)
            .padding(.top, 2)
            .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
        .accessibilityElement(children: .combine)
    }

    private func frase(_ estado: EstadoDaSequencia) -> String {
        switch estado {
        case .neutro:
            if !resumo.ativoHoje { return "Hoje é dia livre." }
            return resumo.sequencia == 0 ? "Comece a sua\nsérie hoje!" : "Mantenha a sua\nSérie ativa!"
        case .mantida: return "Série mantida!\nLeitura feita."
        case .risco: return "Não deixa sua\nsérie acabar hoje!"
        case .recomeco:
            if let recorde = resumo.recorde, recorde > 0 { return "Bora de novo!\nSeu recorde: \(recorde)" }
            return "Bora de novo!"
        }
    }

    private func acao(_ estado: EstadoDaSequencia) -> String {
        switch estado {
        case .neutro: resumo.ativoHoje ? "Ler agora" : ""
        case .mantida: resumo.volta
        case .risco: "Ler · \(resumo.minutos) min"
        case .recomeco: "Ler agora"
        }
    }

    /// O rosto do Teo saindo do canto de baixo à esquerda. Nunca no lima: o cachecol some.
    @ViewBuilder
    private func teo(_ estado: EstadoDaSequencia) -> some View {
        switch estado {
        case .neutro: RostoNoCanto(imagem: .teoRostoCurioso)
        case .risco: RostoNoCanto(imagem: .teoRostoSurpreso)
        case .recomeco: RostoNoCanto(imagem: .teoRostoEmpatico)
        case .mantida: EmptyView()
        }
    }
}

/// O rosto (156 × 136) com 96 de largura, cortado pelas bordas de baixo e da esquerda, como no Figma.
private struct RostoNoCanto: View {
    let imagem: ImageResource

    var body: some View {
        Image(imagem)
            .resizable()
            .frame(width: 96, height: 96 * 136 / 156)
            .offset(x: -16, y: 20)
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .bottomLeading)
            .accessibilityHidden(true)
    }
}

private struct TeoNoCanto: View {
    let imagem: ImageResource
    let largura: CGFloat
    var proporcao: CGFloat = 250 / 240
    var x: CGFloat = 2
    var y: CGFloat = 4

    var body: some View {
        Image(imagem)
            .resizable()
            .frame(width: largura, height: largura * proporcao)
            .offset(x: x, y: y)
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .bottomTrailing)
            .accessibilityHidden(true)
    }
}

// MARK: - Médio

/// A sequência na frente, a semana em pegadas e a trilha do livro atrás.
struct SequenciaMedio: View {
    let resumo: ResumoDoDia
    let data: Date

    var body: some View {
        let estado = EstadoDaSequencia(resumo: resumo, data: data)
        // O médio só tem o neutro e o das 20h.
        let estilo = Estilo.de(estado == .risco ? .risco : .neutro)
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 4) {
                        IconePegada(altura: 30, cor: estilo.pegada)
                        Text("\(resumo.numeroDaSequencia)")
                            .font(FonteDaSequencia.bricolage(60))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .frame(height: 60)
                    }
                    Text(resumo.rotuloDaSequencia)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(estilo.rotulo)
                }
                Spacer(minLength: 8)
                Semana(resumo: resumo, estilo: estilo)
                    .fixedSize()
                    .padding(.top, 8)
            }
            Spacer(minLength: 0)
            Text(rodape(estado))
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            if let trilha = resumo.trilha {
                Text(trilha.texto)
                    .font(FonteDaSequencia.mono(9))
                    .foregroundStyle(estilo.rotulo)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.top, 2)
                Barra(progresso: trilha.progresso, estilo: estilo)
                    .padding(.top, 4)
            }
        }
        .foregroundStyle(estilo.texto)
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
    }

    private func rodape(_ estado: EstadoDaSequencia) -> String {
        switch estado {
        case .risco: "Não deixa seus \(resumo.sequencia) dias acabarem hoje."
        case .mantida: "Lido hoje · \(resumo.volta)"
        case .recomeco: "Bora de novo: \(resumo.leitura) · \(resumo.minutos) min"
        case .neutro: resumo.ativoHoje ? "Hoje: \(resumo.leitura) · \(resumo.minutos) min" : "Hoje é dia livre"
        }
    }
}

/// S T Q Q S S D: pegada nos dias lidos, anel tracejado em hoje.
private struct Semana: View {
    let resumo: ResumoDoDia
    let estilo: Estilo

    private static let letras = ["S", "T", "Q", "Q", "S", "S", "D"]

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<7, id: \.self) { indice in
                VStack(spacing: 6) {
                    bolinha(dia(indice))
                        .frame(width: 24, height: 24)
                    Text(Self.letras[indice])
                        .font(FonteDaSequencia.mono(10))
                        .foregroundStyle(estilo.rotulo)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private enum Dia { case feito, hoje, apagado }

    /// Segunda = 0. Os dias de antes de hoje vêm dos últimos 7; os de depois ficam apagados.
    private func dia(_ indice: Int) -> Dia {
        let calendario = Calendar.current
        let semana = (calendario.component(.weekday, from: resumo.dia) + 5) % 7
        let distancia = indice - semana
        if distancia == 0 { return resumo.feita || resumo.ultimos7.last == true ? .feito : .hoje }
        guard distancia < 0, resumo.ultimos7.indices.contains(6 + distancia) else { return .apagado }
        return resumo.ultimos7[6 + distancia] ? .feito : .apagado
    }

    @ViewBuilder
    private func bolinha(_ dia: Dia) -> some View {
        switch dia {
        case .feito:
            Circle().fill(estilo.feito)
                .overlay { IconePegada(altura: 13, cor: estilo.feitoPegada) }
        case .hoje:
            Circle().strokeBorder(estilo.hoje, style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
        case .apagado:
            Circle().fill(estilo.apagado)
        }
    }
}

private struct Barra: View {
    let progresso: Double
    let estilo: Estilo

    var body: some View {
        Capsule()
            .fill(estilo.apagado)
            .frame(height: 6)
            .overlay(alignment: .leading) {
                GeometryReader { geo in
                    Capsule()
                        .fill(estilo.feito)
                        .frame(width: max(6, geo.size.width * min(max(progresso, 0), 1)))
                }
            }
    }
}

/// O fundo de cada estado, pro containerBackground.
struct FundoDaSequencia: View {
    let resumo: ResumoDoDia
    let data: Date
    let medio: Bool

    var body: some View {
        let estado = EstadoDaSequencia(resumo: resumo, data: data)
        let estilo = Estilo.de(medio && estado != .risco ? .neutro : estado)
        estilo.fundo
    }
}

// MARK: - Tela bloqueada

/// Circular: a pegada e o número. O sistema pinta tudo de uma cor só.
struct SequenciaCircular: View {
    let resumo: ResumoDoDia

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 0) {
                IconePegada(altura: 14, cor: .primary)
                Text("\(resumo.numeroDaSequencia)")
                    .font(FonteDaSequencia.bricolage(22))
                    .minimumScaleFactor(0.6)
            }
        }
        .accessibilityLabel("\(resumo.numeroDaSequencia) \(resumo.rotuloDaSequencia)")
    }
}

/// Retangular: a sequência e a leitura. Às 20h troca pra "acaba hoje".
struct SequenciaRetangular: View {
    let resumo: ResumoDoDia
    let data: Date

    var body: some View {
        let estado = EstadoDaSequencia(resumo: resumo, data: data)
        VStack(alignment: .leading, spacing: 0) {
            Text("\(resumo.numeroDaSequencia) \(resumo.rotuloDaSequencia)".uppercased())
                .font(.system(size: 13, weight: .bold))
            Group {
                switch estado {
                case .neutro:
                    Text(resumo.ativoHoje ? "leia hoje pra manter" : "hoje é dia livre")
                    if resumo.ativoHoje { Text("\(resumo.leitura) · \(resumo.minutos) min") }
                case .mantida:
                    Text("lido hoje ✓")
                    Text(resumo.volta)
                case .risco:
                    Text("acaba hoje · \(resumo.minutos) min")
                    Text(resumo.leitura)
                case .recomeco:
                    Text("bora de novo")
                    Text("\(resumo.leitura) · \(resumo.minutos) min")
                }
            }
            .font(.system(size: 12, weight: .medium))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Em linha, acima do relógio.
struct SequenciaEmLinha: View {
    let resumo: ResumoDoDia

    var body: some View {
        if resumo.feita {
            Text("\(resumo.numeroDaSequencia) dias · lido hoje")
        } else if resumo.ativoHoje {
            Text("\(resumo.numeroDaSequencia) dias · \(resumo.leitura) te espera")
        } else {
            Text("\(resumo.numeroDaSequencia) dias · dia livre")
        }
    }
}

// MARK: - Versículo do dia

struct VersiculoMedio: View {
    let resumo: ResumoDoDia

    var body: some View {
        ZStack {
            TeoNoCanto(imagem: .teoRostoPiscadinha, largura: 72, proporcao: 136 / 156, x: 4, y: 10)
            VStack(alignment: .leading, spacing: 0) {
                Text("versículo do dia\u{202F}")
                    .font(FonteDaSequencia.caveat(19))
                    .foregroundStyle(.iaTexto)
                Spacer(minLength: 4)
                Text("“\(resumo.versiculoDoWidget.texto)”")
                    .font(FonteDaSequencia.serifa(19))
                    .lineSpacing(3)
                    .minimumScaleFactor(0.6)
                    .foregroundStyle(.texto)
                Text(resumo.versiculoDoWidget.referencia)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.texto2)
                    .padding(.top, 6)
            }
            .frame(maxWidth: 262, maxHeight: .infinity, alignment: .topLeading)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
        .accessibilityElement(children: .combine)
    }
}

struct VersiculoRetangular: View {
    let resumo: ResumoDoDia

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text("Versículo do dia")
                .font(.system(size: 13, weight: .bold))
            Text("“\(resumo.versiculoDoWidget.texto)”")
                .font(FonteDaSequencia.serifa(11))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            Text(resumo.versiculoDoWidget.referencia)
                .font(.system(size: 9, weight: .semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension ResumoDoDia {
    /// O versículo gravado pelo app, ou o do Figma antes do primeiro uso.
    fileprivate var versiculoDoWidget: (texto: String, referencia: String) {
        if let versiculo, let versiculoReferencia { return (versiculo, versiculoReferencia) }
        return ("Quem beber da água que eu lhe der nunca terá sede.", "João 4.14")
    }
}

// MARK: - Exemplo

extension ResumoDoDia {
    /// Pra galeria de widgets e pra antes do primeiro uso.
    static let exemplo = ResumoDoDia(
        dia: Calendar.current.startOfDay(for: .now), leitura: "João 1", titulo: "O Verbo se fez carne", minutos: 5,
        feita: false, ativoHoje: true, proximaLeitura: "João 2", proximoTitulo: "As bodas de Caná", proximosMinutos: 5,
        apps: 0, sequencia: 0, ultimos7: Array(repeating: false, count: 7), liberadosAte: "", umTempoAte: nil, umTempoMinutos: 15,
        nome: "", recomeco: false, hora: 7, minuto: 0, diasAtivos: Array(1...7)
    )
}
