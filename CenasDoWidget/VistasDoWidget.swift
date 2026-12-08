import SwiftUI

// As vistas do widget, usadas pelo PousoWidget e pela galeria de teste do app.
// O fundo vai à parte (FundoDaCena) porque o widget o entrega no containerBackground.

extension Cena.Fundo {
    var cor: Color {
        switch self {
        case .amarelo: .atos
        case .creme: .atosClaro
        case .limaClaro: .freaksClaro
        case .lima: .freaks
        case .lilas, .noite: .iaSuperficie
        case .papel: .cenaPapel
        }
    }

    /// Fundo de cor fixa (o mesmo no claro e no escuro): texto sempre base.
    private var fixo: Bool {
        switch self {
        case .amarelo, .creme, .limaClaro, .lima: true
        case .lilas, .noite, .papel: false
        }
    }

    var texto: Color { fixo ? .base : .texto }
    /// A frase do Teo: base nos fundos de cor, o lilás do Teo nos outros.
    var frase: Color { fixo ? .base : .iaTexto }
}

private enum FonteDoWidget {
    static let bricolage = "BricolageGrotesque-ExtraBold"
    static let caveat = "Caveat-Bold"
}

// MARK: - Médio

struct WidgetMedio: View {
    let resumo: ResumoDoDia
    let data: Date
    let cena: Cena
    let frase: String

    var body: some View {
        ZStack {
            TeoNaCena(teo: cena.teo, pequeno: false)

            VStack(alignment: .leading, spacing: 0) {
                Text(frase)
                    .font(.custom(FonteDoWidget.caveat, fixedSize: 24))
                    .foregroundStyle(cena.fundo.frase)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(resumo.leitura)
                    .font(.custom(FonteDoWidget.bricolage, fixedSize: 38))
                    .frame(height: 42)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(resumo.titulo)
                    .font(.system(size: 14, weight: .medium))
                    .lineLimit(1)
                Spacer(minLength: 0)
                Rodape(resumo: resumo, data: data)
            }
            .foregroundStyle(cena.fundo.texto)
            .frame(maxWidth: 210, maxHeight: .infinity, alignment: .topLeading)
            .padding(.top, 12)
            .padding(.horizontal, 18)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
        .accessibilityElement(children: .combine)
    }
}

/// O estado dos apps, com o cadeado.
private struct Rodape: View {
    let resumo: ResumoDoDia
    let data: Date

    var body: some View {
        let (icone, texto) = conteudo
        HStack(spacing: 6) {
            Image(systemName: icone)
            Text(texto)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .font(.system(size: 13, weight: .semibold))
        // Termina antes do Teo, que fica no canto de baixo.
        .frame(maxWidth: 180, alignment: .leading)
    }

    private var conteudo: (String, String) {
        let apps = resumo.apps == 1 ? "1 app" : "\(resumo.apps) apps"
        if resumo.feita { return ("lock.open.fill", "Liberados \(resumo.liberadosAte)") }
        if let fim = resumo.umTempoAte, data < fim {
            return ("lock.open.fill", "pausam de novo às \(fim.formatted(date: .omitted, time: .shortened))")
        }
        if !resumo.ativoHoje { return ("lock.open.fill", "Apps liberados hoje") }
        if data < resumo.horaDaPausa(em: data) {
            return ("lock.open.fill", "\(apps) pausam às \(String(format: "%d:%02d", resumo.hora, resumo.minuto))")
        }
        return ("lock.fill", "\(apps) em pausa · \(resumo.minutos) min")
    }
}

// MARK: - Pequeno

/// A frase do Teo e a sequência, com o Teo por baixo. Sem sequência (começo ou recomeço), a leitura de hoje.
struct WidgetPequeno: View {
    let resumo: ResumoDoDia
    let cena: Cena
    let frase: String

