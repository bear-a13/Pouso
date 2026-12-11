import SwiftUI

// Estilos de texto do Pouso (seção 7.3 do contexto).
// Use assim: Text("João 4").font(.tituloCard)
//
// As fontes customizadas usam relativeTo: pra crescer com o Dynamic Type.
// Os estilos em SF Pro usam o estilo do sistema mais próximo do Figma
// (diferença de 1 pt no máximo), que já cresce com o Dynamic Type sozinho.
extension Font {
    // MARK: Bricolage Grotesque

    /// O número gigante decorativo ao fundo do card da leitura. Não cresce com Dynamic Type.
    static let numeroDecorativo = Font.custom(Fonte.bricolageExtraBold, fixedSize: 340)
    /// "João 4" na Bíblia física (E2).
    static let tituloBibliaFisica = Font.custom(Fonte.bricolageExtraBold, size: 64, relativeTo: .largeTitle)
    /// "04:32", o cronômetro da Bíblia física (E2).
    static let cronometro = Font.custom(Fonte.bricolageExtraBold, size: 52, relativeTo: .largeTitle)
    /// "João 4" no card da leitura.
    static let tituloCard = Font.custom(Fonte.bricolageExtraBold, size: 56, relativeTo: .largeTitle)
    /// "Leitura feita!", "João completo!".
    static let tituloCelebracao = Font.custom(Fonte.bricolageExtraBold, size: 42, relativeTo: .largeTitle)
    /// "João 4" na leitura, "João 3" no registro.
    static let tituloCapitulo = Font.custom(Fonte.bricolageExtraBold, size: 40, relativeTo: .largeTitle)
    /// "Bíblia", "Diário", "Ajustes", "Pombos".
    static let tituloGrande = Font.custom(Fonte.bricolageExtraBold, size: 34, relativeTo: .largeTitle)
    /// "Pare, pouse e leia." (O1).
    static let tituloBoasVindas = Font.custom(Fonte.bricolageExtraBold, size: 38, relativeTo: .largeTitle)
    /// "Que horas você quer pousar?".
    static let tituloOnboarding = Font.custom(Fonte.bricolageExtraBold, size: 32, relativeTo: .largeTitle)
    /// "Pra pausar seus apps, preciso de uma permissão" (O4).
    /// 30: "Precisa de um tempo?" (1c).
    static let tituloUmTempo = Font.custom(Fonte.bricolageExtraBold, size: 30, relativeTo: .title)
    static let tituloOnboardingMenor = Font.custom(Fonte.bricolageExtraBold, size: 28, relativeTo: .title)
    /// "07:00 · todo dia", "6 apps" (cards dos Ajustes, E3).
    static let valorAjuste = Font.custom(Fonte.bricolageExtraBold, size: 26, relativeTo: .title2)
    /// O número do "Capítulos por dia" (E3).
    static let numeroAjuste = Font.custom(Fonte.bricolageExtraBold, size: 18, relativeTo: .body)
    /// "7:00", "21", "100%".
    static let numeroCard = Font.custom(Fonte.bricolageExtraBold, size: 28, relativeTo: .title)
    /// "Oi, Bernardo", "6 apps".
    static let saudacao = Font.custom(Fonte.bricolageExtraBold, size: 24, relativeTo: .title2)
    /// "Jesus e a mulher samaritana".
    static let subtituloCapitulo = Font.custom(Fonte.bricolageBold, size: 22, relativeTo: .title2)
    /// "Ir pro Hoje", "Voltar pro Hoje".
    static let botaoBricolage = Font.custom(Fonte.bricolageExtraBold, size: 20, relativeTo: .title3)
    /// Opções do O2.
    static let opcao = Font.custom(Fonte.bricolageExtraBold, size: 19, relativeTo: .headline)
    /// Dias da semana e do calendário.
    static let numeroCalendario = Font.custom(Fonte.bricolageExtraBold, size: 17, relativeTo: .body)
    /// "HORÁRIO", "SEQUÊNCIA". Use com .textCase(.uppercase) e .tracking(0.5).
    static let rotuloCard = Font.custom(Fonte.bricolageExtraBold, size: 12, relativeTo: .caption)

