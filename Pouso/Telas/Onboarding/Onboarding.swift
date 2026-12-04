import SwiftUI

/// Os passos depois da O1, na ordem.
enum PassoOnboarding: Int, CaseIterable, Hashable {
    case nome = 1, leitura, horario, permissao, apps, lembrete, pronto
}

/// Primeiro acesso: O1 → Nome → O2 → O3 → O4 → O5 → O6 → O7.
struct Onboarding: View {
    @State private var caminho: [PassoOnboarding] = []
    @State private var ajustes = Ajustes.shared

    var body: some View {
        NavigationStack(path: $caminho) {
            O1BoasVindas { ir(.nome) }
                .navigationDestination(for: PassoOnboarding.self) { passo in
                    tela(passo)
                }
        }
    }

    @ViewBuilder private func tela(_ passo: PassoOnboarding) -> some View {
        switch passo {
        case .nome: ONome { ir(.leitura) }
        case .leitura: O2Leitura { ir(.horario) }
        case .horario: O3Horario { ir(.permissao) }
        case .permissao: O4Permissao { ir(.apps) }
        case .apps: O5Apps { ir(.lembrete) }
        case .lembrete: O6Lembrete { ir(.pronto) }
        case .pronto: O7Pronto(aoConcluir: concluir, aoRevisar: { caminho = [.nome] })
        }
    }

    private func ir(_ passo: PassoOnboarding) {
        caminho.append(passo)
    }

    /// Agenda a pausa (e o lembrete, se ligado) e entra no app.
    private func concluir() {
        try? Horario.agendar(hora: ajustes.hora, minuto: ajustes.minuto, dias: ajustes.dias)
        if ajustes.lembreteAtivo {
            Notificacoes.agendarLembrete(hora: ajustes.hora, minuto: ajustes.minuto, dias: ajustes.dias)
        }
        ajustes.onboardingConcluido = true
    }
}
