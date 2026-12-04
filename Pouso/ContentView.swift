import FamilyControls
import SwiftUI

// Tela de teste, sem design. Só pra ver o bloqueio funcionando.
struct ContentView: View {
    @State private var autorizado = AuthorizationCenter.shared.authorizationStatus == .approved
    @State private var mostrarPicker = false
    @State private var selecao = Pausa.selecao
    @State private var horario = Date.now
    @State private var aviso = ""

    var body: some View {
        VStack(spacing: 16) {
            if !autorizado {
                Button("Permitir acesso") {
                    Task {
                        try? await AuthorizationCenter.shared.requestAuthorization(for: .individual)
                        autorizado = AuthorizationCenter.shared.authorizationStatus == .approved
                    }
                }
            } else {
                Text("\(selecao.applicationTokens.count) apps · \(selecao.categoryTokens.count) categorias")
                Button("Escolher apps") { mostrarPicker = true }

                DatePicker("Horário", selection: $horario, displayedComponents: .hourAndMinute)
                Button("Agendar pouso") { agendar() }
                Text(aviso).font(.footnote)

                Button("Terminei a leitura") { Pausa.terminarLeitura() }
            }
        }
        .padding()
        .buttonStyle(.borderedProminent)
        .familyActivityPicker(isPresented: $mostrarPicker, selection: $selecao)
        .onChange(of: selecao) { Pausa.selecao = selecao }
    }

    private func agendar() {
        let partes = Calendar.current.dateComponents([.hour, .minute], from: horario)
        do {
            try Horario.agendar(hora: partes.hour ?? 7, minuto: partes.minute ?? 0)
            aviso = "Agendado pras \(horario.formatted(date: .omitted, time: .shortened)), todo dia."
        } catch {
            aviso = "Erro: \(error.localizedDescription)"
        }
    }
}

#Preview {
    ContentView()
}
