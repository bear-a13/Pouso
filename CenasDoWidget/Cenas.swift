import Foundation
import DeveloperToolsSupport

// O widget vivo do Teo: cada momento do dia tem algumas cenas, e a cena muda a cada 3 horas
// e de um dia pro outro. Pra pôr uma arte nova: a imagem entra nos dois catálogos
// (Pouso e PousoWidget) e ganha uma linha na biblioteca abaixo.

/// O momento do dia que o widget mostra. Cada um tem as suas cenas e frases.
nonisolated enum Momento: String, CaseIterable {
    /// Antes do horário do pouso: os apps ainda estão livres.
    case antes
    /// Depois do horário, sem leitura: os apps estão em pausa.
    case pouso
    /// Da hora da noite em diante, sem leitura.
    case noite
    case umTempo
    case feita
    /// Ontem era dia de leitura e ficou sem.
    case recomeco
    /// Hoje não é dia de leitura.
    case diaLivre

    static let horaDaNoite = 20
}

/// Uma cena: o fundo e como o Teo entra no quadro.
nonisolated struct Cena {
    enum Fundo: CaseIterable {
        case amarelo
        case creme
        /// Lima claro com confete (a cena "Animado" do Figma).
        case limaClaro
        /// Lima forte com confete. Nunca com o Teo: o cachecol some.
        case lima
        /// Lilás do Teo.
        case lilas
        /// Papel quadriculado (a cena "Leitor").
        case papel
        /// Lua, estrelas e chão (a cena "Tranquilo"). No claro fica lilás, nunca escuro.
        case noite
    }

    enum Teo {
        /// Uma pose inteira no canto, cortada embaixo.
        case inteiro(ImageResource)
        /// Um rosto saindo da borda de baixo.
        case espiando(ImageResource)
        /// Um rosto grande, cortado pelas bordas.
        case close(ImageResource)
        case nenhum
    }

    let fundo: Fundo
    let teo: Teo

    init(_ fundo: Fundo, _ teo: Teo) {
        self.fundo = fundo
        self.teo = teo
    }
}

nonisolated enum Biblioteca {
    static func cenas(_ momento: Momento) -> [Cena] {
        switch momento {
        case .antes:
            [
                Cena(.amarelo, .inteiro(.teoOi)),
                Cena(.papel, .inteiro(.teoLendo)),
                Cena(.amarelo, .espiando(.teoRostoFeliz)),
                Cena(.creme, .inteiro(.teoCurioso)),
                Cena(.lilas, .close(.teoRostoCurioso)),
            ]
        case .pouso:
            [
                Cena(.amarelo, .inteiro(.teoLendo)),
                Cena(.creme, .inteiro(.teoExplicando)),
                Cena(.papel, .espiando(.teoRostoSurpreso)),
                Cena(.amarelo, .close(.teoRostoNeutro)),
                Cena(.lilas, .inteiro(.teoCurioso)),
                Cena(.amarelo, .espiando(.teoRostoPiscadinha)),
            ]
        case .noite:
            [
                Cena(.noite, .inteiro(.teoTranquilo)),
                Cena(.noite, .espiando(.teoRostoTranquilo)),
                Cena(.lilas, .inteiro(.teoLendo)),
                Cena(.noite, .close(.teoRostoPensativo)),
            ]
        case .umTempo:
            [
                Cena(.lilas, .inteiro(.teoTranquilo)),
                Cena(.amarelo, .espiando(.teoRostoPiscadinha)),
                Cena(.papel, .close(.teoRostoTranquilo)),
            ]
        case .feita:
            [
                Cena(.limaClaro, .inteiro(.teoCelebrando)),
                Cena(.lima, .nenhum),
                Cena(.amarelo, .espiando(.teoRostoEmpolgado)),
                Cena(.limaClaro, .close(.teoRostoFeliz)),
                Cena(.papel, .inteiro(.teoOi)),
            ]
        case .recomeco:
            [
                Cena(.lilas, .espiando(.teoRostoEmpatico)),
                Cena(.amarelo, .inteiro(.teoOi)),
                Cena(.papel, .close(.teoRostoNeutro)),
                Cena(.creme, .inteiro(.teoLendo)),
            ]
        case .diaLivre:
            [
                Cena(.lilas, .inteiro(.teoTranquilo)),
                Cena(.creme, .espiando(.teoRostoPiscadinha)),
                Cena(.amarelo, .close(.teoRostoTranquilo)),
                Cena(.limaClaro, .inteiro(.teoOi)),
            ]
        }
    }
}

/// O que o widget mostra num instante: a cena e a frase do Teo.
nonisolated struct Sorteio {
    let momento: Momento
    let cena: Cena
    let frase: String

    /// Anda uma cena a cada bloco de 3 horas, e a frase anda junto com o dia,
    /// pra cena e frase não formarem sempre os mesmos pares. O pequeno vai um passo à frente
    /// do médio, pra quem tem os dois não ver a mesma arte duas vezes.
    init(resumo: ResumoDoDia, data: Date, pequeno: Bool, calendario: Calendar = .current) {
        let momento = resumo.momento(em: data, calendario: calendario)
        let dia = calendario.ordinality(of: .day, in: .era, for: data) ?? 0
        let vez = dia * 8 + calendario.component(.hour, from: data) / 3 + (pequeno ? 1 : 0)
        let cenas = Biblioteca.cenas(momento)
        let frases = pequeno
            ? FrasesDoTeo.curtas(momento, resumo: resumo)
            : FrasesDoTeo.frases(momento, resumo: resumo)
        self.momento = momento
        cena = cenas[vez % cenas.count]
        frase = frases[(vez + dia) % frases.count]
    }
}

extension ResumoDoDia {
    nonisolated func momento(em data: Date, calendario: Calendar = .current) -> Momento {
        if feita { return .feita }
        if let fim = umTempoAte, data < fim { return .umTempo }
        if !ativoHoje { return .diaLivre }
        if recomeco { return .recomeco }
        if data < horaDaPausa(em: data, calendario: calendario) { return .antes }
        return calendario.component(.hour, from: data) >= Momento.horaDaNoite ? .noite : .pouso
    }
}
