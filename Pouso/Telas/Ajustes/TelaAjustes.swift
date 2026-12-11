import FamilyControls
import SwiftUI


struct TelaAjustes: View {
    @State private var ajustes = Ajustes.shared
    @State private var editarHorario = false
    @State private var escolherApps = false
    @State private var sobreOTeo = false
    @State private var selecao = Pausa.selecao
    @State private var permitirUmTempo = Pausa.permitirUmTempo
    @State private var semNotificacao = Pausa.semNotificacao
    @State private var tempoDeUsoOK = AuthorizationCenter.shared.authorizationStatus == .approved
    @Environment(\.scenePhase) private var fase

    private var totalApps: Int { selecao.applicationTokens.count + selecao.categoryTokens.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Ajustes")
                    .font(.tituloGrande)
                    .foregroundStyle(.texto)

                cardGrande(rotulo: "horário", valor: "\(ajustes.horarioComZero) · \(ajustes.diasTexto)",
                           fundo: .amareloCard, corRotulo: .atos9, corValor: .atos9) { editarHorario = true }
                    .accessibilityHint("Muda o horário e os dias")

                cardGrande(rotulo: "apps em pausa", valor: totalApps == 1 ? "1 app" : "\(totalApps) apps",
                           fundo: .freaks, corRotulo: .freaks8, corValor: .freaks9) { escolherApps = true }
                    .accessibilityHint("Escolhe os apps que ficam em pausa")

                opcoes
                sobre
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(.fundo)
        .toolbarVisibility(.visible, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .tabBar)
        .sheet(isPresented: $editarHorario, onDismiss: reagendar) { FolhaHorario() }
        .sheet(isPresented: $sobreOTeo) { FolhaSobreOTeo() }
        .familyActivityPicker(isPresented: $escolherApps, selection: $selecao)
        .onChange(of: selecao) {
            Pausa.selecao = selecao
            Pausa.atualizarSeAtiva()
        }
        .onChange(of: permitirUmTempo) { Pausa.permitirUmTempo = permitirUmTempo }
        .onChange(of: ajustes.lembreteAntes) { ligouLembreteAntes() }
        .onChange(of: ajustes.capitulosPorDia) { Notificacoes.reagendar() }
        .onChange(of: ajustes.versiculoDoDia) { ligouVersiculo() }
        .onAppear(perform: checarPermissoes)
        .onChange(of: fase) { if fase == .active { checarPermissoes() } }
        .onReceive(AuthorizationCenter.shared.$authorizationStatus) { tempoDeUsoOK = $0 == .approved }
    }

    // MARK: - Partes

