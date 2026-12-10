import Foundation

/// Palavras da época que o Teo explica pra quem está começando (O2). O app escolhe a palavra e manda o
/// significado pronto: sozinho, o modelo pequeno explicava o que não precisava ("cuspo", "céu").
enum TeoGlossario {
    struct Termo: Equatable {
        let palavra: String
        let significado: String
        let raizes: [String]
    }

    static let termos = [
        Termo(palavra: "sinagoga", significado: "o lugar onde os judeus se reuniam pra orar e ouvir as Escrituras", raizes: ["sinagog", "synagog"]),
        Termo(palavra: "fariseus", significado: "um grupo religioso judeu que seguia a Lei com muito rigor", raizes: ["farise", "pharise"]),
        Termo(palavra: "samaritanos", significado: "um povo vizinho dos judeus, e os dois não se davam bem", raizes: ["samaritan"]),
        Termo(palavra: "escribas", significado: "os estudiosos que copiavam e ensinavam a Lei", raizes: ["escriba"]),
        Termo(palavra: "publicanos", significado: "os cobradores de impostos pra Roma", raizes: ["publican"]),
        Termo(palavra: "gentios", significado: "quem não era judeu", raizes: ["gentio"]),
        Termo(palavra: "Sinédrio", significado: "o conselho que julgava entre os judeus", raizes: ["sinedri", "synedri"]),
        Termo(palavra: "sumo sacerdote", significado: "o líder dos sacerdotes do templo", raizes: ["sumo sacerdote", "summo sacerdote", "sumo pontifice", "summo pontifice"]),
        Termo(palavra: "Páscoa", significado: "a festa que lembra a saída do Egito", raizes: ["pascoa", "paschoa"]),
        Termo(palavra: "sábado", significado: "o dia de descanso dos judeus", raizes: ["sabado", "sabbado"]),
    ]

    static func achar(em texto: String) -> [Termo] {
        let frase = " " + TipoDePergunta.normal(texto)
        return termos.filter { termo in termo.raizes.contains { frase.contains(" " + $0) } }
    }
}
