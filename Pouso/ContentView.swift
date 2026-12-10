import FamilyControls
import SwiftUI
import UserNotifications

// Tela de teste, sem design. Abre com toque longo no Teo de Ajustes > sobre o Teo (só em build de desenvolvimento).
struct ContentView: View {
    @State private var autorizado = AuthorizationCenter.shared.authorizationStatus == .approved
    @State private var mostrarPicker = false
    @State private var selecao = Pausa.selecao
    @State private var horario = Date.now
    @State private var aviso = ""
    @State private var mostrarGaleria = false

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
                Button("Permitir notificações") { pedirNotificacoes() }

                DatePicker("Horário", selection: $horario, displayedComponents: .hourAndMinute)
                Button("Agendar pouso") { agendar() }
                Text(aviso).font(.footnote)

                // Só pra teste. Saem quando a tela Hoje chegar.
                HStack {
                    Button("Pausar agora") {
                        Pausa.ligar()
                        aviso = "Pausa ligada."
                    }
                    Button("Zerar o dia") {
                        Pausa.zerarDia()
                        aviso = "Dia zerado: a pausa volta a valer hoje."
                    }
                    Button("Refazer onboarding") {
                        Ajustes.shared.onboardingConcluido = false
                    }
                }
                .buttonStyle(.bordered)
            }

            #if DEBUG
            Button("Galeria do widget") { mostrarGaleria = true }
                .buttonStyle(.bordered)
            #endif
        }
        .padding()
        .buttonStyle(.borderedProminent)
        .familyActivityPicker(isPresented: $mostrarPicker, selection: $selecao)
        .onChange(of: selecao) { Pausa.selecao = selecao }
        #if DEBUG
        .sheet(isPresented: $mostrarGaleria) { GaleriaDoWidget() }
        #endif
    }

    private func pedirNotificacoes() {
        Task {
            let ok = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
            aviso = ok == true ? "Notificações liberadas." : "Notificações negadas. Libere em Ajustes."
        }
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