    /// Card colorido "horário / 07:00 · todo dia" com a seta.
    private func cardGrande(rotulo: String, valor: String, fundo: Color, corRotulo: Color, corValor: Color,
                            acao: @escaping () -> Void) -> some View {
        Button(action: acao) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(rotulo)
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(corRotulo)
                    Text(valor)
                        .font(.valorAjuste)
                        .foregroundStyle(corValor)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                seta(fundo: .sobreCor)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(fundo, in: .rect(cornerRadius: 26))
        }
        .buttonStyle(.plain)
    }

    private var opcoes: some View {
        VStack(spacing: 0) {
            linha("Capítulos por dia") {
                HStack(spacing: 10) {
                    botaoPasso("minus", rotulo: "Menos um capítulo", ativo: ajustes.capitulosPorDia > 1) {
                        ajustes.capitulosPorDia -= 1
                    }
                    Text("\(ajustes.capitulosPorDia)")
                        .font(.numeroAjuste)
                        .foregroundStyle(.acaoTexto)
                        .contentTransition(.numericText())
                    botaoPasso("plus", rotulo: "Mais um capítulo", ativo: ajustes.capitulosPorDia < 3) {
                        ajustes.capitulosPorDia += 1
                    }
                }
                .animation(.snappy, value: ajustes.capitulosPorDia)
                .accessibilityElement(children: .contain)
            }
            divisoria
            linha("Permitir pedir um tempo") {
                Toggle("Permitir pedir um tempo", isOn: $permitirUmTempo).labelsHidden()
            }
            divisoria
            linha("Lembrete 10 min antes") {
                Toggle("Lembrete 10 min antes", isOn: $ajustes.lembreteAntes).labelsHidden()
            }
            divisoria
            linha("Versículo do dia") {
                Toggle("Versículo do dia", isOn: $ajustes.versiculoDoDia).labelsHidden()
            }
            divisoria
            Button {
                Task {
                    await Notificacoes.abrirAjustes()
                    semNotificacao = await Notificacoes.conferirPermissao()
                }
            } label: {
                linha("Notificações") {
                    HStack(spacing: 6) {
                        Text(semNotificacao ? "Desligadas" : "Ligadas")
                            .font(.callout)
                            .foregroundStyle(.texto2)
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.texto2)
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Notificações, \(semNotificacao ? "desligadas" : "ligadas"). Abre os Ajustes do iPhone.")
            divisoria
            Button { Task { await TempoDeUso.pedir() } } label: {
                linha("Tempo de Uso") {
                    HStack(spacing: 6) {
                        Text(tempoDeUsoOK ? "Autorizado" : "Não autorizado")
                            .font(.callout)
                            .foregroundStyle(.texto2)
                        if !tempoDeUsoOK {
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.texto2)
                        }
                    }
                }
            }
            .buttonStyle(.plain)
            // Autorizado não tem o que fazer: sem toque e sem seta, mas sem ficar apagado.
            .allowsHitTesting(!tempoDeUsoOK)
            .accessibilityLabel(tempoDeUsoOK ? "Tempo de Uso, autorizado." : "Tempo de Uso, não autorizado. Toca pra permitir.")
        }
        .tint(.freaks)
        .padding(.horizontal, 20)
        .padding(.vertical, 6)
        .background(.card, in: .rect(cornerRadius: 26))
    }

    private func linha(_ titulo: String, @ViewBuilder controle: () -> some View) -> some View {
        HStack(spacing: 10) {
            Text(titulo)
                .font(.callout.weight(.medium))
                .foregroundStyle(.texto)
                .frame(maxWidth: .infinity, alignment: .leading)
            controle()
        }
        // Respiro em cima e embaixo pra o texto grande (2 linhas) não encostar na divisória.
        .padding(.vertical, 8)
        .frame(minHeight: 60)
    }

    private var divisoria: some View {
        Rectangle().fill(.texto2).frame(height: 1)
    }

    private func botaoPasso(_ simbolo: String, rotulo: String, ativo: Bool, acao: @escaping () -> Void) -> some View {
        BotaoRedondo(simbolo: simbolo, rotulo: rotulo, acao: acao)
            .disabled(!ativo)
            .opacity(ativo ? 1 : 0.4)
    }

    private var sobre: some View {
        Button { sobreOTeo = true } label: {
            HStack(spacing: 12) {
                MiniaturaTeo(pose: .rostoCurioso, tamanho: 48, fundo: .fundo)
                VStack(alignment: .leading, spacing: 0) {
                    Text("sobre o Teo\u{202F}")
                        .font(.teoManuscrito(22))
                        .foregroundStyle(.iaCardTexto)
                    Text("IA no seu iPhone. Cita a referência e não substitui sua liderança.")
                        .font(.subheadline.weight(.medium))
                        .lineSpacing(2)
                        .foregroundStyle(.texto)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                seta(fundo: .fundo)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(.iaCard, in: .rect(cornerRadius: 26))
        }
        .buttonStyle(.plain)
    }

    private func seta(fundo: Color) -> some View {
        Image(systemName: "arrow.right")
            .font(.body.weight(.bold))
            .foregroundStyle(.texto)
            .frame(width: 40, height: 40)
            .background(fundo, in: .circle)
            .accessibilityHidden(true)
    }

    /// Confere as notificações ao abrir e ao voltar dos Ajustes do iPhone. O Tempo de Uso vem pelo `onReceive`.
    private func checarPermissoes() {
        Task { semNotificacao = await Notificacoes.conferirPermissao() }
    }

    private func reagendar() {
        try? Horario.trocar(hora: ajustes.hora, minuto: ajustes.minuto, dias: ajustes.dias)
        Notificacoes.reagendar()
    }

    /// Quem disse "Agora não" no onboarding liga o lembrete por aqui. Sem permissão, o botão volta a desligar.
    private func ligouLembreteAntes() {
        guard ajustes.lembreteAntes else { return Notificacoes.reagendar() }
        Task {
            if await Notificacoes.pedirPermissao() { ajustes.lembreteAtivo = true } else { ajustes.lembreteAntes = false }
            Notificacoes.reagendar()
        }
    }

    private func ligouVersiculo() {
        guard ajustes.versiculoDoDia else { return Notificacoes.reagendar() }
        Task {
            if await !Notificacoes.pedirPermissao() { ajustes.versiculoDoDia = false }
            Notificacoes.reagendar()
        }
    }
}

/// O editor do O3 numa folha.
private struct FolhaHorario: View {
    @Environment(\.dismiss) private var dismiss
    @State private var ajustes = Ajustes.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                EditorDeHorario()
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
            }
            .background(.fundo)
            .navigationTitle("Horário")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK", systemImage: "checkmark") { dismiss() }
                        .disabled(ajustes.dias.isEmpty)
                }
            }
        }
        // Sem nenhum dia, a pausa nunca começaria.
        .interactiveDismissDisabled(ajustes.dias.isEmpty)
    }
}

/// "Sobre o Teo": explicação curta do que ele é e do que não é.
private struct FolhaSobreOTeo: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    MiniaturaTeo(pose: .rostoNeutro, tamanho: 64, fundo: .iaSuperficie)
                    Text("O Teo é uma IA que roda no seu iPhone, com o Apple Intelligence. O que você pergunta não sai do aparelho, e a conversa não fica guardada.")
                    Text("Ele te ajuda a entender a leitura e mostra a referência quando usa um versículo.")
                    Text("Ele pode errar. Não fala por Deus nem substitui sua igreja: pra dúvida maior, conversa com a sua liderança.")
                }
                .font(.callout)
                .lineSpacing(3)
                .foregroundStyle(.texto)
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .background(.iaSuperficie)
            .navigationTitle("Sobre o Teo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fechar", systemImage: "xmark") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    NavigationStack { TelaAjustes() }
}
