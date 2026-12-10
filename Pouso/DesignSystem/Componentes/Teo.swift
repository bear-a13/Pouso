import SwiftUI

/// O Teo, com as poses do Figma (página Componentes → Mascote).
/// Cores fixas: não muda no modo claro/escuro. Nunca usar sobre fundo lima.
struct Teo: View {
    enum Pose: String {
        case oi, lendo, curioso, explicando, celebrando, tranquilo
        /// O rosto quadrado (ícone do app, prévia de notificação).
        case icone
        /// Só o rosto (avatar da conversa, Pombos e E4).
        case rostoCurioso = "rosto-curioso"
        case rostoPensativo = "rosto-pensativo"
        case rostoNeutro = "rosto-neutro"
    }

    var pose: Pose = .oi
    var tamanho: CGFloat = 44

    var body: some View {
        Group {
            if preencheOCirculo {
                imagem
                    .scaledToFill()
                    .frame(width: tamanho, height: tamanho)
                    .clipped()
            } else {
                imagem
                    .scaledToFit()
                    .frame(width: tamanho, height: tamanho)
            }
        }
        .accessibilityLabel("Teo, o pombo do Pouso")
    }

    private var imagem: some View {
        Image("teo-\(pose.rawValue)").resizable()
    }

    /// Os rostos são recortes que devem preencher o círculo; as poses inteiras cabem sem corte.
    private var preencheOCirculo: Bool {
        switch pose {
        case .rostoCurioso, .rostoPensativo, .rostoNeutro:
            true
        default:
            false
        }
    }
}

/// Miniatura do Teo num círculo: o padrão das telas que mostram só o rosto.
struct MiniaturaTeo: View {
    var pose: Teo.Pose = .rostoCurioso
    var tamanho: CGFloat = 48
    var fundo: Color = .hopeClaro

    var body: some View {
        ZStack(alignment: .bottom) {
            Teo(pose: pose, tamanho: tamanho)
                .offset(y: 3)
        }
        .frame(width: tamanho, height: tamanho)
        .background(fundo)
        .clipShape(Circle())
    }
}

#Preview {
    HStack {
        Teo(pose: .oi, tamanho: 80)
        Teo(pose: .lendo, tamanho: 80)
        Teo(pose: .curioso, tamanho: 80)
        Teo(pose: .celebrando, tamanho: 80)
        Teo(pose: .icone, tamanho: 50).clipShape(.rect(cornerRadius: 12))
    }
    .padding()
    .background(.fundo)
}
