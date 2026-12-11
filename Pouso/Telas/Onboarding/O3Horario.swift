import SwiftUI

/// O3 · Seu horário e dias.
struct O3Horario: View {
    let avancar: () -> Void
    @State private var ajustes = Ajustes.shared

    var body: some View {
        TelaOnboarding(passo: PassoOnboarding.horario.rawValue) {
            TituloOnboarding(titulo: "Que horas você quer pousar?")
            EditorDeHorario()
        } botoes: {
            Button("Continuar", action: avancar)
                .buttonStyle(.principal)
                .disabled(ajustes.dias.isEmpty)
        }
    }
}

/// Horário, sugestões e dias. Usado no O3 e no card de horário dos Ajustes (E3).
struct EditorDeHorario: View {
    @State private var ajustes = Ajustes.shared

    private let sugestoes: [(String, Int, Int)] = [
        ("Acordando", 7, 0), ("Almoço", 12, 30), ("Antes de dormir", 22, 0),
    ]
    private let letras = ["D", "S", "T", "Q", "Q", "S", "S"]
    private let nomesDosDias = ["domingo", "segunda", "terça", "quarta", "quinta", "sexta", "sábado"]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(spacing: 4) {
                DatePicker("Horário", selection: horario, in: limite, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                Text("seus apps ficam em pausa até você ler")
                    .font(.footnote)
                    .foregroundStyle(.texto2)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(.card, in: .rect(cornerRadius: 24))

            secao("Sugestões") {
                FluxoDeChips {
                    ForEach(sugestoes, id: \.0) { nome, hora, minuto in
                        Button {
                            ajustes.hora = hora
                            ajustes.minuto = minuto
                        } label: {
                            Chip(texto: "\(nome) · \(hora):\(String(format: "%02d", minuto))",
                                 selecionado: ajustes.hora == hora && ajustes.minuto == minuto)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            secao("Dias") {
                HStack {
                    ForEach(1...7, id: \.self) { dia in
                        let ativo = ajustes.dias.contains(dia)
                        Button {
                            if ativo { ajustes.dias.remove(dia) } else { ajustes.dias.insert(dia) }
                        } label: {
                            Text(letras[dia - 1])
                                .font(.callout.bold())
                                .foregroundStyle(ativo ? Color.base : .texto)
                                .frame(width: 44, height: 44)
                                .background(ativo ? Color.freaks : .card, in: .circle)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(nomesDosDias[dia - 1])
                        .accessibilityAddTraits(ativo ? .isSelected : [])
                        if dia < 7 { Spacer(minLength: 0) }
                    }
                }
                Text("Escolha os seus dias\u{202F}")
                    .font(.teoManuscrito(22))
                    .foregroundStyle(.texto2)
            }
        }
    }

    /// De 0:00 a 23:44: a pausa precisa de 15 minutos até o fim do dia.
    private var limite: ClosedRange<Date> {
        let ultimo = Pausa.ultimoMinutoDoDia
        let inicio = Calendar.current.date(from: DateComponents(hour: 0, minute: 0)) ?? .distantPast
        let fim = Calendar.current.date(from: DateComponents(hour: ultimo / 60, minute: ultimo % 60)) ?? .distantFuture
        return inicio...fim
    }

    /// Liga o DatePicker à hora e ao minuto dos Ajustes.
    private var horario: Binding<Date> {
        Binding(
            get: { Calendar.current.date(from: DateComponents(hour: ajustes.hora, minute: ajustes.minuto)) ?? .now },
            set: { data in
                let partes = Calendar.current.dateComponents([.hour, .minute], from: data)
                ajustes.hora = partes.hour ?? 7
                ajustes.minuto = partes.minute ?? 0
            }
        )
    }

    private func secao(_ titulo: String, @ViewBuilder conteudo: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(titulo)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.texto2)
            conteudo()
        }
    }
}

#Preview {
    NavigationStack { O3Horario {} }
}
