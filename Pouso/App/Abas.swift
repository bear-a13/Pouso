import SwiftUI

/// As 4 abas do Pouso (tab bar nativa do iOS 26). A aba ativa usa o AccentColor (acaoTexto).
struct Abas: View {
    enum Aba { case hoje, biblia, diario, pombos }
    @State private var aba = Aba.hoje
    @State private var navegacao = Navegacao.shared

    var body: some View {
        TabView(selection: $aba) {
            Tab("Hoje", systemImage: "sun.max.fill", value: .hoje) {
                NavigationStack { TelaHoje { aba = .diario } }
            }
            Tab("Bíblia", systemImage: "book.fill", value: .biblia) {
                EmConstrucao(nome: "Bíblia", icone: "book.fill")
            }
            Tab("Diário", systemImage: "calendar", value: .diario) {
                TelaDiario()
            }
            Tab("Pombos", systemImage: "quote.bubble.fill", value: .pombos) {
                TelaPombos()
            }
        }
        .onChange(of: navegacao.destino) {
            if navegacao.destino == "diario" { aba = .diario }
            if navegacao.destino == "leitura" { aba = .hoje }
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
