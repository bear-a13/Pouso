import SwiftUI

// Tela 3 · Bíblia — livros. Aba Bíblia: os 66 livros da Almeida, separados em Antigo e Novo Testamento.
// "Almeida ⌄" abre a versão (5c). A busca procura na Bíblia inteira; tocar num resultado abre a leitura.
// O marcador abre os versículos salvos (marcados com cor na leitura).
struct TelaBiblia: View {
    enum Testamento: String { case antigo, novo }

    @State private var testamento = Testamento.novo
    @State private var termo = ""
    @State private var mostrarVersao = false
    @State private var abrir: AberturaDaLeitura?
    @State private var navegacao = Navegacao.shared

    private var livros: [Livro] { Biblia.livros.filter { $0.testamento == testamento.rawValue } }
    private var buscando: Bool { termo.trimmingCharacters(in: .whitespaces).count >= 3 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    cabecalho
                    Picker("Testamento", selection: $testamento) {
                        Text("Antigo Testamento").tag(Testamento.antigo)
                        Text("Novo Testamento").tag(Testamento.novo)
                    }
                    .pickerStyle(.segmented)
                    .controlSize(.large)
                    busca
                    if buscando { resultados } else { listaDeLivros }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.immediately)
            .background(.fundo)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { codigo in
                TelaCapitulos(codigo: codigo) { abrir = $0 }
            }
            .navigationDestination(for: TelaSalvos.Destino.self) { _ in
                TelaSalvos { abrir = $0 }
            }
            .sheet(isPresented: $mostrarVersao) { VersaoBiblia() }
            .fullScreenCover(item: $abrir) { abertura in
                abertura.tela
            }
        }
        .onChange(of: navegacao.destino, initial: true, abrirVersiculoDoDia)
    }

    /// Tocou no versículo do dia ("versiculo:ISA.41"): abre o capítulo dele.
    private func abrirVersiculoDoDia() {
        guard let destino = navegacao.destino, destino.hasPrefix("versiculo:") else { return }
        navegacao.destino = nil
        let partes = destino.dropFirst("versiculo:".count).split(separator: ".")
        guard partes.count == 2, let capitulo = Int(partes[1]) else { return }
        abrir = .init(livro: String(partes[0]), capitulo: capitulo)
    }

    /// "Bíblia" + pill "Almeida ⌄".
    private var cabecalho: some View {
        // Com texto grande, a pill desce pra baixo do título.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) { tituloBiblia; versao }
            VStack(alignment: .leading, spacing: 10) { tituloBiblia; versao }
        }
    }

    private var tituloBiblia: some View {
        Text("Bíblia")
            .font(.tituloGrande)
            .foregroundStyle(.texto)
    }

    private var versao: some View {
        Button { mostrarVersao = true } label: {
            HStack(spacing: 6) {
                Text(Biblia.versao)
                    .font(.subheadline.weight(.semibold))
                Image(systemName: "chevron.down")
                    .font(.caption.weight(.bold))
            }
            .foregroundStyle(.texto)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(.card, in: .capsule)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Versão: \(Biblia.versao)")
    }

    /// "Pesquisar na Bíblia" + botão de salvos.
    private var busca: some View {
        HStack(spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.texto2)
                TextField("Pesquisar na Bíblia", text: $termo)
                    .foregroundStyle(.texto)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .submitLabel(.search)
                if !termo.isEmpty {
                    Button("Limpar", systemImage: "xmark.circle.fill") { termo = "" }
                        .labelStyle(.iconOnly)
                        .foregroundStyle(.texto2)
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 52)
            .background(.card, in: .rect(cornerRadius: 16))

            NavigationLink(value: TelaSalvos.Destino()) {
                Image(systemName: "bookmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.texto)
                    .frame(width: 52, height: 52)
                    .background(.card, in: .rect(cornerRadius: 16))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Salvos")
        }
    }

    private var listaDeLivros: some View {
        LazyVStack(spacing: 10) {
            ForEach(livros) { livro in
                NavigationLink(value: livro.codigo) {
                    CardLivro(nome: livro.nome, planoAtual: livro.codigo == Plano.livro)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var resultados: some View {
        let achados = Biblia.buscar(termo, limite: 50, umPorLivro: false, inicioDePalavra: true)
        // Quem digita "atos" ou "joão" quase sempre quer o livro: ele vem antes dos versículos.
        let procurado = Biblia.dobrar(termo.trimmingCharacters(in: .whitespaces))
        let livrosAchados = procurado.count < 3 ? [] : Biblia.livros.filter { Biblia.dobrar($0.nome).hasPrefix(procurado) }
        return LazyVStack(alignment: .leading, spacing: 10) {
            ForEach(livrosAchados) { livro in
                NavigationLink(value: livro.codigo) {
                    CardLivro(nome: livro.nome, planoAtual: livro.codigo == Plano.livro)
                }
                .buttonStyle(.plain)
            }
            if achados.isEmpty && livrosAchados.isEmpty {
                Text("Nada encontrado pra “\(termo)”.")
                    .font(.callout)
                    .foregroundStyle(.texto2)
                    .padding(.top, 8)
            }
            ForEach(achados, id: \.id) { achado in
                Button { abrir = .init(livro: achado.codigo, capitulo: achado.capitulo) } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(achado.nome) \(achado.capitulo).\(achado.versiculo)")
                            .font(.callout.weight(.bold))
                            .foregroundStyle(.texto)
                        Text(achado.texto)
                            .font(.subheadline)
                            .foregroundStyle(.texto2)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                    .background(.card, in: .rect(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Livro na lista da Bíblia. O do plano atual ganha contorno lima e "plano atual".
private struct CardLivro: View {
    let nome: String
    let planoAtual: Bool

    var body: some View {
        HStack {
            Text(nome)
                .font(.body.weight(.bold))
                .foregroundStyle(.texto)
            Spacer()
            if planoAtual {
                Text("plano atual")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.acaoTextoPequeno)
            }
        }
        .padding(.horizontal, 18)
        .frame(height: 56)
        .background(.card, in: .rect(cornerRadius: 16))
        .overlay {
            if planoAtual {
                RoundedRectangle(cornerRadius: 16).strokeBorder(.freaks, lineWidth: 1.5)
            }
        }
        .contentShape(.rect)
    }
}

/// Qual capítulo abrir na leitura. O capítulo do plano, antes da leitura do dia, abre o fluxo normal
/// (com "Terminei a leitura"); o resto abre a leitura livre.
struct AberturaDaLeitura: Identifiable {
    let livro: String
    let capitulo: Int
    var id: String { "\(livro).\(capitulo)" }

    @ViewBuilder
    var tela: some View {
        if livro == Plano.livro, !Pausa.leituraFeitaHoje, Plano.capitulosDeHoje.contains(capitulo) {
            TelaLeitura()
        } else {
            TelaLeitura(livro: livro, capitulosDoDia: [capitulo], livre: true)
        }
    }
}

extension Biblia.Achado {
    var id: String { "\(codigo).\(capitulo).\(versiculo)" }
}

#Preview {
    TelaBiblia()
}
