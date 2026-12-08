import Foundation

/// O que o Teo fala no widget, por momento. Em minúscula, como as anotações dele no app.
/// Marcadores: {nome}, {min} (minutos da leitura), {hora} (horário do pouso),
/// {fim} (fim do "um tempo") e {seq} (sequência). Frase com dado faltando fica de fora.
nonisolated enum FrasesDoTeo {
    static func modelos(_ momento: Momento) -> [String] {
        switch momento {
        case .antes:
            [
                "oi, {nome}!",
                "já dá pra ler, se quiser",
                "que tal antes das {hora}?",
                "começa leve hoje",
                "tô por aqui",
                "adianta e fica livre",
                "sem pressa hoje",
            ]
        case .pouso:
            [
                "bora?",
                "uns {min} minutinhos?",
                "tô te esperando",
                "hora do pouso",
                "vem ler comigo?",
                "pausa boa essa",
            ]
        case .noite:
            [
                "ainda dá tempo",
                "boa noite, {nome}",
                "fecha o dia com calma",
                "devagarinho, sem pressa",
                "antes de dormir?",
                "boa noite!",
            ]
        case .umTempo:
            [
                "aproveita!",
                "te espero às {fim}",
                "tô guardando seu lugar",
                "depois a gente lê",
                "te espero",
                "sem pressa",
            ]
        case .feita:
            [
                "mandou bem!",
                "isso aí, {nome}!",
                "{seq} dias seguidos!",
                "que bom que você veio",
                "lido e guardado",
                "até amanhã!",
            ]
        case .recomeco:
            [
                "hoje é um recomeço",
                "sem culpa, tá?",
                "tô aqui quando quiser",
                "um passo de cada vez",
                "que bom te ver",
                "tô aqui",
            ]
        case .diaLivre:
            [
                "hoje é dia livre",
                "descansa, {nome}",
                "se quiser, tô aqui",
                "folga merecida",
                "descansa!",
            ]
        }
    }

    /// As frases do momento já com os dados. Nunca vazia.
    static func frases(_ momento: Momento, resumo: ResumoDoDia) -> [String] {
        let prontas = modelos(momento).compactMap { preencher($0, resumo: resumo) }
        return prontas.isEmpty ? ["tô por aqui"] : prontas
    }

    /// As que cabem no widget pequeno.
    static func curtas(_ momento: Momento, resumo: ResumoDoDia) -> [String] {
        let curtas = frases(momento, resumo: resumo).filter { $0.count <= 15 }
        return curtas.isEmpty ? ["tô por aqui"] : curtas
    }

    static func preencher(_ modelo: String, resumo: ResumoDoDia) -> String? {
        var frase = modelo
        if frase.contains("{nome}") {
            let nome = resumo.nome.split(separator: " ").first.map(String.init) ?? ""
            guard !nome.isEmpty else { return nil }
            frase = frase.replacingOccurrences(of: "{nome}", with: nome)
        }
        if frase.contains("{seq}") {
            guard resumo.sequencia >= 2 else { return nil }
            frase = frase.replacingOccurrences(of: "{seq}", with: "\(resumo.sequencia)")
        }
        if frase.contains("{fim}") {
            guard let fim = resumo.umTempoAte else { return nil }
            frase = frase.replacingOccurrences(of: "{fim}", with: fim.formatted(date: .omitted, time: .shortened))
        }
        frase = frase.replacingOccurrences(of: "{min}", with: "\(resumo.minutos)")
        frase = frase.replacingOccurrences(of: "{hora}", with: String(format: "%d:%02d", resumo.hora, resumo.minuto))
        return frase
    }
}
