import SwiftUI

// Tela 4 · Bíblia — capítulos. Grade de 5 colunas: no livro do plano, os lidos ficam em lima
// e o de hoje com contorno amarelo. Tocar abre a leitura (5) no capítulo.
struct TelaCapitulos: View {
    let codigo: String
    var aoEscolher: (AberturaDaLeitura) -> Void = { _ in }

    private var livro: Livro? { Biblia.livro(codigo) }
    private var total: Int { livro?.capitulos.count ?? 0 }
    private var doPlano: Bool { codigo == Plano.livro }
    private var lidos: Set<Int> { doPlano ? Plano.lidos : [] }
    private var atual: Int? { doPlano ? Plano.capituloDeHoje : nil }

    private let colunas = Array(repeating: GridItem(.flexible(), spacing: 10), count: 5)

    var body: some View {
        ScrollView {
            LazyVGrid(columns: colunas, spacing: 10) {
                ForEach(1...max(total, 1), id: \.self) { numero in
                    Button { aoEscolher(.init(livro: codigo, capitulo: numero)) } label: {
                        celula(numero)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Capítulo \(numero)\(lidos.contains(numero) ? ", lido" : numero == atual ? ", de hoje" : "")")
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(.fundo)
        .navigationTitle(livro?.nome ?? "")
        .navigationSubtitle(total == 1 ? "1 capítulo" : "\(total) capítulos")
        .navigationBarTitleDisplayMode(.large)
    }

    private func celula(_ numero: Int) -> some View {
        let lido = lidos.contains(numero)
        let deHoje = numero == atual && !lido
        return Text("\(numero)")
            .font(.botaoBricolage)
            .foregroundStyle(lido ? .base : deHoje ? .hojeTexto : .texto)
            .frame(maxWidth: .infinity)
            .frame(height: 62)
            .background(lido ? .freaks : deHoje ? .clear : .card, in: .rect(cornerRadius: 18))
            .overlay {
                if deHoje {
                    RoundedRectangle(cornerRadius: 18).strokeBorder(.atos, lineWidth: 2)
                }
            }
            .contentShape(.rect)
    }
}

#Preview {
    NavigationStack { TelaCapitulos(codigo: "JHN") }
}
