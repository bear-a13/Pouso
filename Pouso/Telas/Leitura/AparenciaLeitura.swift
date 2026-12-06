import SwiftUI

// Tela 5b: aparência da leitura (sheet). Muda na hora, a leitura atrás acompanha.
struct AparenciaLeitura: View {
    @State private var ajustes = Ajustes.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            CabecalhoSheet(titulo: "Aparência")

            VStack(alignment: .leading, spacing: 10) {
                RotuloSecao("Tamanho do texto")
                tamanho
            }
            VStack(alignment: .leading, spacing: 10) {
                RotuloSecao("Fonte")
                fonte
            }
            VStack(alignment: .leading, spacing: 10) {
                RotuloSecao("Fundo")
                fundos
            }

            VStack(spacing: 0) {
                Toggle("Números dos versículos", isOn: $ajustes.mostrarNumeros)
                    .padding(.vertical, 12)
                Rectangle().fill(.sobreposicao).frame(height: 1).padding(.horizontal, -16)
                Toggle(isOn: $ajustes.teoNaLeitura) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Teo durante a leitura")
                        Text("mostra o “Ficou com dúvida?”")
                            .font(.footnote)
                            .foregroundStyle(.texto2)
                    }
                }
                .padding(.vertical, 12)
            }
            .font(.callout.weight(.medium))
            .tint(.freaks)
            .padding(.horizontal, 16)
            .background(.fundo, in: .rect(cornerRadius: 20))
        }
        .foregroundStyle(.texto)
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(567), .large])
        .presentationBackground(.card)
    }

    /// 5 passos, de "A" pequeno a "A" grande.
    private var tamanho: some View {
        HStack(spacing: 16) {
            Text("A").font(.subheadline.weight(.semibold)).foregroundStyle(.texto2)
            ForEach(0..<5) { passo in
                Button {
                    ajustes.tamanhoTexto = passo
                } label: {
                    Circle()
                        .fill(passo == ajustes.tamanhoTexto ? Color.freaks : Color.texto2)
                        .frame(width: passo == ajustes.tamanhoTexto ? 22 : 8)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Tamanho \(passo + 1) de 5")
            }
            Text("A").font(.title2.weight(.semibold))
        }
        .padding(.horizontal, 18)
        .background(.fundo, in: .capsule)
        .animation(.snappy, value: ajustes.tamanhoTexto)
    }

    private var fonte: some View {
        HStack(spacing: 4) {
            opcaoFonte("Sem serifa", serifa: false, fonte: .callout.weight(.semibold))
            opcaoFonte("Com serifa", serifa: true, fonte: .custom(Fonte.sourceSerif, size: 16, relativeTo: .callout))
        }
        .padding(4)
        .background(.fundo, in: .rect(cornerRadius: 16))
    }

    private func opcaoFonte(_ titulo: String, serifa: Bool, fonte: Font) -> some View {
        let ativo = ajustes.serifa == serifa
        return Button {
            ajustes.serifa = serifa
        } label: {
            Text(titulo)
                .font(fonte)
                .foregroundStyle(ativo ? Color.base : Color.texto)
                .frame(maxWidth: .infinity, minHeight: 42)
                .background(ativo ? Color.freaks : .clear, in: .rect(cornerRadius: 12))
        }
    }

    private var fundos: some View {
        HStack(spacing: 24) {
            opcaoFundo("Escuro", .escuro, cor: Color(red: 0x1F / 255, green: 0x1B / 255, blue: 0x2E / 255))
            opcaoFundo("Sépia", .sepia, cor: Color(red: 0xFF / 255, green: 0xF4 / 255, blue: 0xC7 / 255))
            opcaoFundo("Claro", .claro, cor: Color(red: 0xFB / 255, green: 0xFB / 255, blue: 0xFB / 255))
        }
    }

    /// Tocar no fundo já escolhido volta pro padrão (segue o sistema).
    private func opcaoFundo(_ nome: String, _ fundo: Ajustes.FundoLeitura, cor: Color) -> some View {
        let ativo = ajustes.fundoLeitura == fundo
        return Button {
            ajustes.fundoLeitura = ativo ? .sistema : fundo
        } label: {
            VStack(spacing: 8) {
                Circle()
                    .fill(cor)
                    .frame(width: 56, height: 56)
                    .overlay {
                        if ativo { Circle().strokeBorder(.freaks, lineWidth: 3) }
                    }
                Text(nome)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(ativo ? Color.texto : Color.texto2)
            }
        }
    }
}

/// Título da sheet + botão de fechar (usado na 5b e na 5c).
struct CabecalhoSheet: View {
    let titulo: String
    var subtitulo: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(titulo).font(.saudacao)
                if let subtitulo {
                    Text(subtitulo)
                        .font(.subheadline)
                        .foregroundStyle(.texto2)
                }
            }
            Spacer(minLength: 0)
            Button("Fechar", systemImage: "xmark") { dismiss() }
                .labelStyle(.iconOnly)
                .font(.footnote.weight(.bold))
                .foregroundStyle(.texto)
                .frame(width: 32, height: 32)
                .background(.fundo, in: .circle)
        }
    }
}

/// "TAMANHO DO TEXTO", "FONTE", "FUNDO".
struct RotuloSecao: View {
    let texto: String
    init(_ texto: String) { self.texto = texto }

    var body: some View {
        Text(texto)
            .font(.secao)
            .tracking(0.8)
            .textCase(.uppercase)
            .foregroundStyle(.texto2)
    }
}

#Preview {
    Color.fundo.sheet(isPresented: .constant(true)) { AparenciaLeitura() }
}