    var body: some View {
        ZStack {
            TeoNaCena(teo: cena.teo, pequeno: true)

            VStack(alignment: .leading, spacing: 0) {
                Text(frase)
                    .font(.custom(FonteDoWidget.caveat, fixedSize: 21))
                    .foregroundStyle(cena.fundo.frase)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                if resumo.sequencia > 0 {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(resumo.sequencia)")
                            .font(.custom(FonteDoWidget.bricolage, fixedSize: 46))
                        Text(resumo.sequencia == 1 ? "dia" : "dias")
                            .font(.system(size: 16, weight: .bold))
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                } else {
                    Text(resumo.leitura)
                        .font(.custom(FonteDoWidget.bricolage, fixedSize: 30))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
            }
            .foregroundStyle(cena.fundo.texto)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(14)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Teo

/// O Teo no canto de baixo, do jeito da cena.
struct TeoNaCena: View {
    let teo: Cena.Teo
    let pequeno: Bool

    /// Poses: 240×250. Rostos: 156×136, já cortados nos ombros.
    private static let pose: CGFloat = 250 / 240
    private static let rosto: CGFloat = 136 / 156

    var body: some View {
        switch teo {
        case .inteiro(let imagem):
            arte(imagem, largura: pequeno ? 100 : 150, proporcao: Self.pose, x: pequeno ? 14 : 8, y: pequeno ? 20 : 30)
        case .espiando(let imagem):
            arte(imagem, largura: pequeno ? 112 : 136, proporcao: Self.rosto, x: pequeno ? 16 : -16, y: pequeno ? 22 : 16)
        case .close(let imagem):
            arte(imagem, largura: pequeno ? 160 : 200, proporcao: Self.rosto, x: pequeno ? 40 : 56, y: pequeno ? 40 : 50)
        case .nenhum:
            Color.clear
        }
    }

    private func arte(_ imagem: ImageResource, largura: CGFloat, proporcao: CGFloat, x: CGFloat, y: CGFloat) -> some View {
        Image(imagem)
            .resizable()
            .frame(width: largura, height: largura * proporcao)
            .offset(x: x, y: y)
            // minWidth/minHeight 0: a arte maior que o widget não pode esticar o quadro.
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .bottomTrailing)
            .accessibilityHidden(true)
    }
}

// MARK: - Fundo

/// A cor da cena e os enfeites das cenas do Figma: quadriculado, confete, céu de noite.
struct FundoDaCena: View {
    let fundo: Cena.Fundo
    let pequeno: Bool

    var body: some View {
        ZStack {
            fundo.cor
            switch fundo {
            case .papel: Quadriculado()
            case .limaClaro, .lima: Enfeites(pecas: Self.confete, pequeno: pequeno)
            case .noite: Enfeites(pecas: Self.ceu, pequeno: pequeno)
            case .amarelo, .creme, .lilas: EmptyView()
            }
        }
    }

    /// Da cena "Animado" (179×150).
    private static let confete: [Peca] = [
        Peca(x: 18, y: 20, largura: 8, altura: 16, angulo: -25, cor: .atos),
        Peca(x: 152, y: 28, largura: 8, altura: 16, angulo: 20, cor: .hope),
        Peca(x: 150, y: 104, largura: 7, altura: 14, angulo: -35, cor: .base),
        Peca(x: 16, y: 96, largura: 7, altura: 14, angulo: 30, cor: .hope6),
        Peca(x: 120, y: 14, largura: 6, altura: 12, angulo: -15, cor: .iconeLima),
        Peca(redonda: 44, 64, raio: 4, cor: .atos),
        Peca(redonda: 137, 67, raio: 3, cor: .base),
    ]

    /// Da cena "Tranquilo" (179×150): chão, lua e estrelas.
    private static let ceu: [Peca] = [
        Peca(x: -60, y: 104, largura: 300, altura: 130, angulo: 0, cor: .cenaChao, oval: true),
        Peca(redonda: 151, 29, raio: 13, cor: .cenaLua),
        Peca(redonda: 26.5, 28.5, raio: 2.5, cor: .cenaEstrela),
        Peca(redonda: 58, 52, raio: 2, cor: .cenaEstrela),
        Peca(redonda: 112, 24, raio: 2, cor: .cenaEstrela),
    ]
}

private struct Peca {
    var x: CGFloat
    var y: CGFloat
    var largura: CGFloat
    var altura: CGFloat
    var angulo: Double
    var cor: Color
    var oval = false

    init(x: CGFloat, y: CGFloat, largura: CGFloat, altura: CGFloat, angulo: Double, cor: Color, oval: Bool = false) {
        self.x = x
        self.y = y
        self.largura = largura
        self.altura = altura
        self.angulo = angulo
        self.cor = cor
        self.oval = oval
    }

    init(redonda cx: CGFloat, _ cy: CGFloat, raio: CGFloat, cor: Color) {
        self.init(x: cx - raio, y: cy - raio, largura: raio * 2, altura: raio * 2, angulo: 0, cor: cor, oval: true)
    }
}

/// As peças num quadro de 179×150 no canto de baixo à direita, como nas cenas do Figma.
/// No pequeno, só ficam as da direita (e o chão), um pouco mais baixas: em cima e à esquerda fica o texto.
private struct Enfeites: View {
    let pecas: [Peca]
    let pequeno: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(Array(pecas.enumerated()), id: \.offset) { _, peca in
                if !pequeno || peca.x > 130 || peca.largura > 100 {
                    Group {
                        if peca.oval {
                            Ellipse().fill(peca.cor)
                        } else {
                            RoundedRectangle(cornerRadius: 3).fill(peca.cor)
                        }
                    }
                    .frame(width: peca.largura, height: peca.altura)
                    .rotationEffect(.degrees(peca.angulo), anchor: .topLeading)
                    .offset(x: peca.x, y: peca.y)
                }
            }
        }
        .frame(width: 179, height: 150, alignment: .topLeading)
        .offset(x: pequeno ? 0 : 14, y: pequeno ? 20 : 0)
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .bottomTrailing)
        .accessibilityHidden(true)
    }
}

/// Da cena "Leitor": linhas a cada 18 pontos.
private struct Quadriculado: View {
    var body: some View {
        Canvas { contexto, tamanho in
            var linhas = Path()
            for x in stride(from: 9.0, to: tamanho.width, by: 18) {
                linhas.addRect(CGRect(x: x, y: 0, width: 1, height: tamanho.height))
            }
            for y in stride(from: 9.0, to: tamanho.height, by: 18) {
                linhas.addRect(CGRect(x: 0, y: y, width: tamanho.width, height: 1))
            }
            contexto.fill(linhas, with: .color(.linha))
        }
        .accessibilityHidden(true)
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
