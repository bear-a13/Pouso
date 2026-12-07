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
        Image("teo-\(pose.rawValue)")
            .resizable()
            .scaledToFit()
            .frame(width: tamanho, height: tamanho)
            .accessibilityLabel("Teo, o pombo do Pouso")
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