    // MARK: SF Pro (sistema)

    /// "Continuar", "Bora começar".
    static let botao = Font.body.weight(.semibold)
    /// Textos de apoio.
    static let corpo = Font.body
    /// Fala do Teo no balão.
    static let corpoMedio = Font.subheadline.weight(.medium)
    /// Mensagens da conversa com o Teo.
    static let chat = Font.callout
    /// Texto bíblico, opção "Sem serifa" (padrão).
    static let leitura = Font.title3.weight(.medium)
    /// Números de versículo. Cor: .acaoTexto.
    static let numeroVersiculo = Font.subheadline.weight(.semibold)
    /// "ÚLTIMAS SEMANAS", "O QUE FICOU". Use com .textCase(.uppercase) e .tracking(0.8).
    static let secao = Font.footnote.weight(.semibold)
    /// "LEITURA DE HOJE". Use com .textCase(.uppercase) e .tracking(0.7).
    static let selo = Font.caption2.weight(.bold)
    /// "voltam depois da leitura".
    static let legenda = Font.caption

    // MARK: Source Serif 4

    /// Texto bíblico, opção "Com serifa".
    static let leituraSerif = Font.custom(Fonte.sourceSerif, size: 20, relativeTo: .title3)
    /// Versículo em destaque no card.
    static let citacao = Font.custom(Fonte.sourceSerif, size: 19, relativeTo: .body)

    // MARK: Caveat (anotações do Teo)

    /// "oi! eu sou o Teo", "bora!". Tamanho entre 20 e 34 conforme a tela.
    /// A Caveat inclina a última letra pra fora da caixa do texto e ela sai cortada ("tá?" vira "tá"):
    /// todo texto nela termina com um espaço fino, `\u{202F}`.
    static func teoManuscrito(_ tamanho: CGFloat = 24) -> Font {
        .custom(Fonte.caveat, size: tamanho, relativeTo: .title2)
    }
    /// "Teo" no balão.
    static let teoNome = Font.custom(Fonte.caveat, size: 21, relativeTo: .title3)
}

/// Nomes das fontes embarcadas (registradas no Info.plist).
enum Fonte {
    static let bricolageExtraBold = "BricolageGrotesque-ExtraBold"
    static let bricolageBold = "BricolageGrotesque-Bold"
    static let sourceSerif = "SourceSerif4-Regular"
    static let caveat = "Caveat-Bold"
}

#Preview("Tipografia e cores") {
    ScrollView {
        VStack(alignment: .leading, spacing: 12) {
            Text("LEITURA DE HOJE").font(.selo).tracking(0.7).foregroundStyle(.hojeTexto)
            Text("João 4").font(.tituloCard).foregroundStyle(.texto)
            Text("A mulher samaritana").font(.subtituloCapitulo).foregroundStyle(.texto)
            Text("“Quem beber da água que eu lhe der nunca terá sede.”").font(.citacao).foregroundStyle(.texto2)
            Text("oi! eu sou o Teo\u{202F}").font(.teoManuscrito(30)).foregroundStyle(.iaTexto)
            Text("Pare, pouse e leia.").font(.tituloOnboarding).foregroundStyle(.texto)
            Text("Ler agora · 5 min").font(.botao).foregroundStyle(.acaoTexto)
            HStack {
                ForEach([Color.freaks, .atos, .hope, .limaCard, .amareloCard, .iaSuperficie], id: \.self) { cor in
                    Circle().fill(cor).frame(width: 36, height: 36)
                        .overlay(Circle().stroke(.sobreposicaoForte))
                }
            }
        }
        .padding(16)
    }
    .background(.fundo)
}
