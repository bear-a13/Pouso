import PhotosUI
import SwiftData
import SwiftUI

// Tela 7: "O que ficou pra você hoje?". Opcional: frase e/ou uma foto.
// A foto segue o jeito do app Diário da Apple: um botão discreto abaixo do texto
// e, depois de escolhida, uma miniatura com "x" pra tirar.
struct TelaOQueFicou: View {
    let registro: RegistroDoDia
    /// Chamado ao salvar ou pular (provisório: volta pro Hoje até a tela 8 chegar).
    var aoContinuar: () -> Void = {}

    @Environment(\.modelContext) private var contexto
    @State private var frase = ""
    @State private var foto: UIImage?
    /// Versículos marcados na leitura deste capítulo.
    @State private var marcados: [VersiculoMarcado] = []
    @State private var escolherOrigem = false
    @State private var abrirCamera = false
    @State private var abrirGaleria = false
    @State private var itemDaGaleria: PhotosPickerItem?
    @FocusState private var escrevendo: Bool

    private var nomeLivro: String { Biblia.livro(registro.livro)?.nome ?? "" }

    /// Um exemplo do que escrever, pra não travar na página em branco.
    /// Gira pelo capítulo lido, pra variar de dia pra dia.
    private var exemploSugerido: String {
        // Nos Salmos Jesus não aparece.
        let exemplos = [
            "um versículo que te chamou atenção",
            registro.livro == "PSA" ? nil : "o que Jesus fez neste capítulo",
            "uma palavra pra levar pro seu dia",
        ].compactMap { $0 }
        return exemplos[abs(registro.capitulo) % exemplos.count]
    }
    private var temAlgo: Bool { !frase.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || foto != nil }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Chip(texto: registro.leitura, icone: "book.fill", corIcone: .acaoTexto)

                VStack(alignment: .leading, spacing: 12) {
                    Text("O que ficou pra você hoje?")
                        .font(.tituloOnboarding)
                    Text("Uma frase já vale.")
                        .font(.corpo)
                        .foregroundStyle(.texto2)
                }

                Text("ex.: \(exemploSugerido)")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.texto2)
                    .fixedSize(horizontal: false, vertical: true)

                campoDeTexto
                areaDaFoto
                ForEach(BlocoVersiculo.blocos(marcados), id: \.id) { bloco in
                    BlocoVersiculo(texto: bloco.texto, referencia: bloco.referencia, cor: bloco.cor)
                }
                .padding(.vertical, 4)

                HStack(spacing: 10) {
                    Teo(pose: .tranquilo, tamanho: 38)
                        .frame(width: 40, height: 40)
                        .background(.card, in: .circle)
                    Text("Teo: “Sem pressão, escreve do seu jeito.”")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.iaTextoPequeno)
                }
            }
            .foregroundStyle(.texto)
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) { rodape }
        .background(.fundo)
        .photosPicker(isPresented: $abrirGaleria, selection: $itemDaGaleria, matching: .images)
        .onChange(of: itemDaGaleria) { carregarDaGaleria() }
        .fullScreenCover(isPresented: $abrirCamera) {
            Camera { foto = $0 }.ignoresSafeArea()
        }
        .onAppear {
            frase = registro.oQueFicou ?? ""
            foto = registro.foto.flatMap(UIImage.init(data:))
            marcados = Registros.marcados(registro.livro, registro.capitulo, em: contexto)
        }
    }

    private var campoDeTexto: some View {
        TextEditor(text: $frase)
            .focused($escrevendo)
            .font(.corpo)
            .scrollContentBackground(.hidden)
            .tint(.acaoTexto)
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .frame(minHeight: 190, alignment: .topLeading)
            .background(.card, in: .rect(cornerRadius: 22))
            .overlay(alignment: .topLeading) {
                if frase.isEmpty {
                    Text("Escreve aqui…")
                        .font(.corpo)
                        .foregroundStyle(.texto2)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 16)
                        .allowsHitTesting(false)
                }
            }
    }

    @ViewBuilder
    private var areaDaFoto: some View {
        if let foto {
            Image(uiImage: foto)
                .resizable()
                .scaledToFill()
                .frame(width: 120, height: 150)
                .clipShape(.rect(cornerRadius: 18))
                .overlay(alignment: .topTrailing) {
                    Button("Tirar foto", systemImage: "xmark") { self.foto = nil }
                        .labelStyle(.iconOnly)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 28, height: 28)
                        .background(.black.opacity(0.55), in: .circle)
                        .padding(6)
                        .accessibilityLabel("Remover foto")
                }
                .accessibilityLabel("Foto do que ficou")
        } else {
            Button {
                escrevendo = false
                escolherOrigem = true
            } label: {
                Label("Adicionar foto", systemImage: "camera.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.texto)
                    .padding(.horizontal, 16)
                    .frame(height: 44)
                    .background(.card, in: .capsule)
            }
            // O menu sai do próprio botão.
            .confirmationDialog("Adicionar foto", isPresented: $escolherOrigem) {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button("Tirar foto") { abrirCamera = true }
                }
                Button("Escolher da galeria") { abrirGaleria = true }
            }
        }
    }

    private var rodape: some View {
        VStack(spacing: 12) {
            Button("Salvar e continuar") { salvar() }
                .buttonStyle(.principal)
                .disabled(!temAlgo)
            Button("Pular esse passo") { aoContinuar() }
                .font(.callout.weight(.semibold))
                .foregroundStyle(.texto2)
                .frame(minHeight: 48)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .background(.fundo)
    }

    private func carregarDaGaleria() {
        guard let item = itemDaGaleria else { return }
        Task {
            if let dados = try? await item.loadTransferable(type: Data.self), let imagem = UIImage(data: dados) {
                foto = imagem
            }
            itemDaGaleria = nil
        }
    }

    private func salvar() {
        let texto = frase.trimmingCharacters(in: .whitespacesAndNewlines)
        registro.oQueFicou = texto.isEmpty ? nil : texto
        registro.foto = foto.flatMap { Self.comprimir($0) }
        try? contexto.save()
        aoContinuar()
    }

    /// Reduz pra no máximo 1600 px e JPEG, pra não pesar no iPhone.
    private static func comprimir(_ imagem: UIImage) -> Data? {
        let maior = max(imagem.size.width, imagem.size.height)
        let escala = min(1, 1600 / maior)
        let tamanho = CGSize(width: imagem.size.width * escala, height: imagem.size.height * escala)
        let formato = UIGraphicsImageRendererFormat()
        formato.scale = 1
        let reduzida = UIGraphicsImageRenderer(size: tamanho, format: formato).image { _ in
            imagem.draw(in: CGRect(origin: .zero, size: tamanho))
        }
        return reduzida.jpegData(compressionQuality: 0.8)
    }
}

/// A câmera do iOS (o PhotosPicker só abre a galeria).
private struct Camera: UIViewControllerRepresentable {
    let aoTirar: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let controle = UIImagePickerController()
        controle.sourceType = .camera
        controle.delegate = context.coordinator
        return controle
    }

    func updateUIViewController(_ controle: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordenador { Coordenador(self) }

    final class Coordenador: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let pai: Camera
        init(_ pai: Camera) { self.pai = pai }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let imagem = info[.originalImage] as? UIImage { pai.aoTirar(imagem) }
            pai.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            pai.dismiss()
        }
    }
}

#Preview {
    let registro = RegistroDoDia(data: .now, livro: "JHN", capitulo: 4)
    return NavigationStack { TelaOQueFicou(registro: registro) }
        .modelContainer(for: RegistroDoDia.self, inMemory: true)
}
