import FamilyControls
import Foundation
import WidgetKit

/// Calcula o resumo do dia pro widget (E7) e pede pro iOS redesenhar.
/// Chamado pela Hoje sempre que ela se atualiza: abrir o app, terminar a leitura, pedir um tempo.
enum ResumoWidget {
    private static let diasDaSemana = ["domingo", "segunda", "terça", "quarta", "quinta", "sexta", "sábado"]

    static func atualizar(registros: [RegistroDoDia], agora: Date = .now) {
        let calendario = Calendar.current
        let hoje = calendario.startOfDay(for: agora)
        let ajustes = Ajustes.shared
        func somar(_ dias: Int) -> Date { calendario.date(byAdding: .day, value: dias, to: hoje) ?? hoje }
        func ativo(_ data: Date) -> Bool { ajustes.dias.contains(calendario.component(.weekday, from: data)) }

        let feitos = Set(registros.filter { $0.status == .feito }.map(\.data))
        let ontem = somar(-1)
        // Mesma regra da Hoje: ontem era ativo, ficou sem leitura, e a pessoa já tinha começado antes.
        let recomeco = ativo(ontem) && !feitos.contains(ontem) && (registros.first.map { $0.data < ontem } ?? false)
        let capitulos = Plano.capitulosDeHoje
        let proximos = Plano.depois(de: capitulos)
        let seguinte = proximos.isEmpty ? capitulos : proximos

        let diaSeguinte = (1...7).map(somar).first(where: ativo) ?? somar(1)
        let quando = diaSeguinte == somar(1)
            ? "amanhã"
            : diasDaSemana[calendario.component(.weekday, from: diaSeguinte) - 1]

        let versiculo = VersiculoDoDia.doDia(hoje, recomecando: recomeco)
        let proximoVersiculo = VersiculoDoDia.doDia(diaSeguinte, recomecando: false)

        let selecao = Pausa.selecao
        let resumo = ResumoDoDia(
            dia: hoje,
            leitura: Plano.leitura(capitulos),
            titulo: Biblia.guia(Plano.livro, capitulos[0])?.tituloCurto ?? "",
            minutos: Plano.minutos(capitulos),
            feita: Pausa.leituraFeitaHoje,
            ativoHoje: ativo(hoje),
            proximaLeitura: Plano.leitura(seguinte),
            proximoTitulo: Biblia.guia(Plano.livro, seguinte[0])?.tituloCurto ?? "",
            proximosMinutos: Plano.minutos(seguinte),
            apps: selecao.applicationTokens.count + selecao.categoryTokens.count,
            sequencia: Registros.sequencia(de: registros, ate: agora),
            ultimos7: (-6...0).map { feitos.contains(somar($0)) },
            liberadosAte: "até \(quando), \(ajustes.horarioTexto)",
            umTempoAte: Pausa.umTempoAte,
            umTempoMinutos: Pausa.umTempoMinutos,
            nome: ajustes.nome,
            recomeco: recomeco,
            hora: ajustes.hora,
            minuto: ajustes.minuto,
            diasAtivos: ajustes.dias.sorted(),
            capitulo: capitulos[0],
            proximoCapitulo: seguinte[0],
            totalCapitulos: Plano.totalCapitulos,
            recorde: Registros.recorde(de: registros, ate: agora),
            voltaQuando: quando,
            versiculo: versiculo?.texto,
            versiculoReferencia: versiculo?.referencia,
            proximoVersiculo: proximoVersiculo?.texto,
            proximaReferencia: proximoVersiculo?.referencia
        )
        resumo.salvar()
        WidgetCenter.shared.reloadAllTimelines()
    }
}
