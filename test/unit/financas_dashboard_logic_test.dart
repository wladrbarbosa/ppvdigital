import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/financas_dashboard_logic.dart';
import 'package:ppvdigital/design_system/app_colors.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/categoria_transacao_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/contato_model.dart';
import 'package:ppvdigital/models/divisao_transacao_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/models/transacao_recorrencia_model.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  const activeUserId = 'user-1';
  final selfContato = ContatoModel(
    id: 'c-self',
    ownerId: activeUserId,
    nome: 'Wladimir (Eu)',
    userId: activeUserId,
  );
  final friendContato = ContatoModel(
    id: 'c-ana',
    ownerId: activeUserId,
    nome: 'Ana',
  );
  final friendB = ContatoModel(
    id: 'c-bruno',
    ownerId: activeUserId,
    nome: 'Bruno',
  );
  final contatos = [selfContato, friendContato, friendB];

  final contaNu = ContaModel(
    id: 'acc-1',
    name: 'Nubank',
    userId: activeUserId,
    saldoAtual: 1000.0,
  );
  final contaItau = ContaModel(
    id: 'acc-2',
    name: 'Itaú',
    userId: activeUserId,
    saldoAtual: 500.0,
  );

  final catAlimentacao = CategoriaTransacaoModel(
    id: 'cat-food',
    userId: activeUserId,
    name: 'Alimentação',
    icone: 'restaurant',
    cor: AppColors.pastelError,
  );
  final catMoradia = CategoriaTransacaoModel(
    id: 'cat-home',
    userId: activeUserId,
    name: 'Moradia',
    icone: 'home',
  );

  group('FinancasDashboardLogic - helpers & classification', () {
    test('classifyNatureza distingue fixo, parcelado e variavel corretamente', () {
      // Fixo indeterminado (totalParcelas == null, mesmo com fimRecorrencia preenchido)
      final txFixoIndeterminado = TransacaoModel(
        id: 't1',
        descricao: 'Aluguel',
        valor: 1500,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 12, 5),
        consolidada: true,
        recorrencia: TransacaoRecorrenciaModel(
          id: 'rec-1',
          tipoRecorrencia: 'mês',
          frequencia: 1,
          fimRecorrencia: DateTime(2028, 12, 5),
        ),
        divisoes: const [],
      );
      expect(
        FinancasDashboardLogic.classifyNatureza(txFixoIndeterminado),
        NaturezaGasto.fixo,
      );

      // Parcelado via totalParcelas > 1
      final txParceladoRec = TransacaoModel(
        id: 't2',
        descricao: 'Notebook',
        valor: 500,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 12, 10),
        consolidada: false,
        recorrencia: TransacaoRecorrenciaModel(
          id: 'rec-2',
          tipoRecorrencia: 'mês',
          frequencia: 1,
          totalParcelas: 6,
          parcelaInicio: 1,
        ),
        divisoes: const [],
      );
      expect(
        FinancasDashboardLogic.classifyNatureza(txParceladoRec),
        NaturezaGasto.parcelado,
      );

      // Parcelado via padrão na descrição sem objeto recorrencia
      final txParceladoDesc = TransacaoModel(
        id: 't3',
        descricao: 'Celular (Parcela 2/10)',
        valor: 300,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 12, 12),
        consolidada: true,
        divisoes: const [],
      );
      expect(
        FinancasDashboardLogic.classifyNatureza(txParceladoDesc),
        NaturezaGasto.parcelado,
      );

      // Variável
      final txVariavel = TransacaoModel(
        id: 't4',
        descricao: 'Jantar',
        valor: 90,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 12, 11),
        consolidada: true,
        divisoes: const [],
      );
      expect(
        FinancasDashboardLogic.classifyNatureza(txVariavel),
        NaturezaGasto.variavel,
      );
    });

    test('effectiveValor e isReembolsoTerceiro calculam minha cota corretamente', () {
      final contatosById = {for (final c in contatos) c.id: c};
      final txDividida = TransacaoModel(
        id: 't-div',
        descricao: 'Mercado',
        valor: 300,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 12, 3),
        consolidada: true,
        conta: contaNu,
        divisoes: [
          DivisaoTransacaoModel(
            id: 'd1',
            transacaoId: 't-div',
            contatoResponsavel: 'c-self',
            peso: 1.0,
          ),
          DivisaoTransacaoModel(
            id: 'd2',
            transacaoId: 't-div',
            contatoResponsavel: 'c-ana',
            peso: 2.0,
          ),
        ],
      );

      expect(
        FinancasDashboardLogic.effectiveValor(
          txDividida,
          minhaCotaOnly: false,
          activeUserId: activeUserId,
          contatosById: contatosById,
        ),
        300.0,
      );
      expect(
        FinancasDashboardLogic.effectiveValor(
          txDividida,
          minhaCotaOnly: true,
          activeUserId: activeUserId,
          contatosById: contatosById,
        ),
        closeTo(100.0, 0.001),
      );

      // Peso total 0 ou activeUserId vazio -> 0.0
      final txZeroPeso = txDividida.copyWith(
        divisoes: [
          DivisaoTransacaoModel(
            id: 'd3',
            transacaoId: 't-div',
            contatoResponsavel: 'c-self',
            peso: 0.0,
          ),
        ],
      );
      expect(
        FinancasDashboardLogic.effectiveValor(
          txZeroPeso,
          minhaCotaOnly: true,
          activeUserId: activeUserId,
          contatosById: contatosById,
        ),
        0.0,
      );
      expect(
        FinancasDashboardLogic.effectiveValor(
          txDividida,
          minhaCotaOnly: true,
          activeUserId: '',
          contatosById: contatosById,
        ),
        0.0,
      );

      final txReembolso = TransacaoModel(
        id: 't-reemb',
        descricao: 'Reembolso: Mercado',
        valor: 200,
        tipo: 'receita',
        dataCompetencia: DateTime(2026, 12, 3),
        consolidada: false,
        devedorContato: friendContato,
        divisoes: const [],
      );
      expect(FinancasDashboardLogic.isReembolsoTerceiro(txReembolso), isTrue);
      expect(FinancasDashboardLogic.isReembolsoTerceiro(txDividida), isFalse);
    });

    test('formatShortMonth e formatShortMonthYear funcionam para todos os meses', () {
      expect(
        FinancasDashboardLogic.formatShortMonth(DateTime(2026)),
        'Jan',
      );
      expect(
        FinancasDashboardLogic.formatShortMonth(DateTime(2026, 12)),
        'Dez',
      );
      expect(
        FinancasDashboardLogic.formatShortMonthYear(DateTime(2027, 3)),
        'Mar/27',
      );
    });
  });

  group('FinancasDashboardLogic - Empty State', () {
    test('buildSnapshot lida com listas vazias sem erros', () {
      final snap = FinancasDashboardLogic.buildSnapshot(
        allTransactions: const [],
        contas: const [],
        contatos: const [],
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        referenceToday: DateTime(2026, 12, 11),
      );

      expect(snap.thermometer.receitaTotal, 0.0);
      expect(snap.thermometer.despesaTotal, 0.0);
      expect(snap.thermometer.taxaPoupancaProjetada, 0.0);
      expect(snap.thermometer.percentualComprometido, 0.0);
      expect(snap.dailyBalance.points.length, 31);
      expect(snap.dailyBalance.hasNegativeRisk, isFalse);
      expect(snap.categoryBreakdown.items, isEmpty);
      expect(snap.budgetRigidity.totalDespesas, 0.0);
      expect(snap.monthlyEvolution.points.length, 6);
      expect(snap.installmentHorizon.months.length, 6);
      expect(snap.spendingPattern.totalVariavel, 0.0);
      expect(snap.accountProjection.items, isEmpty);
      expect(snap.contactsBalance.items, isEmpty);
      expect(snap.insights, isEmpty);
    });
  });

  group('FinancasDashboardLogic - Charts 1 to 9 & Insights', () {
    test('Termômetro calcula efetivado, previsto, taxa de poupança e transferências filtradas', () {
      final contatosById = {for (final c in contatos) c.id: c};
      final txs = [
        TransacaoModel(
          id: 'r1',
          descricao: 'Salário',
          valor: 5000,
          tipo: 'receita',
          dataCompetencia: DateTime(2026, 12, 5),
          consolidada: true,
          conta: contaNu,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'r2',
          descricao: 'Freela',
          valor: 1000,
          tipo: 'receita',
          dataCompetencia: DateTime(2026, 12, 20),
          consolidada: false,
          conta: contaNu,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'd1',
          descricao: 'Aluguel',
          valor: 2000,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 6),
          consolidada: true,
          conta: contaNu,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'd2',
          descricao: 'Luz',
          valor: 400,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 18),
          consolidada: false,
          conta: contaNu,
          divisoes: const [],
        ),
        // Transferência saindo de Nu para Itau
        TransacaoModel(
          id: 'tr1',
          descricao: 'Reserva',
          valor: 300,
          tipo: 'transferencia',
          dataCompetencia: DateTime(2026, 12, 10),
          consolidada: true,
          conta: contaNu,
          contaDestino: contaItau,
          divisoes: const [],
        ),
      ];

      final thermAll = FinancasDashboardLogic.computeMonthlyThermometer(
        allTransactions: txs,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        contatosById: contatosById,
      );
      expect(thermAll.receitaEfetivada, 5000);
      expect(thermAll.receitaPrevista, 1000);
      expect(thermAll.despesaEfetivada, 2000);
      expect(thermAll.despesaPrevista, 400);
      expect(thermAll.resultadoEfetivado, 3000);
      expect(thermAll.resultadoProjetado, 3600);
      expect(thermAll.taxaPoupancaProjetada, closeTo(60.0, 0.01));

      // Sem previstas
      final thermOnlyCons = FinancasDashboardLogic.computeMonthlyThermometer(
        allTransactions: txs,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        contatosById: contatosById,
        incluirPrevistas: false,
      );
      expect(thermOnlyCons.receitaPrevista, 0);
      expect(thermOnlyCons.despesaPrevista, 0);

      // Filtro somente conta Itau -> transferência de entrada soma como entrada
      final thermItau = FinancasDashboardLogic.computeMonthlyThermometer(
        allTransactions: txs,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        contatosById: contatosById,
        selectedContaIds: {'acc-2'},
      );
      expect(thermItau.receitaEfetivada, 300);
    });

    test('Curva de saldo diário acumula meses anteriores pelas transações e detecta vale negativo', () {
      final contatosById = {for (final c in contatos) c.id: c};
      final txs = [
        // Consolidado dia 5: +1000 (sem transações em meses anteriores -> saldoInicialMes = 0)
        TransacaoModel(
          id: 'r1',
          descricao: 'Salário',
          valor: 1000,
          tipo: 'receita',
          dataCompetencia: DateTime(2026, 12, 5),
          consolidada: true,
          conta: contaNu,
          divisoes: const [],
        ),
        // Prevista dia 15: -1500 -> saldo cai para -500 (vale negativo!)
        TransacaoModel(
          id: 'd1',
          descricao: 'Cartão',
          valor: 1500,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 15),
          consolidada: false,
          conta: contaNu,
          divisoes: const [],
        ),
        // Prevista dia 20: +2000 -> recupera para +1500
        TransacaoModel(
          id: 'r2',
          descricao: 'Freela',
          valor: 2000,
          tipo: 'receita',
          dataCompetencia: DateTime(2026, 12, 20),
          consolidada: false,
          conta: contaNu,
          divisoes: const [],
        ),
      ];

      final curve = FinancasDashboardLogic.computeDailyBalanceCurve(
        allTransactions: txs,
        contas: [contaNu],
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        contatosById: contatosById,
        referenceToday: DateTime(2026, 12, 11),
      );

      expect(curve.isShareOnlyFlow, isFalse);
      expect(curve.saldoInicialMes, closeTo(0.0, 0.01));
      expect(curve.todayDayIndex, 10); // day 11 -> index 10
      expect(curve.points[10].isProjected, isFalse);
      expect(curve.points[11].isProjected, isTrue);
      expect(curve.hasNegativeRisk, isTrue);
      expect(curve.minPoint?.day, 15);
      expect(curve.minPoint?.saldo, closeTo(-500.0, 0.01));
      expect(curve.endingBalance, closeTo(1500.0, 0.01));

      // Mês futuro (Jan/2027) -> tudo projetado e acumula +1500 de Dez/2026
      final futureCurve = FinancasDashboardLogic.computeDailyBalanceCurve(
        allTransactions: txs,
        contas: [contaNu],
        selectedMonth: DateTime(2027),
        activeUserId: activeUserId,
        contatosById: contatosById,
        referenceToday: DateTime(2026, 12, 11),
      );
      expect(futureCurve.todayDayIndex, isNull);
      expect(futureCurve.points.every((p) => p.isProjected), isTrue);
      expect(futureCurve.saldoInicialMes, closeTo(1500.0, 0.01));

      // Mês passado (Nov/2026) -> nada projetado e sem transações anteriores
      final pastCurve = FinancasDashboardLogic.computeDailyBalanceCurve(
        allTransactions: txs,
        contas: [contaNu],
        selectedMonth: DateTime(2026, 11),
        activeUserId: activeUserId,
        contatosById: contatosById,
        referenceToday: DateTime(2026, 12, 11),
      );
      expect(pastCurve.points.every((p) => !p.isProjected), isTrue);
      expect(pastCurve.saldoInicialMes, closeTo(0.0, 0.01));

      // Modo Minha Cota -> fluxo relativo a partir de 0
      final shareCurve = FinancasDashboardLogic.computeDailyBalanceCurve(
        allTransactions: txs,
        contas: [contaNu],
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        contatosById: contatosById,
        minhaCotaOnly: true,
        referenceToday: DateTime(2026, 12, 11),
      );
      expect(shareCurve.isShareOnlyFlow, isTrue);
      expect(shareCurve.saldoInicialMes, 0.0);
    });

    test('Categoria calcula MoM, média 3 meses, economia de divisões e deduplica Reembolso', () {
      final contatosById = {for (final c in contatos) c.id: c};
      final txs = [
        // Meses anteriores (Set, Out, Nov = 100 cada -> média 100, mês ant = 100)
        TransacaoModel(
          id: 'p1',
          descricao: 'Restaurante',
          valor: 100,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 9, 10),
          consolidada: true,
          conta: contaNu,
          categoria: catAlimentacao,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'p2',
          descricao: 'Restaurante',
          valor: 100,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 10, 10),
          consolidada: true,
          conta: contaNu,
          categoria: catAlimentacao,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'p3',
          descricao: 'Restaurante',
          valor: 100,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 11, 10),
          consolidada: true,
          conta: contaNu,
          categoria: catAlimentacao,
          divisoes: const [],
        ),
        // Dezembro: Alimentação 300 (dividido 50/50 -> minha cota 150)
        TransacaoModel(
          id: 'c1',
          descricao: 'Supermercado',
          valor: 300,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 4),
          consolidada: true,
          conta: contaNu,
          categoria: catAlimentacao,
          divisoes: [
            DivisaoTransacaoModel(
              id: 'd1',
              transacaoId: 'c1',
              contatoResponsavel: 'c-self',
              peso: 1,
            ),
            DivisaoTransacaoModel(
              id: 'd2',
              transacaoId: 'c1',
              contatoResponsavel: 'c-ana',
              peso: 1,
            ),
          ],
        ),
        // Reembolso de despesa que seria ignorado em minhaCotaOnly
        TransacaoModel(
          id: 'c2',
          descricao: 'Reembolso: Conta',
          valor: 80,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 5),
          consolidada: false,
          conta: contaNu,
          categoria: catMoradia,
          credorContato: friendContato,
          divisoes: const [],
        ),
        // Sem categoria
        TransacaoModel(
          id: 'c3',
          descricao: 'Diversos',
          valor: 50,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 6),
          consolidada: true,
          conta: contaNu,
          divisoes: const [],
        ),
      ];

      final bruto = FinancasDashboardLogic.computeCategoryBreakdown(
        allTransactions: txs,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        contatosById: contatosById,
      );
      expect(bruto.totalDespesasBruto, 430);
      expect(bruto.totalDespesasMinhaCota, 200); // 150 + 50 (sem o reembolso de 80)
      expect(bruto.economiaPorDivisoes, 230);

      final foodBruto = bruto.items.firstWhere((i) => i.categoryId == 'cat-food');
      expect(foodBruto.valor, 300);
      expect(foodBruto.valorMesAnterior, 100);
      expect(foodBruto.mediaUltimos3Meses, 100);
      expect(foodBruto.deltaPercentualVsMesAnterior, closeTo(200.0, 0.01));
      expect(foodBruto.deltaPercentualVsMedia3m, closeTo(200.0, 0.01));

      final share = FinancasDashboardLogic.computeCategoryBreakdown(
        allTransactions: txs,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        contatosById: contatosById,
        minhaCotaOnly: true,
      );
      expect(share.totalDespesas, 200);
      expect(share.items.any((i) => i.categoryId == 'cat-home'), isFalse);
      expect(
        share.items.any((i) => i.categoryId == '__sem_categoria__'),
        isTrue,
      );
    });

    test('Horizonte de parcelas evita dupla contagem, projeta séries e detecta alívio', () {
      final contatosById = {for (final c in contatos) c.id: c};
      final txs = [
        // Fixo sem linhas futuras no cache -> deve projetar para os próximos meses
        TransacaoModel(
          id: 'f1',
          descricao: 'Internet',
          valor: 100,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 5),
          consolidada: true,
          conta: contaNu,
          recorrencia: TransacaoRecorrenciaModel(
            id: 'rec-net',
            tipoRecorrencia: 'mês',
            frequencia: 1,
          ),
          divisoes: const [],
        ),
        // Parcela 2/3 já com parcela 3/3 presente no cache -> não deve duplicar
        TransacaoModel(
          id: 'p-cur',
          descricao: 'TV (Parcela 2/3)',
          valor: 400,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 10),
          consolidada: true,
          conta: contaNu,
          recorrencia: TransacaoRecorrenciaModel(
            id: 'rec-tv',
            tipoRecorrencia: 'mês',
            frequencia: 1,
            totalParcelas: 3,
            parcelaInicio: 1,
          ),
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'p-next',
          descricao: 'TV (Parcela 3/3)',
          valor: 400,
          tipo: 'despesa',
          dataCompetencia: DateTime(2027, 1, 10),
          consolidada: false,
          conta: contaNu,
          recorrencia: TransacaoRecorrenciaModel(
            id: 'rec-tv',
            tipoRecorrencia: 'mês',
            frequencia: 1,
            totalParcelas: 3,
            parcelaInicio: 1,
          ),
          divisoes: const [],
        ),
        // Parcelado 1/2 sem linha futura no cache -> projeta parcela 2/2 para Jan/2027 e alívio em Fev/2027
        TransacaoModel(
          id: 'p-synth',
          descricao: 'Curso (Parcela 1/2)',
          valor: 250,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 15),
          consolidada: false,
          conta: contaNu,
          recorrencia: TransacaoRecorrenciaModel(
            id: 'rec-curso',
            tipoRecorrencia: 'mês',
            frequencia: 1,
            totalParcelas: 2,
            parcelaInicio: 1,
          ),
          divisoes: const [],
        ),
        // Avulso previsto no mês
        TransacaoModel(
          id: 'v1',
          descricao: 'Presente',
          valor: 150,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 22),
          consolidada: false,
          conta: contaNu,
          divisoes: const [],
        ),
      ];

      final horizon = FinancasDashboardLogic.computeInstallmentHorizon(
        allTransactions: txs,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        contatosById: contatosById,
      );

      expect(horizon.months.length, 6);
      // Dez/2026: fixo 100, parcelado 650 (400+250), avulsoPrevisto 150
      expect(horizon.months[0].valorFixo, 100);
      expect(horizon.months[0].valorParcelado, 650);
      expect(horizon.months[0].valorAvulsoPrevisto, 150);

      // Jan/2027: fixo 100 (projetado), parcelado 650 (400 real + 250 projetado sem duplicar 400!)
      expect(horizon.months[1].valorFixo, 100);
      expect(horizon.months[1].valorParcelado, 650);

      // Fev/2027: ambos encerram em Jan/2027 -> alívio de 650 em Fev/2027!
      expect(horizon.months[2].valorParcelado, 0);
      expect(horizon.proximoAlivio, isNotNull);
      expect(horizon.proximoAlivio!.reliefMonth, DateTime(2027, 2));
      expect(horizon.proximoAlivio!.valorLiberado, 650);
      expect(
        horizon.proximoAlivio!.descricoesEncerradas,
        containsAll(['TV', 'Curso']),
      );
    });

    test('Evolução mensal, Padrão de Gastos Variáveis, Contas, Contatos e Insights', () {
      final txs = [
        // Novembro
        TransacaoModel(
          id: 'nov-r',
          descricao: 'Salário Nov',
          valor: 4000,
          tipo: 'receita',
          dataCompetencia: DateTime(2026, 11, 5),
          consolidada: true,
          conta: contaNu,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'nov-d',
          descricao: 'Mercado Nov',
          valor: 200,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 11, 10),
          consolidada: true,
          conta: contaNu,
          categoria: catAlimentacao,
          divisoes: const [],
        ),
        // Dezembro: Receita 2000, Fixo 1500, Parcelado 600 -> rigidez 105%, despesa > receita
        TransacaoModel(
          id: 'dez-r',
          descricao: 'Salário Dez',
          valor: 2000,
          tipo: 'receita',
          dataCompetencia: DateTime(2026, 12, 5),
          consolidada: true,
          conta: contaNu,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'dez-fixo',
          descricao: 'Aluguel',
          valor: 1500,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 5),
          consolidada: false,
          conta: contaItau, // Itau tem saldo 500 -> fica -1000 em risco!
          categoria: catMoradia,
          recorrencia: TransacaoRecorrenciaModel(
            id: 'rec-alug',
            tipoRecorrencia: 'mês',
            frequencia: 1,
          ),
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'dez-parc',
          descricao: 'Curso (Parcela 1/2)',
          valor: 600,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 12),
          consolidada: false,
          conta: contaNu,
          recorrencia: TransacaoRecorrenciaModel(
            id: 'rec-c2',
            tipoRecorrencia: 'mês',
            frequencia: 1,
            totalParcelas: 2,
          ),
          divisoes: const [],
        ),
        // Variáveis em Dezembro: 12/12/2026 é sábado, 11/12 é sexta, 02/12 é quarta
        TransacaoModel(
          id: 'dez-var1',
          descricao: 'Bar Sexta',
          valor: 300,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 11),
          consolidada: true,
          conta: contaNu,
          categoria: catAlimentacao,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'dez-var2',
          descricao: 'Café Quarta',
          valor: 100,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 2),
          consolidada: true,
          conta: contaNu,
          categoria: catAlimentacao,
          divisoes: const [],
        ),
        // Contatos pendentes
        TransacaoModel(
          id: 'cont-1',
          descricao: 'Reembolso: Jantar',
          valor: 250,
          tipo: 'receita',
          dataCompetencia: DateTime(2026, 12, 18),
          consolidada: false,
          conta: contaNu,
          devedorContato: friendContato,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'cont-2',
          descricao: 'Partilha: Uber',
          valor: 50,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 11, 28),
          consolidada: false,
          conta: contaNu,
          credorContato: friendB,
          divisoes: const [],
        ),
      ];

      final snap = FinancasDashboardLogic.buildSnapshot(
        allTransactions: txs,
        contas: [contaNu, contaItau],
        contatos: contatos,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        referenceToday: DateTime(2026, 12, 11),
      );

      // Rigidez: 1500 fixo, 600 parcelado, 400 variável; receitas = 2000 + 250 (reembolso) = 2250
      expect(snap.budgetRigidity.valorFixo, 1500);
      expect(snap.budgetRigidity.valorParcelado, 600);
      expect(snap.budgetRigidity.valorVariavel, 400);
      expect(
        snap.budgetRigidity.comprometimentoFixoEParceladoSobreReceita,
        closeTo(93.33, 0.01),
      );
      final rigidityMinhaCota = FinancasDashboardLogic.computeBudgetRigidity(
        allTransactions: txs,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        contatosById: {for (final c in contatos) c.id: c},
        minhaCotaOnly: true,
      );
      expect(
        rigidityMinhaCota.comprometimentoFixoEParceladoSobreReceita,
        closeTo(105.0, 0.01),
      );

      // Evolução: 2 meses com dados (Nov positivo, Dez negativo)
      expect(snap.monthlyEvolution.mesesComDados, 2);
      expect(snap.monthlyEvolution.mesesPositivos, 1);
      expect(snap.monthlyEvolution.mesMaiorDespesa?.month, DateTime(2026, 12));
      expect(snap.monthlyEvolution.mesMenorDespesa?.month, DateTime(2026, 11));

      // Padrão variável: total 400 (excluiu fixo e parcelado!), 300 na sexta (75% fim de semana)
      expect(snap.spendingPattern.totalVariavel, 400);
      expect(snap.spendingPattern.weekendSharePct, closeTo(75.0, 0.01));
      expect(snap.spendingPattern.peakWeekday?.weekday, DateTime.friday);

      // Janela de 3 meses inclui Nov (200 + 50 de cont-2) -> 650
      final pattern3m = FinancasDashboardLogic.computeSpendingPattern(
        allTransactions: txs,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        contatosById: {for (final c in contatos) c.id: c},
        windowMonths: 3,
      );
      expect(pattern3m.totalVariavel, 650);

      // Projeção por contas: Itau tem saldo 500 e -1500 previsto -> -1000 em risco
      expect(snap.accountProjection.contasEmRisco.length, 1);
      expect(snap.accountProjection.contasEmRisco.first.conta.id, 'acc-2');
      expect(snap.accountProjection.contasEmRisco.first.deficitProjetado, 1000);

      // Contatos allOpen: Ana +250 a receber, Bruno -50 a pagar
      expect(snap.contactsBalance.totalAReceber, 250);
      expect(snap.contactsBalance.totalAPagar, 50);
      expect(snap.contactsBalance.saldoLiquidoTotal, 200);

      // Contatos apenas do mês selecionado: exclui cont-2 de Nov
      final contactsMonth = FinancasDashboardLogic.computeContactsBalance(
        allTransactions: txs,
        contatos: contatos,
        selectedMonth: DateTime(2026, 12),
        resultadoProjetadoMes: 500,
        allOpenMode: false,
      );
      expect(contactsMonth.totalAReceber, 250);
      expect(contactsMonth.totalAPagar, 0);
      expect(contactsMonth.dependenciaReembolsoPct, closeTo(50.0, 0.01));

      // Insights gerados
      final ids = snap.insights.map((e) => e.id).toSet();
      expect(ids, isNot(contains('account_deficit_risk')));
      expect(ids, contains('expenses_above_income'));
      expect(ids, contains('high_budget_rigidity'));
      expect(ids, contains('installment_relief'));
      expect(ids, contains('contacts_balance_summary'));
      expect(ids, contains('spending_pattern_peak'));
      expect(
        snap.insights.every((i) => i.tooltip.trim().isNotEmpty),
        isTrue,
      );
    });

    test('Gera insight de poupança saudável quando sobra >= 20%', () {
      final txs = [
        TransacaoModel(
          id: 'r1',
          descricao: 'Salário',
          valor: 5000,
          tipo: 'receita',
          dataCompetencia: DateTime(2026, 12, 5),
          consolidada: true,
          conta: contaNu,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'd1',
          descricao: 'Gasto',
          valor: 1000,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 10),
          consolidada: true,
          conta: contaNu,
          divisoes: const [],
        ),
      ];
      final snap = FinancasDashboardLogic.buildSnapshot(
        allTransactions: txs,
        contas: [contaNu],
        contatos: contatos,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        referenceToday: DateTime(2026, 12, 11),
      );
      expect(
        snap.insights.any((i) => i.id == 'healthy_savings_rate'),
        isTrue,
      );
      expect(
        snap.insights.every((i) => i.tooltip.trim().isNotEmpty),
        isTrue,
      );
    });
  });

  group('FinancasDashboardLogic - Cartões de Crédito e Faturas', () {
    final cardNu = CartaoCreditoModel(
      id: 'card-1',
      userId: activeUserId,
      nome: 'Nubank UV',
    );
    final cardInter = CartaoCreditoModel(
      id: 'card-2',
      userId: activeUserId,
      nome: 'Inter Black',
    );

    test('Termômetro classifica compras no cartão pelo status da fatura (aberta, fechada, parcial e paga)', () {
      final fatAberta = FaturaModel(
        id: 'fat-aberta',
        userId: activeUserId,
        cartaoId: cardNu.id,
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 12, 3),
        dataVencimento: DateTime(2026, 12, 10),
        valorTotal: 300.0,
      );
      final fatFechada = FaturaModel(
        id: 'fat-fechada',
        userId: activeUserId,
        cartaoId: cardNu.id,
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 12, 3),
        dataVencimento: DateTime(2026, 12, 10),
        status: StatusFatura.fechada.value,
        valorTotal: 200.0,
      );
      final fatPaga = FaturaModel(
        id: 'fat-paga',
        userId: activeUserId,
        cartaoId: cardNu.id,
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 12, 3),
        dataVencimento: DateTime(2026, 12, 10),
        status: StatusFatura.paga.value,
        valorTotal: 500.0,
        valorPago: 500.0,
      );
      final fatParcial = FaturaModel(
        id: 'fat-parcial',
        userId: activeUserId,
        cartaoId: cardInter.id,
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 12, 8),
        dataVencimento: DateTime(2026, 12, 15),
        status: StatusFatura.parcial.value,
        valorTotal: 1000.0,
        valorPago: 400.0,
      );

      final faturasById = {
        fatAberta.id: fatAberta,
        fatFechada.id: fatFechada,
        fatPaga.id: fatPaga,
        fatParcial.id: fatParcial,
      };

      final txs = [
        TransacaoModel(
          id: 'tx-aberta',
          descricao: 'Mercado',
          valor: 300.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 10),
          dataCompra: DateTime(2026, 12, 2),
          cartaoCredito: cardNu,
          fatura: fatAberta,
          consolidada: false,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-fechada',
          descricao: 'Farmácia',
          valor: 200.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 10),
          dataCompra: DateTime(2026, 12),
          cartaoCredito: cardNu,
          fatura: fatFechada,
          consolidada: false,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-paga',
          descricao: 'Notebook',
          valor: 500.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 10),
          dataCompra: DateTime(2026, 11, 25),
          cartaoCredito: cardNu,
          fatura: fatPaga,
          consolidada: false,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-parcial-1',
          descricao: 'Passagem',
          valor: 600.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 15),
          dataCompra: DateTime(2026, 12, 4),
          cartaoCredito: cardInter,
          fatura: fatParcial,
          consolidada: false,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-parcial-2',
          descricao: 'Hotel',
          valor: 400.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 15),
          dataCompra: DateTime(2026, 12, 5),
          cartaoCredito: cardInter,
          fatura: fatParcial,
          consolidada: false,
          divisoes: const [],
        ),
      ];

      final snap = FinancasDashboardLogic.buildSnapshot(
        allTransactions: txs,
        contas: [contaNu],
        contatos: contatos,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        faturasById: faturasById,
        referenceToday: DateTime(2026, 12, 11),
      );

      // Paga (500) + Parcial pago (40% de 600+400 = 400) = 900 efetivada
      // Aberta (300) + Fechada (200) + Parcial restante (600) = 1100 prevista
      expect(snap.thermometer.despesaEfetivada, closeTo(900.0, 0.01));
      expect(snap.thermometer.despesaPrevista, closeTo(1100.0, 0.01));

      final snapSomenteEfetivadas = FinancasDashboardLogic.buildSnapshot(
        allTransactions: txs,
        contas: [contaNu],
        contatos: contatos,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        incluirPrevistas: false,
        faturasById: faturasById,
        referenceToday: DateTime(2026, 12, 11),
      );

      expect(
        snapSomenteEfetivadas.thermometer.despesaEfetivada,
        closeTo(900.0, 0.01),
      );
      expect(snapSomenteEfetivadas.thermometer.despesaPrevista, 0.0);
      expect(
        snapSomenteEfetivadas.categoryBreakdown.totalDespesas,
        closeTo(900.0, 0.01),
      );
    });

    test('pagamento_fatura evita duplicação sem filtro e abate conta bancária quando filtrada', () {
      final fatPaga = FaturaModel(
        id: 'fat-1',
        userId: activeUserId,
        cartaoId: cardNu.id,
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 12, 3),
        dataVencimento: DateTime(2026, 12, 10),
        status: StatusFatura.paga.value,
        valorTotal: 700.0,
        valorPago: 700.0,
      );

      final txs = [
        TransacaoModel(
          id: 'tx-card',
          descricao: 'Compras Gerais',
          valor: 700.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 10),
          dataCompra: DateTime(2026, 12, 2),
          cartaoCredito: cardNu,
          fatura: fatPaga,
          consolidada: false,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-pag-consolidado',
          descricao: 'Pagamento Fatura Nubank UV',
          valor: 700.0,
          tipo: TipoTransacao.pagamentoFatura.value,
          dataCompetencia: DateTime(2026, 12, 10),
          conta: contaNu,
          cartaoCredito: cardNu,
          fatura: fatPaga,
          consolidada: true,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-pag-previsto',
          descricao: 'Agendamento Fatura',
          valor: 150.0,
          tipo: TipoTransacao.pagamentoFatura.value,
          dataCompetencia: DateTime(2026, 12, 20),
          conta: contaNu,
          cartaoCredito: cardNu,
          fatura: fatPaga,
          consolidada: false,
          divisoes: const [],
        ),
      ];

      // Sem filtro de conta: pagamento_fatura não duplica a despesa da compra
      final snapGeral = FinancasDashboardLogic.buildSnapshot(
        allTransactions: txs,
        contas: [contaNu],
        contatos: contatos,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        faturasById: {fatPaga.id: fatPaga},
        referenceToday: DateTime(2026, 12, 11),
      );
      expect(snapGeral.thermometer.despesaEfetivada, closeTo(700.0, 0.01));
      expect(snapGeral.thermometer.despesaPrevista, 0.0);
      // Projeção de conta bancária ainda considera pagamento previsto pendente na conta
      expect(snapGeral.accountProjection.items.first.saldoProjetado, 850.0);

      // Filtrado pela conta bancária pagadora: mostra as saídas da conta (700 consolidado + 150 previsto)
      final snapConta = FinancasDashboardLogic.buildSnapshot(
        allTransactions: txs,
        contas: [contaNu],
        contatos: contatos,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        selectedContaIds: {contaNu.id},
        faturasById: {fatPaga.id: fatPaga},
        referenceToday: DateTime(2026, 12, 11),
      );
      expect(snapConta.thermometer.despesaEfetivada, closeTo(700.0, 0.01));
      expect(snapConta.thermometer.despesaPrevista, closeTo(150.0, 0.01));
    });

    test('selectedCartaoIds isola apenas transações dos cartões selecionados', () {
      final fatNu = FaturaModel(
        id: 'fat-nu',
        userId: activeUserId,
        cartaoId: cardNu.id,
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 12, 3),
        dataVencimento: DateTime(2026, 12, 10),
        valorTotal: 400.0,
      );
      final fatInter = FaturaModel(
        id: 'fat-inter',
        userId: activeUserId,
        cartaoId: cardInter.id,
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 12, 8),
        dataVencimento: DateTime(2026, 12, 15),
        valorTotal: 900.0,
      );

      final txs = [
        TransacaoModel(
          id: 'tx-nu',
          descricao: 'Restaurante',
          valor: 400.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 10),
          dataCompra: DateTime(2026, 12, 2),
          cartaoCredito: cardNu,
          fatura: fatNu,
          categoria: catAlimentacao,
          consolidada: false,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-inter',
          descricao: 'Aluguel Extra',
          valor: 900.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 15),
          dataCompra: DateTime(2026, 12, 3),
          cartaoCredito: cardInter,
          fatura: fatInter,
          categoria: catMoradia,
          consolidada: false,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-conta',
          descricao: 'Padaria Dinheiro',
          valor: 50.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 5),
          conta: contaNu,
          consolidada: true,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-pag',
          descricao: 'Pagamento Fatura',
          valor: 400.0,
          tipo: TipoTransacao.pagamentoFatura.value,
          dataCompetencia: DateTime(2026, 12, 10),
          conta: contaNu,
          cartaoCredito: cardNu,
          fatura: fatNu,
          consolidada: true,
          divisoes: const [],
        ),
      ];

      final snap = FinancasDashboardLogic.buildSnapshot(
        allTransactions: txs,
        contas: [contaNu],
        contatos: contatos,
        selectedMonth: DateTime(2026, 12),
        activeUserId: activeUserId,
        selectedCartaoIds: {cardNu.id},
        faturasById: {fatNu.id: fatNu, fatInter.id: fatInter},
        referenceToday: DateTime(2026, 12, 11),
      );

      expect(snap.thermometer.despesaTotal, closeTo(400.0, 0.01));
      expect(snap.categoryBreakdown.items.length, 1);
      expect(snap.categoryBreakdown.items.first.categoryId, catAlimentacao.id);
    });

    test(
      'selectedContaIds + selectedCartaoIds combinados não contam pagamento_fatura em duplicidade',
      () {
        final fatPaga = FaturaModel(
          id: 'fat-combo-paga',
          userId: activeUserId,
          cartaoId: cardNu.id,
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 12, 3),
          dataVencimento: DateTime(2026, 12, 10),
          status: StatusFatura.paga.value,
          valorTotal: 700.0,
          valorPago: 700.0,
        );
        final txs = [
          TransacaoModel(
            id: 'tx-compra-combo',
            descricao: 'Notebook Compra',
            valor: 700.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 10),
            dataCompra: DateTime(2026, 12, 2),
            cartaoCredito: cardNu,
            fatura: fatPaga,
            categoria: catAlimentacao,
            consolidada: false,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'tx-pag-combo',
            descricao: 'Pagamento Fatura Nubank UV',
            valor: 700.0,
            tipo: TipoTransacao.pagamentoFatura.value,
            dataCompetencia: DateTime(2026, 12, 10),
            conta: contaNu,
            cartaoCredito: cardNu,
            fatura: fatPaga,
            consolidada: true,
            divisoes: const [],
          ),
        ];

        final snapAmbos = FinancasDashboardLogic.buildSnapshot(
          allTransactions: txs,
          contas: [contaNu],
          contatos: contatos,
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          selectedContaIds: {contaNu.id},
          selectedCartaoIds: {cardNu.id},
          faturasById: {fatPaga.id: fatPaga},
          referenceToday: DateTime(2026, 12, 11),
        );

        // Deve contabilizar R$ 700,00 apenas 1 vez (não R$ 1.400,00)
        expect(snapAmbos.thermometer.despesaEfetivada, closeTo(700.0, 0.01));
        expect(snapAmbos.thermometer.despesaTotal, closeTo(700.0, 0.01));
      },
    );

    test(
      'Curva de saldo diário não duplica fatura paga, projeta parcial/agendada, futuro/passado e incluirPrevistas',
      () {
        final contatosById = {for (final c in contatos) c.id: c};
        final cardNuPag = cardNu.copyWith(contaPagamentoId: contaNu.id);
        final cardSemConta = cardInter;

        final fatPaga = FaturaModel(
          id: 'fat-curve-paga',
          userId: activeUserId,
          cartaoId: cardNuPag.id,
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 12, 3),
          dataVencimento: DateTime(2026, 12, 10),
          status: StatusFatura.paga.value,
          valorTotal: 700.0,
          valorPago: 700.0,
        );
        final fatParcial = FaturaModel(
          id: 'fat-curve-parcial',
          userId: activeUserId,
          cartaoId: cardNuPag.id,
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 12, 8),
          dataVencimento: DateTime(2026, 12, 15),
          status: StatusFatura.parcial.value,
          valorTotal: 1000.0,
          valorPago: 400.0,
        );
        final fatAberta = FaturaModel(
          id: 'fat-curve-aberta',
          userId: activeUserId,
          cartaoId: cardNuPag.id,
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 12, 13),
          dataVencimento: DateTime(2026, 12, 20),
          status: StatusFatura.aberta.value,
          valorTotal: 300.0,
        );
        final fatOutroCard = FaturaModel(
          id: 'fat-curve-inter',
          userId: activeUserId,
          cartaoId: cardSemConta.id,
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 12, 18),
          dataVencimento: DateTime(2026, 12, 25),
          status: StatusFatura.aberta.value,
          valorTotal: 250.0,
        );

        final faturasById = {
          fatPaga.id: fatPaga,
          fatParcial.id: fatParcial,
          fatAberta.id: fatAberta,
          fatOutroCard.id: fatOutroCard,
        };

        final txs = [
          // Receita no mês anterior define o saldo acumulado inicial (2100)
          TransacaoModel(
            id: 'nov-saldo',
            descricao: 'Saldo Anterior',
            valor: 2100.0,
            tipo: 'receita',
            dataCompetencia: DateTime(2026, 11, 20),
            conta: contaNu,
            consolidada: true,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'c-paga',
            descricao: 'Compra Paga',
            valor: 700.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 10),
            dataCompra: DateTime(2026, 12),
            cartaoCredito: cardNuPag,
            fatura: fatPaga,
            consolidada: false,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'pag-paga',
            descricao: 'Pagamento Fatura Paga',
            valor: 700.0,
            tipo: TipoTransacao.pagamentoFatura.value,
            dataCompetencia: DateTime(2026, 12, 10),
            conta: contaNu,
            cartaoCredito: cardNuPag,
            fatura: fatPaga,
            consolidada: true,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'c-parcial',
            descricao: 'Compra Parcial',
            valor: 1000.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 15),
            dataCompra: DateTime(2026, 12, 3),
            cartaoCredito: cardNuPag,
            fatura: fatParcial,
            consolidada: false,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'pag-parcial',
            descricao: 'Pagamento Parcial',
            valor: 400.0,
            tipo: TipoTransacao.pagamentoFatura.value,
            dataCompetencia: DateTime(2026, 12, 12),
            conta: contaNu,
            cartaoCredito: cardNuPag,
            fatura: fatParcial,
            consolidada: true,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'c-aberta',
            descricao: 'Compra Aberta',
            valor: 300.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 20),
            dataCompra: DateTime(2026, 12, 5),
            cartaoCredito: cardNuPag,
            fatura: fatAberta,
            consolidada: false,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'pag-agendado',
            descricao: 'Agendamento Parcial Aberta',
            valor: 100.0,
            tipo: TipoTransacao.pagamentoFatura.value,
            dataCompetencia: DateTime(2026, 12, 18),
            conta: contaNu,
            cartaoCredito: cardNuPag,
            fatura: fatAberta,
            consolidada: false,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'c-inter',
            descricao: 'Compra Inter',
            valor: 250.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 25),
            dataCompra: DateTime(2026, 12, 6),
            cartaoCredito: cardSemConta,
            fatura: fatOutroCard,
            consolidada: false,
            divisoes: const [],
          ),
        ];

        // Visão global em Dez/2026 (hoje = 13/12): espelha a listagem sem duplicar pagamento_fatura
        final curve = FinancasDashboardLogic.computeDailyBalanceCurve(
          allTransactions: txs,
          contas: [contaNu],
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          contatosById: contatosById,
          cartoes: [cardNuPag, cardSemConta],
          faturasById: faturasById,
          referenceToday: DateTime(2026, 12, 13),
        );

        expect(curve.isCardOnlyFlow, isFalse);
        expect(curve.saldoInicialMes, closeTo(2100.0, 0.01));
        expect(curve.points[9].saldo, closeTo(1400.0, 0.01)); // dia 10: -700 compra paga
        expect(curve.points[11].saldo, closeTo(1400.0, 0.01)); // dia 12: pag-parcial neutro sem filtro
        expect(curve.points[14].saldo, closeTo(400.0, 0.01)); // dia 15: -1000 compra parcial
        expect(curve.points[17].saldo, closeTo(400.0, 0.01)); // dia 18: pag-agendado neutro sem filtro
        expect(curve.points[19].saldo, closeTo(100.0, 0.01)); // dia 20: -300 compra aberta
        expect(curve.points[24].saldo, closeTo(-150.0, 0.01)); // dia 25: -250 inter
        expect(curve.endingBalance, closeTo(-150.0, 0.01));

        // Mês futuro (Jan/2027): saldo inicial deve bater exatamente com o fechamento de Dez
        final futureCurve = FinancasDashboardLogic.computeDailyBalanceCurve(
          allTransactions: txs,
          contas: [contaNu],
          selectedMonth: DateTime(2027),
          activeUserId: activeUserId,
          contatosById: contatosById,
          cartoes: [cardNuPag, cardSemConta],
          faturasById: faturasById,
          referenceToday: DateTime(2026, 12, 13),
        );
        expect(futureCurve.saldoInicialMes, closeTo(-150.0, 0.01));

        // Mês passado (Nov/2026): parte de 0 e acumula a receita de Nov (2100)
        final pastCurve = FinancasDashboardLogic.computeDailyBalanceCurve(
          allTransactions: txs,
          contas: [contaNu],
          selectedMonth: DateTime(2026, 11),
          activeUserId: activeUserId,
          contatosById: contatosById,
          cartoes: [cardNuPag, cardSemConta],
          faturasById: faturasById,
          referenceToday: DateTime(2026, 12, 13),
        );
        expect(pastCurve.saldoInicialMes, closeTo(0.0, 0.01));
        expect(pastCurve.endingBalance, closeTo(2100.0, 0.01));

        // incluirPrevistas = false: mantém fração paga das faturas de cartão e transações consolidadas
        final realizedCurve = FinancasDashboardLogic.computeDailyBalanceCurve(
          allTransactions: txs,
          contas: [contaNu],
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          contatosById: contatosById,
          incluirPrevistas: false,
          cartoes: [cardNuPag, cardSemConta],
          faturasById: faturasById,
          referenceToday: DateTime(2026, 12, 13),
        );
        expect(realizedCurve.saldoInicialMes, closeTo(2100.0, 0.01));
        expect(realizedCurve.points[9].saldo, closeTo(1400.0, 0.01)); // dia 10: -700
        expect(realizedCurve.points[14].saldo, closeTo(1000.0, 0.01)); // dia 15: -400 pago parcial
        expect(realizedCurve.endingBalance, closeTo(1000.0, 0.01));

        // Filtro por conta pagadora: considera somente pagamentos/lançamentos na contaNu (2100 - 700 - 400 - 100 = 900)
        final contaCurve = FinancasDashboardLogic.computeDailyBalanceCurve(
          allTransactions: txs,
          contas: [contaNu],
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          contatosById: contatosById,
          selectedContaIds: {contaNu.id},
          cartoes: [cardNuPag, cardSemConta],
          faturasById: faturasById,
          referenceToday: DateTime(2026, 12, 13),
        );
        expect(contaCurve.endingBalance, closeTo(900.0, 0.01));

        // Filtro somente cartão (card-only flow)
        final cardOnlyCurve = FinancasDashboardLogic.computeDailyBalanceCurve(
          allTransactions: txs,
          contas: [contaNu],
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          contatosById: contatosById,
          incluirPrevistas: false,
          selectedCartaoIds: {cardNuPag.id},
          cartoes: [cardNuPag, cardSemConta],
          faturasById: faturasById,
          referenceToday: DateTime(2026, 12, 13),
        );
        expect(cardOnlyCurve.isCardOnlyFlow, isTrue);
        expect(cardOnlyCurve.isShareOnlyFlow, isTrue);
        expect(cardOnlyCurve.saldoInicialMes, 0.0);
        // Paga (700) + Parcial pago (400) = -1100
        expect(cardOnlyCurve.endingBalance, closeTo(-1100.0, 0.01));
      },
    );

    test(
      'AccountProjection abate faturas do mês na conta pagadora e separa faturas sem conta pagadora',
      () {
        final cardNuPag = cardNu.copyWith(contaPagamentoId: contaNu.id);
        final cardSemConta = cardInter;

        final fatNuParcial = FaturaModel(
          id: 'fat-proj-nu',
          userId: activeUserId,
          cartaoId: cardNuPag.id,
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 12, 3),
          dataVencimento: DateTime(2026, 12, 15),
          status: StatusFatura.parcial.value,
          valorTotal: 1400.0,
          valorPago: 200.0,
        );
        final fatInterAberta = FaturaModel(
          id: 'fat-proj-inter',
          userId: activeUserId,
          cartaoId: cardSemConta.id,
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 12, 18),
          dataVencimento: DateTime(2026, 12, 22),
          status: StatusFatura.aberta.value,
          valorTotal: 250.0,
        );

        final txs = [
          TransacaoModel(
            id: 'tx-nu-1',
            descricao: 'Compras Nu',
            valor: 1400.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 15),
            cartaoCredito: cardNuPag,
            fatura: fatNuParcial,
            consolidada: false,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'tx-nu-pag-agendado',
            descricao: 'Agendamento Nu',
            valor: 300.0,
            tipo: TipoTransacao.pagamentoFatura.value,
            dataCompetencia: DateTime(2026, 12, 15),
            conta: contaNu,
            cartaoCredito: cardNuPag,
            fatura: fatNuParcial,
            consolidada: false,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'tx-inter-1',
            descricao: 'Compras Inter',
            valor: 250.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 22),
            cartaoCredito: cardSemConta,
            fatura: fatInterAberta,
            consolidada: false,
            divisoes: const [],
          ),
        ];

        final proj = FinancasDashboardLogic.computeAccountProjections(
          allTransactions: txs,
          contas: [contaNu, contaItau],
          selectedMonth: DateTime(2026, 12),
          cartoes: [cardNuPag, cardSemConta],
          faturasById: {
            fatNuParcial.id: fatNuParcial,
            fatInterAberta.id: fatInterAberta,
          },
        );

        final nuItem = proj.items.firstWhere((i) => i.conta.id == contaNu.id);
        final itauItem = proj.items.firstWhere(
          (i) => i.conta.id == contaItau.id,
        );
        // contaNu: 1000 - 300 (agendado) - 900 (restante fatura) = -200
        expect(nuItem.impactoPrevistoMes, closeTo(-1200.0, 0.01));
        expect(nuItem.saldoProjetado, closeTo(-200.0, 0.01));
        expect(nuItem.emRisco, isTrue);
        expect(nuItem.deficitProjetado, closeTo(200.0, 0.01));
        expect(itauItem.saldoProjetado, closeTo(500.0, 0.01));
        expect(proj.faturasSemContaPagadora, closeTo(250.0, 0.01));
        expect(proj.patrimonioProjetado, closeTo(50.0, 0.01));

        // Filtrado apenas por cardNuPag -> não inclui fatInterAberta sem conta
        final projCardFiltrado =
            FinancasDashboardLogic.computeAccountProjections(
              allTransactions: txs,
              contas: [contaNu, contaItau],
              selectedMonth: DateTime(2026, 12),
              selectedCartaoIds: {cardNuPag.id},
              cartoes: [cardNuPag, cardSemConta],
              faturasById: {
                fatNuParcial.id: fatNuParcial,
                fatInterAberta.id: fatInterAberta,
              },
            );
        expect(projCardFiltrado.faturasSemContaPagadora, 0.0);
        expect(projCardFiltrado.patrimonioProjetado, closeTo(300.0, 0.01));
      },
    );

    test(
      'Padrão de Gastos usa dataCompra no cartão, Horizonte exclui fatura paga e Termômetro/Evolução tratam estorno e pagamento',
      () {
        final contatosById = {for (final c in contatos) c.id: c};
        final fatPaga = FaturaModel(
          id: 'fat-pat-paga',
          userId: activeUserId,
          cartaoId: cardNu.id,
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 12, 3),
          dataVencimento: DateTime(2026, 12, 10), // quinta, Sem 2
          status: StatusFatura.paga.value,
          valorTotal: 200.0,
          valorPago: 200.0,
        );
        final fatAberta = FaturaModel(
          id: 'fat-pat-aberta',
          userId: activeUserId,
          cartaoId: cardInter.id,
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 12, 15),
          dataVencimento: DateTime(2026, 12, 22), // terça, Sem 4
          status: StatusFatura.aberta.value,
          valorTotal: 350.0,
        );

        final txs = [
          // Compra no Sábado 05/12 (Sem 1), fatura vence Quinta 10/12 (Sem 2)
          TransacaoModel(
            id: 'tx-sab-1',
            descricao: 'Jantar',
            valor: 200.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 10),
            dataCompra: DateTime(2026, 12, 5),
            cartaoCredito: cardNu,
            fatura: fatPaga,
            consolidada: false,
            divisoes: const [],
          ),
          // Compra no Sábado 19/12 (Sem 3), fatura vence Terça 22/12 (Sem 4)
          TransacaoModel(
            id: 'tx-sab-2',
            descricao: 'Cinema',
            valor: 350.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 22),
            dataCompra: DateTime(2026, 12, 19),
            cartaoCredito: cardInter,
            fatura: fatAberta,
            consolidada: false,
            divisoes: const [],
          ),
          // Estorno (receita) em fatura paga vs aberta
          TransacaoModel(
            id: 'tx-estorno-pago',
            descricao: 'Estorno Loja',
            valor: 80.0,
            tipo: 'receita',
            dataCompetencia: DateTime(2026, 12, 10),
            cartaoCredito: cardNu,
            fatura: fatPaga,
            consolidada: false,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'tx-estorno-aberto',
            descricao: 'Cashback',
            valor: 40.0,
            tipo: 'receita',
            dataCompetencia: DateTime(2026, 12, 22),
            cartaoCredito: cardInter,
            fatura: fatAberta,
            consolidada: false,
            divisoes: const [],
          ),
          // Pagamento fatura pela contaNu
          TransacaoModel(
            id: 'tx-pag-evo',
            descricao: 'Pagamento Fat Nu',
            valor: 200.0,
            tipo: TipoTransacao.pagamentoFatura.value,
            dataCompetencia: DateTime(2026, 12, 10),
            conta: contaNu,
            cartaoCredito: cardNu,
            fatura: fatPaga,
            consolidada: true,
            divisoes: const [],
          ),
        ];

        final faturasById = {fatPaga.id: fatPaga, fatAberta.id: fatAberta};

        // Spending pattern: sábado (index 5) recebe ambos os gastos
        final pattern = FinancasDashboardLogic.computeSpendingPattern(
          allTransactions: txs,
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          contatosById: contatosById,
          faturasById: faturasById,
        );
        expect(pattern.peakWeekday?.weekday, DateTime.saturday);
        expect(pattern.byWeekday[5].total, closeTo(550.0, 0.01));
        expect(pattern.byWeekday[3].total, 0.0); // Quinta do vencimento = 0
        expect(pattern.byWeekday[1].total, 0.0); // Terça do vencimento = 0
        expect(pattern.byMonthWeek[0].total, closeTo(200.0, 0.01)); // Sem 1
        expect(pattern.byMonthWeek[2].total, closeTo(350.0, 0.01)); // Sem 3

        // Installment horizon: apenas compra aberta (350) entra como avulsoPrevisto
        final horizon = FinancasDashboardLogic.computeInstallmentHorizon(
          allTransactions: txs,
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          contatosById: contatosById,
          faturasById: faturasById,
        );
        expect(horizon.months.first.valorAvulsoPrevisto, closeTo(350.0, 0.01));

        // Termômetro: estorno em fatura paga = efetivado (80), em aberta = previsto (40)
        final thermAll = FinancasDashboardLogic.computeMonthlyThermometer(
          allTransactions: txs,
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          contatosById: contatosById,
          faturasById: faturasById,
        );
        expect(thermAll.receitaEfetivada, closeTo(80.0, 0.01));
        expect(thermAll.receitaPrevista, closeTo(40.0, 0.01));

        final thermEfet = FinancasDashboardLogic.computeMonthlyThermometer(
          allTransactions: txs,
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          contatosById: contatosById,
          incluirPrevistas: false,
          faturasById: faturasById,
        );
        expect(thermEfet.receitaEfetivada, closeTo(80.0, 0.01));
        expect(thermEfet.receitaPrevista, 0.0);

        // Evolução Mensal filtrada por contaNu inclui pagamento_fatura (200)
        final evoConta = FinancasDashboardLogic.computeMonthlyEvolution(
          allTransactions: txs,
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          contatosById: contatosById,
          selectedContaIds: {contaNu.id},
          faturasById: faturasById,
        );
        expect(evoConta.points.last.despesas, closeTo(200.0, 0.01));

        // Evolução Mensal com contaNu + cardNu não duplica pagamento_fatura (200, não 400)
        final evoAmbos = FinancasDashboardLogic.computeMonthlyEvolution(
          allTransactions: txs,
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          contatosById: contatosById,
          selectedContaIds: {contaNu.id},
          selectedCartaoIds: {cardNu.id},
          faturasById: faturasById,
        );
        expect(evoAmbos.points.last.despesas, closeTo(200.0, 0.01));
      },
    );

    test(
      'Curva de saldo diário sem acúmulo parte de zero, preserva deltas do mês e suprime alerta de vale no caixa',
      () {
        final contatosById = {for (final c in contatos) c.id: c};
        final cardNuPag = cardNu.copyWith(contaPagamentoId: contaNu.id);
        final fatAberta = FaturaModel(
          id: 'fat-noacc-aberta',
          userId: activeUserId,
          cartaoId: cardNuPag.id,
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 12, 12),
          dataVencimento: DateTime(2026, 12, 20),
          valorTotal: 300.0,
        );
        final fatPaga = FaturaModel(
          id: 'fat-noacc-paga',
          userId: activeUserId,
          cartaoId: cardNuPag.id,
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 12, 3),
          dataVencimento: DateTime(2026, 12, 10),
          status: StatusFatura.paga.value,
          valorTotal: 400.0,
          valorPago: 400.0,
        );

        final txs = [
          // Mês anterior: +2000 (diferente de contaNu.saldoAtual = 1000, provando cálculo via histórico)
          TransacaoModel(
            id: 'noacc-prev-nov',
            descricao: 'Saldo Anterior Nov',
            valor: 2000.0,
            tipo: 'receita',
            dataCompetencia: DateTime(2026, 11, 20),
            conta: contaNu,
            consolidada: true,
            divisoes: const [],
          ),
          // Dia 5: -600 (no modo sem acúmulo fica -600, embora saldo acumulado anterior seja 2000)
          TransacaoModel(
            id: 'noacc-desp',
            descricao: 'Aluguel',
            valor: 600.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 5),
            conta: contaNu,
            consolidada: true,
            divisoes: const [],
          ),
          // Dia 10: -400 pagamento de fatura paga (compra no cartão não duplica)
          TransacaoModel(
            id: 'noacc-card-paga',
            descricao: 'Mercado',
            valor: 400.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 10),
            cartaoCredito: cardNuPag,
            fatura: fatPaga,
            consolidada: false,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'noacc-pag-paga',
            descricao: 'Pag Fatura',
            valor: 400.0,
            tipo: TipoTransacao.pagamentoFatura.value,
            dataCompetencia: DateTime(2026, 12, 10),
            conta: contaNu,
            cartaoCredito: cardNuPag,
            fatura: fatPaga,
            consolidada: true,
            divisoes: const [],
          ),
          // Dia 15: +1500 salário
          TransacaoModel(
            id: 'noacc-rec',
            descricao: 'Salário',
            valor: 1500.0,
            tipo: 'receita',
            dataCompetencia: DateTime(2026, 12, 15),
            conta: contaNu,
            consolidada: false,
            divisoes: const [],
          ),
          // Dia 20: -300 fatura aberta
          TransacaoModel(
            id: 'noacc-card-aberta',
            descricao: 'Compras',
            valor: 300.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 20),
            cartaoCredito: cardNuPag,
            fatura: fatAberta,
            consolidada: false,
            divisoes: const [],
          ),
        ];

        final snapNoAcc = FinancasDashboardLogic.buildSnapshot(
          allTransactions: txs,
          contas: [contaNu], // saldoAtual = 1000
          contatos: contatos,
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          cartoes: [cardNuPag],
          faturasById: {fatPaga.id: fatPaga, fatAberta.id: fatAberta},
          dailyBalanceAccumulate: false,
          referenceToday: DateTime(2026, 12, 11),
        );

        expect(snapNoAcc.dailyBalance.accumulatePreviousMonths, isFalse);
        expect(snapNoAcc.dailyBalance.saldoInicialMes, 0.0);
        expect(snapNoAcc.dailyBalance.points[4].saldo, closeTo(-600.0, 0.01));
        expect(snapNoAcc.dailyBalance.points[9].saldo, closeTo(-1000.0, 0.01));
        expect(snapNoAcc.dailyBalance.points[14].saldo, closeTo(500.0, 0.01));
        expect(snapNoAcc.dailyBalance.points[19].saldo, closeTo(200.0, 0.01));
        expect(snapNoAcc.dailyBalance.endingBalance, closeTo(200.0, 0.01));
        expect(snapNoAcc.dailyBalance.hasNegativeRisk, isTrue);
        // Não deve disparar cash_valley_negative quando está sem acúmulo
        expect(
          snapNoAcc.insights.any((i) => i.id == 'cash_valley_negative'),
          isFalse,
        );

        // Comparação com acumulado ativo: saldoInicialMes = 2000 das transações anteriores (ignora contaNu.saldoAtual = 1000)
        final curveAcc = FinancasDashboardLogic.computeDailyBalanceCurve(
          allTransactions: txs,
          contas: [contaNu],
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          contatosById: contatosById,
          cartoes: [cardNuPag],
          faturasById: {fatPaga.id: fatPaga, fatAberta.id: fatAberta},
          referenceToday: DateTime(2026, 12, 11),
        );
        expect(curveAcc.accumulatePreviousMonths, isTrue);
        expect(curveAcc.saldoInicialMes, closeTo(2000.0, 0.01));
        expect(curveAcc.endingBalance, closeTo(2200.0, 0.01));
      },
    );

    test(
      'Curva de saldo diário espelha a listagem de transações e ignora conta.saldoAtual divergente',
      () {
        final contatosById = {for (final c in contatos) c.id: c};
        final contaDivergenteNu = ContaModel(
          id: contaNu.id,
          name: contaNu.name,
          userId: activeUserId,
          saldoAtual: 9999.0,
        );
        final contaDivergenteItau = ContaModel(
          id: contaItau.id,
          name: contaItau.name,
          userId: activeUserId,
          saldoAtual: 8888.0,
        );

        final fatCard = FaturaModel(
          id: 'fat-par-1',
          userId: activeUserId,
          cartaoId: cardNu.id,
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 12, 3),
          dataVencimento: DateTime(2026, 12, 10),
          status: StatusFatura.paga.value,
          valorTotal: 150.0,
          valorPago: 150.0,
        );

        final txs = [
          // Nov/2026: +1200 na contaNu, -200 na contaNu (líquido +1000)
          TransacaoModel(
            id: 'par-nov-1',
            descricao: 'Salário Nov',
            valor: 1200.0,
            tipo: 'receita',
            dataCompetencia: DateTime(2026, 11, 5),
            conta: contaDivergenteNu,
            consolidada: true,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'par-nov-2',
            descricao: 'Luz Nov',
            valor: 200.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 11, 18),
            conta: contaDivergenteNu,
            consolidada: true,
            divisoes: const [],
          ),
          // Nov/2026: transferência de saída de 300 (contaNu -> contaItau)
          TransacaoModel(
            id: 'par-nov-3',
            descricao: 'Transf Nov',
            valor: 300.0,
            tipo: 'transferencia',
            dataCompetencia: DateTime(2026, 11, 25),
            conta: contaDivergenteNu,
            contaDestino: contaDivergenteItau,
            consolidada: true,
            divisoes: const [],
          ),
          // Dez/2026 dia 5: +500 na contaNu
          TransacaoModel(
            id: 'par-dec-1',
            descricao: 'Bônus Dez',
            valor: 500.0,
            tipo: 'receita',
            dataCompetencia: DateTime(2026, 12, 5),
            conta: contaDivergenteNu,
            consolidada: true,
            divisoes: const [],
          ),
          // Dez/2026 dia 10: compra no cartão (150) + pagamento_fatura (150)
          TransacaoModel(
            id: 'par-dec-2',
            descricao: 'Farmácia',
            valor: 150.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 10),
            cartaoCredito: cardNu,
            fatura: fatCard,
            consolidada: false,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'par-dec-3',
            descricao: 'Pagamento Fatura',
            valor: 150.0,
            tipo: TipoTransacao.pagamentoFatura.value,
            dataCompetencia: DateTime(2026, 12, 10),
            conta: contaDivergenteNu,
            cartaoCredito: cardNu,
            fatura: fatCard,
            consolidada: true,
            divisoes: const [],
          ),
          // Dez/2026 dia 15: transferência prevista de saída 100 (contaNu -> contaItau)
          TransacaoModel(
            id: 'par-dec-4',
            descricao: 'Reserva Dez',
            valor: 100.0,
            tipo: 'transferencia',
            dataCompetencia: DateTime(2026, 12, 15),
            conta: contaDivergenteNu,
            contaDestino: contaDivergenteItau,
            consolidada: false,
            divisoes: const [],
          ),
        ];

        // 1) Visão global: saldoInicialMes = +1200 - 200 = 1000 (transf interna neutra)
        // Dia 5: 1500, Dia 10: 1350 (-150 compra cartão; pag neutro), Dia 15: 1350
        final globalCurve = FinancasDashboardLogic.computeDailyBalanceCurve(
          allTransactions: txs,
          contas: [contaDivergenteNu, contaDivergenteItau],
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          contatosById: contatosById,
          cartoes: [cardNu],
          faturasById: {fatCard.id: fatCard},
          referenceToday: DateTime(2026, 12, 12),
        );
        expect(globalCurve.saldoInicialMes, closeTo(1000.0, 0.01));
        expect(globalCurve.points[4].saldo, closeTo(1500.0, 0.01));
        expect(globalCurve.points[9].saldo, closeTo(1350.0, 0.01));
        expect(globalCurve.endingBalance, closeTo(1350.0, 0.01));

        // 2) Filtrado por contaNu:
        // Nov: +1200 - 200 - 300 = 700
        // Dez: dia 5 (+500 -> 1200), dia 10 (-150 pag fatura -> 1050), dia 15 (-100 transf -> 950)
        final nuCurve = FinancasDashboardLogic.computeDailyBalanceCurve(
          allTransactions: txs,
          contas: [contaDivergenteNu, contaDivergenteItau],
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          contatosById: contatosById,
          selectedContaIds: {contaDivergenteNu.id},
          cartoes: [cardNu],
          faturasById: {fatCard.id: fatCard},
          referenceToday: DateTime(2026, 12, 12),
        );
        expect(nuCurve.saldoInicialMes, closeTo(700.0, 0.01));
        expect(nuCurve.points[4].saldo, closeTo(1200.0, 0.01));
        expect(nuCurve.points[9].saldo, closeTo(1050.0, 0.01));
        expect(nuCurve.points[14].saldo, closeTo(950.0, 0.01));
        expect(nuCurve.endingBalance, closeTo(950.0, 0.01));

        // 3) Filtrado por contaNu com incluirPrevistas = false (ignora transf prevista do dia 15)
        final nuRealizedCurve = FinancasDashboardLogic.computeDailyBalanceCurve(
          allTransactions: txs,
          contas: [contaDivergenteNu, contaDivergenteItau],
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          contatosById: contatosById,
          incluirPrevistas: false,
          selectedContaIds: {contaDivergenteNu.id},
          cartoes: [cardNu],
          faturasById: {fatCard.id: fatCard},
          referenceToday: DateTime(2026, 12, 12),
        );
        expect(nuRealizedCurve.saldoInicialMes, closeTo(700.0, 0.01));
        expect(nuRealizedCurve.endingBalance, closeTo(1050.0, 0.01));
      },
    );

    test(
      'Rigidez do orçamento acompanha transferências e pagamento de fatura igual ao Termômetro do Mês',
      () {
        final contaPoupanca = ContaModel(
          id: 'acc-3',
          name: 'Poupança',
          userId: activeUserId,
          saldoAtual: 0.0,
        );
        final fatAberta = FaturaModel(
          id: 'fat-rig-1',
          userId: activeUserId,
          cartaoId: cardNu.id,
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 12, 3),
          dataVencimento: DateTime(2026, 12, 10),
          status: StatusFatura.aberta.value,
          valorTotal: 200.0,
        );

        final txs = [
          // Receita na contaNu: +3000
          TransacaoModel(
            id: 'rig-rec',
            descricao: 'Salário',
            valor: 3000.0,
            tipo: 'receita',
            dataCompetencia: DateTime(2026, 12, 5),
            conta: contaNu,
            consolidada: true,
            divisoes: const [],
          ),
          // Despesa fixa na contaNu: -1000
          TransacaoModel(
            id: 'rig-fixo',
            descricao: 'Aluguel',
            valor: 1000.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 6),
            conta: contaNu,
            consolidada: true,
            recorrencia: TransacaoRecorrenciaModel(
              id: 'rec-rig-1',
              tipoRecorrencia: 'mês',
              frequencia: 1,
            ),
            divisoes: const [],
          ),
          // Transferência de saída avulsa de R$ 100 (contaNu -> contaPoupanca, não selecionada)
          TransacaoModel(
            id: 'rig-transf-out',
            descricao: 'Aporte Poupança',
            valor: 100.0,
            tipo: 'transferencia',
            dataCompetencia: DateTime(2026, 12, 8),
            conta: contaNu,
            contaDestino: contaPoupanca,
            consolidada: true,
            divisoes: const [],
          ),
          // Transferência de saída recorrente/fixa prevista de R$ 150 (contaNu -> contaPoupanca)
          TransacaoModel(
            id: 'rig-transf-fixa',
            descricao: 'Reserva Mensal',
            valor: 150.0,
            tipo: 'transferencia',
            dataCompetencia: DateTime(2026, 12, 12),
            conta: contaNu,
            contaDestino: contaPoupanca,
            consolidada: false,
            recorrencia: TransacaoRecorrenciaModel(
              id: 'rec-rig-2',
              tipoRecorrencia: 'mês',
              frequencia: 1,
            ),
            divisoes: const [],
          ),
          // Transferência de entrada de R$ 250 (contaPoupanca -> contaNu)
          TransacaoModel(
            id: 'rig-transf-in',
            descricao: 'Resgate',
            valor: 250.0,
            tipo: 'transferencia',
            dataCompetencia: DateTime(2026, 12, 14),
            conta: contaPoupanca,
            contaDestino: contaNu,
            consolidada: true,
            divisoes: const [],
          ),
          // Transferência interna entre duas contas selecionadas (contaNu -> contaItau): neutra
          TransacaoModel(
            id: 'rig-transf-int',
            descricao: 'Entre Selecionadas',
            valor: 500.0,
            tipo: 'transferencia',
            dataCompetencia: DateTime(2026, 12, 15),
            conta: contaNu,
            contaDestino: contaItau,
            consolidada: true,
            divisoes: const [],
          ),
          // Pagamento de fatura saindo de contaNu (cartão não selecionado): -200
          TransacaoModel(
            id: 'rig-pag-fat',
            descricao: 'Fatura Nubank',
            valor: 200.0,
            tipo: TipoTransacao.pagamentoFatura.value,
            dataCompetencia: DateTime(2026, 12, 18),
            conta: contaNu,
            cartaoCredito: cardNu,
            fatura: fatAberta,
            consolidada: false,
            divisoes: const [],
          ),
        ];

        // Com incluirPrevistas = true e filtro {contaNu, contaItau}:
        // Receitas = 3000 + 250 = 3250
        // Despesas = 1000 (fixo) + 150 (transf fixa) + 100 (transf avulsa) + 200 (pag fatura variável) = 1450
        // Resultado = 3250 - 1450 = 1800
        final snapPrev = FinancasDashboardLogic.buildSnapshot(
          allTransactions: txs,
          contas: [contaNu, contaItau, contaPoupanca],
          contatos: contatos,
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          selectedContaIds: {contaNu.id, contaItau.id},
          cartoes: [cardNu],
          faturasById: {fatAberta.id: fatAberta},
        );

        expect(
          snapPrev.budgetRigidity.totalReceitas,
          closeTo(snapPrev.thermometer.receitaTotal, 0.01),
        );
        expect(
          snapPrev.budgetRigidity.totalDespesas,
          closeTo(snapPrev.thermometer.despesaTotal, 0.01),
        );
        expect(
          snapPrev.budgetRigidity.margemLivreParaVariaveis -
              snapPrev.budgetRigidity.valorVariavel,
          closeTo(snapPrev.thermometer.resultadoProjetado, 0.01),
        );
        expect(snapPrev.budgetRigidity.valorFixo, closeTo(1150.0, 0.01));
        expect(snapPrev.budgetRigidity.countFixo, 2);
        expect(snapPrev.budgetRigidity.valorVariavel, closeTo(300.0, 0.01));
        expect(snapPrev.budgetRigidity.countVariavel, 2);

        // Com incluirPrevistas = false:
        // Receitas = 3250; Despesas = 1000 + 100 = 1100; Resultado = 2150
        final snapReal = FinancasDashboardLogic.buildSnapshot(
          allTransactions: txs,
          contas: [contaNu, contaItau, contaPoupanca],
          contatos: contatos,
          selectedMonth: DateTime(2026, 12),
          activeUserId: activeUserId,
          incluirPrevistas: false,
          selectedContaIds: {contaNu.id, contaItau.id},
          cartoes: [cardNu],
          faturasById: {fatAberta.id: fatAberta},
        );

        expect(
          snapReal.budgetRigidity.totalReceitas,
          closeTo(snapReal.thermometer.receitaTotal, 0.01),
        );
        expect(
          snapReal.budgetRigidity.totalDespesas,
          closeTo(snapReal.thermometer.despesaTotal, 0.01),
        );
        expect(
          snapReal.budgetRigidity.margemLivreParaVariaveis -
              snapReal.budgetRigidity.valorVariavel,
          closeTo(snapReal.thermometer.resultadoProjetado, 0.01),
        );
        expect(snapReal.budgetRigidity.valorFixo, closeTo(1000.0, 0.01));
        expect(snapReal.budgetRigidity.valorVariavel, closeTo(100.0, 0.01));
      },
    );
  });
}
