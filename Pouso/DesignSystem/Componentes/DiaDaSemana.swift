import SwiftUI

/// Um dia na linha da semana: letra em cima, número no círculo.
struct DiaDaSemana: View {
    enum Estado {
        case feito, hoje, futuro, semLeitura
        /// Hoje durante o "um tempo" (2c): contorno amarelo tracejado.
        case hojeLivre
    }

    let letra: String
    let numero: Int
    let estado: Estado

    var body: some View {
        VStack(spacing: 2) {
            Text(letra)
                .font(.caption2.weight(.semibold))
            Text("\(numero)")
                .font(.custom(Fonte.bricolageExtraBold, size: 18, relativeTo: .body))
        }
        .foregroundStyle(corDoNumero)
        .frame(maxWidth: .infinity, minHeight: 62)
        .background { fundo }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Dia \(numero), \(descricao)")
    }

    @ViewBuilder private var fundo: some View {
        let forma = RoundedRectangle(cornerRadius: 23)
        switch estado {
        // As bordas e a superfície de hoje só aparecem no claro; no escuro têm a cor do próprio fundo.
        case .feito: forma.fill(.freaks).strokeBorder(.diaFeitoBorda, lineWidth: 1.5)
        case .hoje: forma.fill(.hojeSuperficie).strokeBorder(.hojeTraco, lineWidth: 2)
        case .futuro: forma.fill(.card).strokeBorder(.linha, lineWidth: 1)
        case .semLeitura: forma.strokeBorder(.texto2, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
        case .hojeLivre: forma.fill(.hojeSuperficie).strokeBorder(.hojeTraco, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
        }
    }

    private var corDoNumero: Color {
        switch estado {
        case .feito: .base
        case .hoje, .hojeLivre: .hojeTexto
        case .futuro: .texto
        case .semLeitura: .texto2
        }
    }

    private var descricao: String {
        switch estado {
        case .feito: "leitura feita"
        case .hoje, .hojeLivre: "hoje"
        case .futuro: "ainda não chegou"
        case .semLeitura: "sem leitura"
        }
    }
}

#Preview {
    HStack(spacing: 6) {
        DiaDaSemana(letra: "D", numero: 29, estado: .feito)
        DiaDaSemana(letra: "S", numero: 30, estado: .semLeitura)
        DiaDaSemana(letra: "T", numero: 1, estado: .feito)
        DiaDaSemana(letra: "Q", numero: 2, estado: .hoje)
        DiaDaSemana(letra: "Q", numero: 3, estado: .futuro)
    }
    .padding(16)
    .background(.fundo)
}
