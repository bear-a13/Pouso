import SwiftUI

/// Moldura comum das telas do onboarding: barra de progresso, conteúdo rolável e botões embaixo.
struct TelaOnboarding<Conteudo: View, Botoes: View>: View {
    /// Passo atual (1 a 7). nil = sem barra (O1).
    var passo: Int?
    /// Espaço entre os blocos do conteúdo (14 no Figma; 24 na O1).
    var espaco: CGFloat = 14
    @ViewBuilder var conteudo: Conteudo
    @ViewBuilder var botoes: Botoes

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: espaco) {
                    conteudo
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)

            VStack(spacing: 12) {
                botoes
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .background(.fundo)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let passo {
                ToolbarItem(placement: .principal) {
                    BarraProgresso(passo: passo, total: PassoOnboarding.lembrete.rawValue)
                }
            }
        }
    }
}

/// Segmentos: preenchidos em lima, vazios em card. Vai do Nome ao O6 (a O7 não tem barra).
struct BarraProgresso: View {
    let passo: Int
    let total: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...total, id: \.self) { indice in
                Capsule()
                    .fill(indice <= passo ? Color.freaks : .card)
                    .frame(height: 6)
            }
        }
        .frame(width: 300)
        .accessibilityElement()
        .accessibilityLabel("Passo \(passo) de \(total)")
    }
}

/// Título grande do onboarding + anotação manuscrita do Teo (opcional).
struct TituloOnboarding: View {
    let titulo: String
    var anotacao: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(titulo)
                .font(.tituloOnboarding)
                .foregroundStyle(.texto)
                .fixedSize(horizontal: false, vertical: true)
            if let anotacao {
                Text(anotacao + "\u{202F}")
                    .font(.teoManuscrito(24))
                    .foregroundStyle(.texto2)
            }
        }
    }
}
