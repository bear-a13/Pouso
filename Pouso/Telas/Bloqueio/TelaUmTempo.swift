import SwiftUI

// Tela 1c: liberar os apps por um tempo. Versão funcional, o design entra depois.
struct TelaUmTempo: View {
    @State private var minutos = 15
    @State private var erro: String?

    var body: some View {
        VStack(spacing: 20) {
            Text("Precisa de um tempo?")
                .font(.title.bold())
            Text("A leitura continua te esperando. Seus apps ficam livres por um tempo e depois o Teo te chama de novo.")
                .multilineTextAlignment(.center)

            Picker("Tempo", selection: $minutos) {
                Text("15 minutos").tag(15)
                Text("30 minutos").tag(30)
                Text("1 hora").tag(60)
            }
            .pickerStyle(.segmented)

            Button("Liberar por \(rotulo)") { liberar() }
                .buttonStyle(.borderedProminent)
            Button("Ler agora") { Navegacao.shared.destino = "leitura" }

            if let erro {
                Text(erro).font(.footnote)
            }
        }
        .padding()
    }

    private var rotulo: String {
        minutos == 60 ? "1 hora" : "\(minutos) min"
    }

    private func liberar() {
        do {
            try Horario.darUmTempo(minutos: minutos)
            Navegacao.shared.destino = nil
        } catch {
            erro = "Não deu pra liberar: \(error.localizedDescription)"
        }
    }
}
