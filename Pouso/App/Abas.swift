import SwiftUI
import UIKit

/// As 4 abas do Pouso (tab bar nativa do iOS 26). A aba ativa usa o AccentColor (acaoTexto).
struct Abas: View {
    enum Aba { case hoje, biblia, diario, pombos }
    @State private var aba = Aba.hoje
    @State private var navegacao = Navegacao.shared

    @Environment(\.colorScheme) private var esquema

    var body: some View {
        TabView(selection: $aba) {
            Tab(value: .hoje) {
                NavigationStack { TelaHoje { aba = .diario } }
            } label: { Label { Text("Hoje") } icon: { icone("sun.max.fill", .hoje) } }
            Tab(value: .biblia) {
                TelaBiblia()
            } label: { Label { Text("Bíblia") } icon: { icone("book.fill", .biblia) } }
            Tab(value: .diario) {
                TelaDiario()
            } label: { Label { Text("Diário") } icon: { icone("calendar", .diario) } }
            Tab(value: .pombos) {
                TelaPombos()
            } label: { Label { Text("Pombos") } icon: { icone("quote.bubble.fill", .pombos) } }
        }
        .onChange(of: navegacao.destino, initial: true) {
            if navegacao.destino == "diario" { aba = .diario }
            if navegacao.destino == "leitura" || navegacao.destino == "tempo" { aba = .hoje }
            if navegacao.destino?.hasPrefix("versiculo:") == true { aba = .biblia }
            // Widget: só troca de aba.
            if navegacao.destino == "abaDiario" { aba = .diario; navegacao.destino = nil }
            if navegacao.destino == "abaHoje" { aba = .hoje; navegacao.destino = nil }
        }
    }

    /// No claro, só o símbolo da aba ativa ganha cor: freaks-4 (iconeLima). As outras ficam no padrão do sistema.
    /// No escuro fica tudo como o sistema desenha: lima na aba ativa, padrão nas outras.
    private func icone(_ nome: String, _ dela: Aba) -> Image {
        guard esquema == .light, aba == dela, let simbolo = UIImage(systemName: nome) else { return Image(systemName: nome) }
        let lima = UIColor(resource: .iconeLima).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        return Image(uiImage: simbolo.withTintColor(lima, renderingMode: .alwaysOriginal))
    }
}

#Preview {
    Abas()
}
