import SwiftUI

// E6: Próximo plano. Vem da E5; "Começar" agenda o plano e volta pro Hoje.
struct TelaProximoPlano: View {
    var aoComecar: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    /// O Teo sugere Marcos.
    @State private var escolhido = "MRK"

    /// Todos menos o plano que acabou de terminar.
    private var opcoes: [Plano.Opcao] { Plano.opcoes.filter { $0.livro != Plano.livro } }
    private var nomeEscolhido: String { Biblia.livro(escolhido)?.nome ?? "" }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            TituloOnboarding(titulo: "Qual o próximo plano?",
                             anotacao: opcoes.contains { $0.livro == "MRK" } ? "o Teo sugere Marcos: curtinho e cheio de ação" : nil)

            VStack(spacing: 12) {
                ForEach(opcoes) { opcao in
                    OpcaoSelecionavel(titulo: opcao.titulo, detalhe: opcao.resumo,
                                      selecionada: escolhido == opcao.livro) {
                        escolhido = opcao.livro
                    }
                }
            }
            .padding(.top, 18)

            Spacer(minLength: 24)

            Button("Começar \(nomeEscolhido)") {
                Plano.comecar(escolhido)
                aoComecar()
            }
            .buttonStyle(.principal)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .rolaSeNaoCouber()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.fundo)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Voltar", systemImage: "chevron.left") { dismiss() }
            }
        }
        .onAppear {
            if !opcoes.contains(where: { $0.livro == escolhido }), let primeira = opcoes.first {
                escolhido = primeira.livro
            }
        }
    }
}

#Preview {
    NavigationStack { TelaProximoPlano() }
}
