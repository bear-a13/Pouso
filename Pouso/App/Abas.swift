import SwiftUI

/// As 4 abas do Pouso (tab bar nativa do iOS 26). A aba ativa usa o AccentColor (acaoTexto).
struct Abas: View {
    var body: some View {
        TabView {
            Tab("Hoje", systemImage: "sun.max.fill") {
                ContentView() // provisório: a tela de teste do bloqueio até a Hoje chegar
            }
            Tab("Bíblia", systemImage: "book.fill") {
                EmConstrucao(nome: "Bíblia", icone: "book.fill")
            }
            Tab("Diário", systemImage: "calendar") {
                EmConstrucao(nome: "Diário", icone: "calendar")
            }
            Tab("Pombos", systemImage: "quote.bubble.fill") {
                EmConstrucao(nome: "Pombos", icone: "quote.bubble.fill")
            }
        }
    }
}

/// Placeholder das abas que ainda não existem.
private struct EmConstrucao: View {
    let nome: String
    let icone: String

    var body: some View {
        ContentUnavailableView(nome, systemImage: icone, description: Text("Em construção"))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.fundo)
    }
}

#Preview {
    Abas()
}
