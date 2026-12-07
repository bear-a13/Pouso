import FamilyControls
import SwiftUI

/// O7 · Tudo pronto.
struct O7Pronto: View {
    let aoConcluir: () -> Void
    let aoRevisar: () -> Void
    @State private var ajustes = Ajustes.shared

    var body: some View {
        TelaOnboarding {
            Celebracao {
                Teo(pose: .celebrando, tamanho: 250)
            }
            .frame(width: 340, height: 326)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .topLeading) {
                Text("bora!")
                    .font(.teoManuscrito(34))
                    .foregroundStyle(.hojeTexto)
                    .padding(.top, 32)
                    .padding(.leading, 24)
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Tudo pronto, \(ajustes.nome)!")
                    .font(.tituloGrande)
                    .foregroundStyle(.texto)
                Text("\(quando) às \(ajustes.horarioTexto) eu te chamo pra João 1.")
                    .font(.corpo)
                    .foregroundStyle(.texto2)
            }

            HStack(spacing: 14) {
                CardConquista(rotulo: "Horário", icone: "calendar", numero: ajustes.horarioTexto,
                              unidade: ajustes.diasTexto, cor: .atos, miolo: .atosClaro, tinta: .atos7)
                CardConquista(rotulo: "Em pausa", icone: "lock.fill", numero: "\(totalDeApps)",
                              unidade: totalDeApps == 1 ? "app" : "apps", cor: .hope, miolo: .hopeClaro, tinta: .hope6)
                CardConquista(rotulo: "João", icone: "book.fill", numero: "21",
                              unidade: "capítulos", cor: .freaks, miolo: .freaksClaro, tinta: .freaks7)
            }
        } botoes: {
            Button(action: aoConcluir) {
                Label("Ir pro Hoje", systemImage: "arrow.right")
                    .font(.botaoBricolage)
            }
            .buttonStyle(.principal(altura: 62, raio: 22))
            Button(action: aoRevisar) {
                Label("Revisar escolhas", systemImage: "chevron.left")
                    .font(.botaoBricolage)
            }
            .buttonStyle(.secundario(altura: 62, raio: 22))
        }
        .navigationBarBackButtonHidden()
    }

    private var totalDeApps: Int {
        Pausa.selecao.applicationTokens.count + Pausa.selecao.categoryTokens.count
    }

    /// "Hoje", "Amanhã" ou "No seu próximo dia", conforme o horário e os dias escolhidos.
    private var quando: String {
        let calendario = Calendar.current
        let agora = Date.now
        let hoje = calendario.component(.weekday, from: agora)
        let horaAgora = (calendario.component(.hour, from: agora), calendario.component(.minute, from: agora))
        if ajustes.dias.contains(hoje), horaAgora < (ajustes.hora, ajustes.minuto) {
            return "Hoje"
        }
        let amanha = hoje % 7 + 1
        return ajustes.dias.contains(amanha) ? "Amanhã" : "No seu próximo dia"
    }
}

#Preview {
    NavigationStack { O7Pronto(aoConcluir: {}, aoRevisar: {}) }
}
