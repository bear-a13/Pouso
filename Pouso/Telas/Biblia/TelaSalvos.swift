import SwiftData
import SwiftUI

// Salvos: os versículos marcados com cor na leitura, na ordem da Bíblia e separados por livro.
// Abre pelo marcador da aba Bíblia. Tocar abre o capítulo; tirar a cor na leitura tira daqui.
struct TelaSalvos: View {
    /// Valor da navegação da aba Bíblia.
    struct Destino: Hashable {}

    var aoEscolher: (AberturaDaLeitura) -> Void = { _ in }

    @Query private var marcados: [VersiculoMarcado]

    private struct Salvo: Identifiable {
        let id: String
        let capitulo: Int
        /// "4.14" ou "4.14–15" (seguidos e da mesma cor viram um só).
        let numero: String
        let referencia: String
        let texto: String
        let cor: Color
    }

    var body: some View {
        let porLivro = Dictionary(grouping: marcados, by: \.livro)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                if marcados.isEmpty { vazio }
                ForEach(Biblia.livros.filter { porLivro[$0.codigo] != nil }) { livro in
                    Text(livro.nome)
                        .font(.saudacao)
                        .foregroundStyle(.texto)
                        .padding(.top, 8)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(salvos(porLivro[livro.codigo] ?? [], de: livro)) { salvo in
                        Button { aoEscolher(.init(livro: livro.codigo, capitulo: salvo.capitulo)) } label: { card(salvo) }
                            .buttonStyle(.plain)
                            .accessibilityLabel("\(salvo.referencia). \(salvo.texto)")
                            .accessibilityHint("Abre o capítulo")
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(.fundo)
        .navigationTitle("Salvos")
        .navigationBarTitleDisplayMode(.large)
    }

    private var vazio: some View {
        Text("Nada salvo ainda. Na leitura, toque num versículo e escolha uma cor.")
            .font(.callout)
            .foregroundStyle(.texto2)
            .padding(.top, 8)
    }

    /// O mesmo card dos resultados da busca, com a barra da cor marcada.
    private func card(_ salvo: Salvo) -> some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 2)
                .fill(salvo.cor)
                .frame(width: 3)
            VStack(alignment: .leading, spacing: 4) {
                Text(salvo.numero)
                    .font(.callout.weight(.bold))
                    .foregroundStyle(.texto)
                if !salvo.texto.isEmpty {
                    Text(salvo.texto)
                        .font(.subheadline)
                        .foregroundStyle(.texto2)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(.card, in: .rect(cornerRadius: 16))
        .contentShape(.rect)
    }

    private func salvos(_ doLivro: [VersiculoMarcado], de livro: Livro) -> [Salvo] {
        Dictionary(grouping: doLivro, by: \.capitulo).sorted { $0.key < $1.key }.flatMap { capitulo, marcas in
            BlocoVersiculo.blocos(marcas).map { bloco in
                let referencia = Biblia.referencia(livro.codigo, capitulo, versiculos: bloco.versiculos)
                return Salvo(id: "\(livro.codigo).\(capitulo).\(bloco.id)", capitulo: capitulo,
                             numero: String(referencia.dropFirst(livro.nome.count + 1)), referencia: referencia,
                             texto: bloco.texto, cor: bloco.cor)
            }
        }
    }
}

#Preview {
    NavigationStack { TelaSalvos() }
        .modelContainer(for: VersiculoMarcado.self, inMemory: true)
}
