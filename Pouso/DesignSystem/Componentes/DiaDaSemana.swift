import SwiftUI

/// Um dia na linha da semana: letra em cima, número no círculo.
struct DiaDaSemana: View {
    enum Estado {
        case feito, hoje, futuro, semLeitura
    }

    let letra: String
    let numero: Int
    let estado: Estado

    var body: some View {
        VStack(spacing: 6) {
            Text(letra)
                .font(.legenda)
                .foregroundStyle(.texto2)
            Text("\(numero)")
                .font(.numeroCalendario)
                .foregroundStyle(corDoNumero)
                .frame(width: 40, height: 40)
                .background { fundo }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Dia \(numero), \(descricao)")
    }

    @ViewBuilder private var fundo: some View {
        switch estado {
        case .feito: Circle().fill(.freaks)
        case .hoje: Circle().strokeBorder(.atos, lineWidth: 2)
        case .futuro: Circle().fill(.card)
        case .semLeitura: Circle().strokeBorder(.texto2, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
        }
    }

    private var corDoNumero: Color {
        switch estado {
        case .feito: .base
        case .hoje: .hojeTexto
        case .futuro: .texto
        case .semLeitura: .texto2
        }
    }

    private var descricao: String {
        switch estado {
        case .feito: "leitura feita"
        case .hoje: "hoje"
        case .futuro: "ainda não chegou"
        case .semLeitura: "sem leitura"
        }
    }
}

#Preview {
    HStack {
        DiaDaSemana(letra: "D", numero: 29, estado: .feito)
        DiaDaSemana(letra: "S", numero: 30, estado: .semLeitura)
        DiaDaSemana(letra: "T", numero: 1, estado: .feito)
        DiaDaSemana(letra: "Q", numero: 2, estado: .hoje)
        DiaDaSemana(letra: "Q", numero: 3, estado: .futuro)
    }
    .padding(16)
    .background(.fundo)
}
