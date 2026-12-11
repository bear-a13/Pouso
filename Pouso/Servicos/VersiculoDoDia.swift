import Foundation

/// Versículo do dia: uma notificação por dia com um versículo de ânimo ou reflexão,
/// que não precisa ser do capítulo do plano. O texto vem da versão escolhida (Almeida ou Livre).
///
/// As listas são só referências ("LIVRO capítulo.versículo", códigos do JSON da Bíblia):
/// dá pra tirar, trocar ou acrescentar à vontade. Todas foram conferidas nas duas versões
/// (existem, começam com maiúscula e cabem numa notificação).
enum VersiculoDoDia {
    /// Horário fixo do versículo.
    static let hora = 12
    static let minuto = 0

    struct Versiculo {
        let codigo: String
        let capitulo: Int
        let versiculo: Int

        /// "Isaías 41.10"
        var referencia: String {
            "\(Biblia.livro(codigo)?.nome ?? codigo) \(capitulo).\(versiculo)"
        }

        /// O texto na versão atual.
        var texto: String? {
            let versiculos = Biblia.capitulo(codigo, capitulo)
            return versiculos.indices.contains(versiculo - 1) ? versiculos[versiculo - 1] : nil
        }
    }

    // MARK: - Listas

    static let coragem = [
        "JOS 1.9", "ISA 41.10", "ISA 40.31", "ISA 40.29", "DEU 31.6", "2TI 1.7", "PHP 4.13",
        "ROM 8.31", "JHN 16.33", "PSA 31.24", "PSA 118.6", "PSA 34.4", "ISA 12.2",
    ]

    static let paz = [
        "JHN 14.27", "ISA 26.3", "PSA 4.8", "COL 3.15", "ROM 15.13", "2TH 3.16", "PSA 29.11",
        "MAT 6.34", "PSA 94.19", "MAT 5.9",
    ]

    static let descanso = [
        "MAT 11.28", "EXO 33.14", "PSA 46.10", "PSA 55.22", "PRO 3.5", "PSA 121.2", "PSA 16.8",
        "PSA 9.10", "PRO 16.3", "PSA 73.26", "HEB 13.5", "PSA 37.4",
    ]

    static let gratidao = [
        "PSA 118.24", "1TH 5.18", "PSA 136.1", "PHP 4.4", "PSA 103.2", "PSA 16.11", "PSA 34.8",
        "ROM 12.12", "PSA 30.5",
    ]

    static let amor = [
        "ROM 8.28", "JER 29.11", "ZEP 3.17", "1JN 4.19", "JHN 3.16", "ROM 5.8", "PSA 139.14",
        "1JN 4.18", "JHN 15.13",
    ]

    static let reflexao = [
        "MAT 6.33", "MIC 6.8", "GAL 6.9", "JAS 1.5", "PSA 90.12", "COL 3.23", "ROM 12.21",
        "PSA 19.14", "1CO 15.58",
    ]

    /// Para quem ficou dias sem ler: graça e recomeço, sem cobrança.
    static let recomeco = [
        "LAM 3.22", "LAM 3.23", "ISA 43.18", "ISA 43.19", "2CO 5.17", "1JN 1.9", "PSA 51.10",
        "PSA 56.3", "PSA 103.12", "HEB 4.16", "PSA 145.14", "JHN 6.37", "LUK 15.20", "ROM 8.1",
        "PSA 34.18", "PSA 147.3", "PHP 1.6", "PRO 24.16", "PSA 145.18",
    ]

    // MARK: - Escolha do dia

    /// Os temas intercalados (um de cada por vez), pra dois dias seguidos não caírem no mesmo tema.
    static let rodizio: [Versiculo] = {
        let temas = [coragem, paz, descanso, gratidao, amor, reflexao]
        let maior = temas.map(\.count).max() ?? 0
        return (0..<maior).flatMap { i in temas.compactMap { $0.indices.contains(i) ? $0[i] : nil } }.compactMap(ler)
    }()

    static let deRecomeco: [Versiculo] = recomeco.compactMap(ler)

    /// O versículo de um dia. Sempre o mesmo pro mesmo dia; `recomecando` usa a lista de recomeço.
    static func doDia(_ dia: Date, recomecando: Bool) -> Versiculo? {
        let lista = recomecando ? deRecomeco : rodizio
        guard !lista.isEmpty else { return nil }
        let numero = Calendar.current.ordinality(of: .day, in: .era, for: dia) ?? 0
        return lista[numero % lista.count]
    }

    /// "JOS 1.9" → Versiculo.
    private static func ler(_ referencia: String) -> Versiculo? {
        let partes = referencia.split(separator: " ")
        guard partes.count == 2 else { return nil }
        let numeros = partes[1].split(separator: ".").compactMap { Int($0) }
        guard numeros.count == 2 else { return nil }
        return Versiculo(codigo: String(partes[0]), capitulo: numeros[0], versiculo: numeros[1])
    }
}
