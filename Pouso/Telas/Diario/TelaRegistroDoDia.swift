import SwiftData
import SwiftUI

// Tela 9b: Registro do dia. O que foi lido, como, o que ficou, os versículos marcados e a nota do Teo.
struct TelaRegistroDoDia: View {
    let registro: RegistroDoDia

    @Environment(\.modelContext) private var contexto
    @Query(sort: \RegistroDoDia.data) private var registros: [RegistroDoDia]
    @State private var marcados: [VersiculoMarcado] = []
    @State private var compartilhando = false
    @State private var conversarComTeo = false

    private var guia: Guia? { Biblia.guia(registro.livro, registro.capitulo) }
    private var frase: String? { registro.oQueFicou.flatMap { $0.isEmpty ? nil : $0 } }
    private var foto: UIImage? { registro.foto.flatMap(UIImage.init(data:)) }
    private var sequencia: Int {
        Registros.sequencia(de: registros.filter { $0.data <= registro.data }, ate: registro.data)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(Diario.diaCompleto(registro.data))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.texto2)
                    Text("\(Biblia.livro(registro.livro)?.nome ?? "") \(registro.capitulo)")
                        .font(.tituloCapitulo)
                        .foregroundStyle(.texto)
                    if let titulo = guia?.tituloCurto {
                        Text(titulo).font(.body.weight(.medium)).foregroundStyle(.texto2)
                    }
                }

                etiquetas

                if frase != nil || foto != nil {
                    VStack(alignment: .leading, spacing: 10) {
                        RotuloSecao("O que ficou")
                        VStack(alignment: .leading, spacing: 4) {
                            if let frase {
                                Text("você escreveu").font(.teoManuscrito(20)).foregroundStyle(.texto2)
                                Text("“\(frase)”")
                                    .font(.saudacao)
                                    .foregroundStyle(.texto)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            if let foto {
                                Image(uiImage: foto)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(maxWidth: .infinity, maxHeight: 260)
                                    .clipShape(.rect(cornerRadius: 18))
                                    .padding(.top, frase == nil ? 0 : 10)
                                    .accessibilityLabel("Foto do que ficou")
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.card, in: .rect(cornerRadius: 24))
                    }
                }

                if !marcados.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        RotuloSecao(marcados.count == 1 ? "Versículo marcado" : "Versículos marcados")
                        ForEach(BlocoVersiculo.blocos(marcados), id: \.id) { bloco in
                            BlocoVersiculo(texto: bloco.texto, referencia: bloco.referencia, cor: bloco.cor)
                        }
                    }
                }

                if let nota = guia?.notaTeo {
                    TeoFala(texto: nota) { conversarComTeo = true }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(.fundo)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Compartilhar", systemImage: "square.and.arrow.up") { compartilhando = true }
                    .disabled(frase == nil)
            }
        }
        .sheet(isPresented: $compartilhando) {
            TelaCompartilhar(conteudo: Diario.conteudoDaFrase(registro, registros: registros))
        }
        .navigationDestination(isPresented: $conversarComTeo) {
            TelaConversa(livro: registro.livro, capitulo: registro.capitulo)
        }
        .onAppear { marcados = Registros.marcados(registro.livro, registro.capitulo, em: contexto) }
    }

    private var etiquetas: some View {
        HStack(spacing: 8) {
            etiqueta {
                Circle().fill(registro.modo == .bibliaFisica ? Color.hope : .freaks).frame(width: 8, height: 8)
                Text(registro.modo == .bibliaFisica ? "Bíblia física" : "No app")
            }
            if registro.duracaoSegundos > 0 {
                etiqueta { Text("\(max(registro.duracaoSegundos / 60, 1)) min") }
            }
            if sequencia > 0 {
                etiqueta { Text("\(sequencia)º dia seguido") }
            }
        }
    }

    private func etiqueta(@ViewBuilder _ conteudo: () -> some View) -> some View {
        HStack(spacing: 6, content: conteudo)
            .font(.footnote.weight(.medium))
            .foregroundStyle(.texto)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(.card, in: .capsule)
    }
}
