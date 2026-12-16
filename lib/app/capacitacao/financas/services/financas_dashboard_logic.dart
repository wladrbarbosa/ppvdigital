import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/recorrencia_service.dart';
import 'package:ppvdigital/design_system/app_colors.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/contato_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/util.dart';

/// Classificação estrutural de uma despesa para análise de rigidez orçamentária.
enum NaturezaGasto {
  fixo('Fixo'),
  parcelado('Parcelado'),
  variavel('Variável');

  NaturezaGasto(this.label);
  final String label;
}

/// Severidade visual de um insight automático no dashboard.
enum InsightSeverity { error, warning, success, info }

/// Insight textual acionável derivado automaticamente das métricas financeiras.
class DashboardInsight {
  const DashboardInsight({
    required this.id,
    required this.severity,
    required this.title,
    required this.description,
    required this.iconName,
    required this.tooltip,
  });

  final String id;
  final InsightSeverity severity;
  final String title;
  final String description;
  final String iconName;
  final String tooltip;
}

/// Dados do termômetro mensal de receitas e despesas (efetivadas vs previstas).
class MonthlyThermometerData {
  const MonthlyThermometerData({
    required this.receitaEfetivada,
    required this.receitaPrevista,
    required this.despesaEfetivada,
    required this.despesaPrevista,
  });

  final double receitaEfetivada;
  final double receitaPrevista;
  final double despesaEfetivada;
  final double despesaPrevista;

  double get receitaTotal => receitaEfetivada + receitaPrevista;
  double get despesaTotal => despesaEfetivada + despesaPrevista;
  double get resultadoEfetivado => receitaEfetivada - despesaEfetivada;
  double get resultadoProjetado => receitaTotal - despesaTotal;

  double get taxaPoupancaEfetivada => receitaEfetivada > 0
      ? (resultadoEfetivado / receitaEfetivada) * 100.0
      : 0.0;

  double get taxaPoupancaProjetada =>
      receitaTotal > 0 ? (resultadoProjetado / receitaTotal) * 100.0 : 0.0;

  double get percentualComprometido => receitaTotal > 0
      ? (despesaTotal / receitaTotal) * 100.0
      : (despesaTotal > 0 ? 100.0 : 0.0);
}

/// Ponto diário da curva de saldo do mês.
class DailyBalancePoint {
  const DailyBalancePoint({
    required this.day,
    required this.date,
    required this.saldo,
    required this.isProjected,
    required this.hasTransactions,
  });

  final int day;
  final DateTime date;
  final double saldo;
  final bool isProjected;
  final bool hasTransactions;
}

/// Série completa de saldo diário e detecção de vale de caixa.
class DailyBalanceCurveData {
  const DailyBalanceCurveData({
    required this.points,
    required this.saldoInicialMes,
    required this.endingBalance,
    required this.minPoint,
    required this.maxPoint,
    required this.hasNegativeRisk,
    required this.todayDayIndex,
    required this.isShareOnlyFlow,
    this.isCardOnlyFlow = false,
    this.accumulatePreviousMonths = true,
  });

  final List<DailyBalancePoint> points;
  final double saldoInicialMes;
  final double endingBalance;
  final DailyBalancePoint? minPoint;
  final DailyBalancePoint? maxPoint;
  final bool hasNegativeRisk;
  final int? todayDayIndex;
  final bool isShareOnlyFlow;
  final bool isCardOnlyFlow;
  final bool accumulatePreviousMonths;
}

/// Item consolidado de gasto por categoria com variação histórica.
class CategoryBreakdownItem {
  const CategoryBreakdownItem({
    required this.categoryId,
    required this.name,
    required this.icone,
    required this.color,
    required this.valor,
    required this.percentual,
    required this.transactionCount,
    required this.valorMesAnterior,
    required this.mediaUltimos3Meses,
    required this.deltaPercentualVsMesAnterior,
    required this.deltaPercentualVsMedia3m,
  });

  final String categoryId;
  final String name;
  final String? icone;
  final Color color;
  final double valor;
  final double percentual;
  final int transactionCount;
  final double valorMesAnterior;
  final double mediaUltimos3Meses;
  final double? deltaPercentualVsMesAnterior;
  final double? deltaPercentualVsMedia3m;
}

/// Quebra completa de despesas por categoria e comparação Bruto vs Minha Cota.
class CategoryBreakdownData {
  const CategoryBreakdownData({
    required this.items,
    required this.totalDespesas,
    required this.totalDespesasBruto,
    required this.totalDespesasMinhaCota,
  });

  final List<CategoryBreakdownItem> items;
  final double totalDespesas;
  final double totalDespesasBruto;
  final double totalDespesasMinhaCota;

  double get economiaPorDivisoes =>
      (totalDespesasBruto - totalDespesasMinhaCota).clamp(0.0, double.infinity);
}

/// Composição do orçamento entre despesas fixas, parceladas e variáveis.
class BudgetRigidityData {
  const BudgetRigidityData({
    required this.valorFixo,
    required this.countFixo,
    required this.pctFixo,
    required this.valorParcelado,
    required this.countParcelado,
    required this.pctParcelado,
    required this.valorVariavel,
    required this.countVariavel,
    required this.pctVariavel,
    required this.totalDespesas,
    required this.totalReceitas,
    required this.comprometimentoFixoEParceladoSobreReceita,
    required this.margemLivreParaVariaveis,
  });

  final double valorFixo;
  final int countFixo;
  final double pctFixo;
  final double valorParcelado;
  final int countParcelado;
  final double pctParcelado;
  final double valorVariavel;
  final int countVariavel;
  final double pctVariavel;
  final double totalDespesas;
  final double totalReceitas;
  final double comprometimentoFixoEParceladoSobreReceita;
  final double margemLivreParaVariaveis;
}

/// Ponto mensal da série histórica de evolução financeira.
class MonthlyEvolutionPoint {
  const MonthlyEvolutionPoint({
    required this.month,
    required this.label,
    required this.receitas,
    required this.despesas,
    required this.saldoLiquido,
  });

  final DateTime month;
  final String label;
  final double receitas;
  final double despesas;
  final double saldoLiquido;
}

/// Série histórica de evolução (6 ou 12 meses) com médias e extremos.
class MonthlyEvolutionData {
  const MonthlyEvolutionData({
    required this.points,
    required this.mediaReceitas,
    required this.mediaDespesas,
    required this.mediaSaldoLiquido,
    required this.mesesPositivos,
    required this.mesesComDados,
    required this.mesMaiorDespesa,
    required this.mesMenorDespesa,
  });

  final List<MonthlyEvolutionPoint> points;
  final double mediaReceitas;
  final double mediaDespesas;
  final double mediaSaldoLiquido;
  final int mesesPositivos;
  final int mesesComDados;
  final MonthlyEvolutionPoint? mesMaiorDespesa;
  final MonthlyEvolutionPoint? mesMenorDespesa;
}

/// Ponto futuro de comprometimento por natureza de gasto.
class HorizonMonthPoint {
  const HorizonMonthPoint({
    required this.month,
    required this.label,
    required this.valorFixo,
    required this.valorParcelado,
    required this.valorAvulsoPrevisto,
  });

  final DateTime month;
  final String label;
  final double valorFixo;
  final double valorParcelado;
  final double valorAvulsoPrevisto;

  double get total => valorFixo + valorParcelado + valorAvulsoPrevisto;
}

/// Evento de encerramento de parcelamento que libera orçamento no mês seguinte.
class InstallmentReliefEvent {
  const InstallmentReliefEvent({
    required this.reliefMonth,
    required this.valorLiberado,
    required this.descricoesEncerradas,
  });

  final DateTime reliefMonth;
  final double valorLiberado;
  final List<String> descricoesEncerradas;
}

/// Horizonte futuro de comprometimento e alívio de parcelas.
class InstallmentHorizonData {
  const InstallmentHorizonData({
    required this.months,
    required this.reliefEvents,
  });

  final List<HorizonMonthPoint> months;
  final List<InstallmentReliefEvent> reliefEvents;

  InstallmentReliefEvent? get proximoAlivio =>
      reliefEvents.isNotEmpty ? reliefEvents.first : null;
}

/// Gasto variável agrupado por dia da semana (1=Seg .. 7=Dom).
class WeekdaySpendingItem {
  const WeekdaySpendingItem({
    required this.weekday,
    required this.label,
    required this.total,
    required this.count,
    required this.mediaPorOcorrencia,
  });

  final int weekday;
  final String label;
  final double total;
  final int count;
  final double mediaPorOcorrencia;
}

/// Gasto variável agrupado por semana do mês (Sem 1 .. Sem 4).
class MonthWeekSpendingItem {
  const MonthWeekSpendingItem({
    required this.weekIndex,
    required this.label,
    required this.total,
    required this.percentual,
    required this.count,
  });

  final int weekIndex;
  final String label;
  final double total;
  final double percentual;
  final int count;
}

/// Padrão temporal de gastos variáveis (excluindo fixos e parcelados).
class SpendingPatternData {
  const SpendingPatternData({
    required this.byWeekday,
    required this.byMonthWeek,
    required this.totalVariavel,
    required this.weekendSharePct,
    required this.peakWeekday,
    required this.peakWeek,
    required this.windowMonths,
  });

  final List<WeekdaySpendingItem> byWeekday;
  final List<MonthWeekSpendingItem> byMonthWeek;
  final double totalVariavel;
  final double weekendSharePct;
  final WeekdaySpendingItem? peakWeekday;
  final MonthWeekSpendingItem? peakWeek;
  final int windowMonths;
}

/// Projeção de saldo para uma conta individual no mês selecionado.
class AccountProjectionItem {
  const AccountProjectionItem({
    required this.conta,
    required this.saldoAtual,
    required this.impactoPrevistoMes,
    required this.saldoProjetado,
    required this.deficitProjetado,
    required this.emRisco,
  });

  final ContaModel conta;
  final double saldoAtual;
  final double impactoPrevistoMes;
  final double saldoProjetado;
  final double deficitProjetado;
  final bool emRisco;
}

/// Consolidação de saldo atual vs projetado de todas as contas filtradas.
class AccountProjectionData {
  const AccountProjectionData({
    required this.items,
    required this.patrimonioAtual,
    required this.patrimonioProjetado,
    required this.contasEmRisco,
    this.faturasSemContaPagadora = 0.0,
  });

  final List<AccountProjectionItem> items;
  final double patrimonioAtual;
  final double patrimonioProjetado;
  final List<AccountProjectionItem> contasEmRisco;
  final double faturasSemContaPagadora;
}

/// Saldo pendente (a receber vs a pagar) com um contato específico.
class ContactBalanceItem {
  const ContactBalanceItem({
    required this.contato,
    required this.aReceber,
    required this.aPagar,
    required this.saldoLiquido,
    required this.pendingCount,
  });

  final ContatoModel contato;
  final double aReceber;
  final double aPagar;
  final double saldoLiquido;
  final int pendingCount;
}

/// Balanço consolidado de acertos em aberto com contatos terceiros.
class ContactsBalanceData {
  const ContactsBalanceData({
    required this.items,
    required this.totalAReceber,
    required this.totalAPagar,
    required this.saldoLiquidoTotal,
    required this.aReceberNoMes,
    required this.dependenciaReembolsoPct,
    required this.allOpenMode,
  });

  final List<ContactBalanceItem> items;
  final double totalAReceber;
  final double totalAPagar;
  final double saldoLiquidoTotal;
  final double aReceberNoMes;
  final double dependenciaReembolsoPct;
  final bool allOpenMode;
}

/// Snapshot completo e imutável com todos os 9 blocos analíticos e insights.
class FinancasDashboardSnapshot {
  const FinancasDashboardSnapshot({
    required this.thermometer,
    required this.dailyBalance,
    required this.categoryBreakdown,
    required this.budgetRigidity,
    required this.monthlyEvolution,
    required this.installmentHorizon,
    required this.spendingPattern,
    required this.accountProjection,
    required this.contactsBalance,
    required this.insights,
  });

  final MonthlyThermometerData thermometer;
  final DailyBalanceCurveData dailyBalance;
  final CategoryBreakdownData categoryBreakdown;
  final BudgetRigidityData budgetRigidity;
  final MonthlyEvolutionData monthlyEvolution;
  final InstallmentHorizonData installmentHorizon;
  final SpendingPatternData spendingPattern;
  final AccountProjectionData accountProjection;
  final ContactsBalanceData contactsBalance;
  final List<DashboardInsight> insights;
}

/// Motor puro e offline-first de cálculos e geração de insights do Dashboard Financeiro.
abstract final class FinancasDashboardLogic {
  static final RegExp _parcelRegex = RegExp(
    r'^(.*?)\s*\(Parcela\s+(\d+)/(\d+)\)$',
  );

  static const List<String> _shortMonthsPt = [
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ];

  static const List<String> _weekdayLabelsPt = [
    'Seg',
    'Ter',
    'Qua',
    'Qui',
    'Sex',
    'Sáb',
    'Dom',
  ];

  static String formatShortMonth(DateTime month) {
    final m = month.month.clamp(1, 12);
    return _shortMonthsPt[m - 1];
  }

  static String formatShortMonthYear(DateTime month) {
    final yr = (month.year % 100).toString().padLeft(2, '0');
    return '${formatShortMonth(month)}/$yr';
  }

  static DateTime _monthStart(DateTime dt) => DateTime(dt.year, dt.month);

  static DateTime _dayOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Classifica a natureza de uma transação em Fixo, Parcelado ou Variável.
  ///
  /// Recorrências indeterminadas possuem `totalParcelas == null` (mesmo quando
  /// `fimRecorrencia` guarda o horizonte da esteira de 24 meses), sendo
  /// classificadas como [NaturezaGasto.fixo].
  static NaturezaGasto classifyNatureza(TransacaoModel t) {
    final match = _parcelRegex.firstMatch(t.descricao);
    final int? totalFromDesc = match != null
        ? int.tryParse(match.group(3)!)
        : null;

    if (t.recorrencia != null) {
      final int? totalP = t.recorrencia!.totalParcelas;
      if ((totalP != null && totalP > 1) ||
          (totalFromDesc != null && totalFromDesc > 1)) {
        return NaturezaGasto.parcelado;
      }
      return NaturezaGasto.fixo;
    }

    if (totalFromDesc != null && totalFromDesc > 1) {
      return NaturezaGasto.parcelado;
    }
    return NaturezaGasto.variavel;
  }

  /// Identifica transações de reembolso automático geradas para terceiros.
  static bool isReembolsoTerceiro(TransacaoModel t) {
    return t.descricao.startsWith('Reembolso:') &&
        (t.devedorContato != null || t.credorContato != null);
  }

  /// Calcula o valor efetivo da transação considerando o modo "Minha Cota".
  static double effectiveValor(
    TransacaoModel t, {
    required bool minhaCotaOnly,
    required String activeUserId,
    required Map<String, ContatoModel> contatosById,
  }) {
    if (!minhaCotaOnly || t.divisoes.isEmpty) {
      return t.valor;
    }
    final double totalPeso = t.divisoes.fold(0.0, (sum, d) => sum + d.peso);
    if (totalPeso <= 0 || activeUserId.isEmpty) {
      return 0.0;
    }
    double userPeso = 0.0;
    for (final div in t.divisoes) {
      final contato = contatosById[div.contatoResponsavel];
      if (contato != null && contato.userId == activeUserId) {
        userPeso += div.peso;
      }
    }
    return t.valor * (userPeso / totalPeso);
  }

  /// Verifica se a transação pertence às contas ou cartões selecionados.
  static bool matchesSelectedContas(
    TransacaoModel t,
    Set<String> selectedContaIds, {
    Set<String> selectedCartaoIds = const {},
  }) {
    if (selectedContaIds.isEmpty && selectedCartaoIds.isEmpty) return true;

    bool contaMatch = false;
    if (selectedContaIds.isNotEmpty) {
      if (t.tipo == 'transferencia') {
        final bool origemSel =
            t.conta != null && selectedContaIds.contains(t.conta!.id);
        final bool destinoSel =
            t.contaDestino != null &&
            selectedContaIds.contains(t.contaDestino!.id);
        contaMatch = origemSel || destinoSel;
      } else {
        contaMatch = t.conta != null && selectedContaIds.contains(t.conta!.id);
      }
    }

    bool cartaoMatch = false;
    if (selectedCartaoIds.isNotEmpty) {
      cartaoMatch =
          t.isCartaoCredito && selectedCartaoIds.contains(t.cartaoCredito!.id);
    }

    return contaMatch || cartaoMatch;
  }

  static FaturaModel? _resolveFatura(
    TransacaoModel t,
    Map<String, FaturaModel> faturasById,
  ) {
    final ref = t.fatura;
    if (ref == null) return null;
    return faturasById[ref.id] ?? ref;
  }

  static CartaoCreditoModel? _resolveCartao(
    TransacaoModel t,
    Map<String, CartaoCreditoModel> cartoesById,
  ) {
    final String? cardId =
        (t.cartaoCredito != null && t.cartaoCredito!.id.isNotEmpty)
        ? t.cartaoCredito!.id
        : (t.fatura != null && t.fatura!.cartaoId.isNotEmpty
              ? t.fatura!.cartaoId
              : null);
    if (cardId == null) return t.cartaoCredito;
    return cartoesById[cardId] ?? t.cartaoCredito;
  }

  static bool _isCardSelectedOrLinkedToConta(
    TransacaoModel t, {
    required Set<String> selectedContaIds,
    required Set<String> selectedCartaoIds,
    required Map<String, CartaoCreditoModel> cartoesById,
  }) {
    final cartao = _resolveCartao(t, cartoesById);
    final String? cardId = cartao?.id;
    if (selectedCartaoIds.isNotEmpty) {
      return cardId != null && selectedCartaoIds.contains(cardId);
    }
    if (selectedContaIds.isEmpty) {
      return true;
    }
    final String? contaPagId = cartao?.contaPagamentoId;
    return contaPagId != null && selectedContaIds.contains(contaPagId);
  }

  static double _bankCashImpact(
    TransacaoModel t,
    Set<String> targetContaIds,
  ) {
    if (t.isCartaoCredito || targetContaIds.isEmpty) return 0.0;
    if (t.tipo == 'receita') {
      return (t.conta != null && targetContaIds.contains(t.conta!.id))
          ? t.valor
          : 0.0;
    }
    if (t.tipo == 'despesa' || t.isPagamentoFatura) {
      return (t.conta != null && targetContaIds.contains(t.conta!.id))
          ? -t.valor
          : 0.0;
    }
    if (t.tipo == 'transferencia') {
      double delta = 0.0;
      if (t.conta != null && targetContaIds.contains(t.conta!.id)) {
        delta -= t.valor;
      }
      if (t.contaDestino != null &&
          targetContaIds.contains(t.contaDestino!.id)) {
        delta += t.valor;
      }
      return delta;
    }
    return 0.0;
  }

  static double Function(TransacaoModel t) _buildUnscheduledUnpaidFractionFn({
    required List<TransacaoModel> allTransactions,
    required Map<String, FaturaModel> faturasById,
    required Map<String, double> scheduledPaymentsByFatura,
  }) {
    final Map<String, double> netCardTotalByFatura = {};
    final Map<String, double> consolidatedPaymentsByFatura = {};

    for (final t in allTransactions) {
      final fid = t.fatura?.id;
      if (fid == null || fid.isEmpty) continue;
      if (t.isCartaoCredito) {
        if (t.tipo == 'despesa') {
          netCardTotalByFatura[fid] =
              (netCardTotalByFatura[fid] ?? 0.0) + t.valor;
        } else if (t.tipo == 'receita') {
          netCardTotalByFatura[fid] =
              (netCardTotalByFatura[fid] ?? 0.0) - t.valor;
        }
      } else if (t.isPagamentoFatura && t.consolidada) {
        consolidatedPaymentsByFatura[fid] =
            (consolidatedPaymentsByFatura[fid] ?? 0.0) + t.valor;
      }
    }

    return (TransacaoModel t) {
      final ref = t.fatura;
      if (ref == null || ref.id.isEmpty) return 1.0;
      final fid = ref.id;
      final resolved = faturasById[fid] ?? ref;
      if (resolved.statusEnum == StatusFatura.paga) return 0.0;

      final double netTx = netCardTotalByFatura[fid] ?? 0.0;
      final double effectiveTotal = resolved.valorTotal > 0
          ? resolved.valorTotal
          : netTx;
      if (effectiveTotal <= 0) {
        return netTx > 0 ? 1.0 : 0.0;
      }
      final double effectivePaid = resolved.valorPago > 0
          ? resolved.valorPago
          : (consolidatedPaymentsByFatura[fid] ?? 0.0);
      final double scheduled = scheduledPaymentsByFatura[fid] ?? 0.0;
      return ((effectiveTotal - effectivePaid - scheduled) / effectiveTotal)
          .clamp(0.0, 1.0);
    };
  }

  static double _cardPaidFraction(
    TransacaoModel t,
    Map<String, FaturaModel> faturasById,
  ) {
    final fatura = _resolveFatura(t, faturasById);
    if (fatura == null) return 0.0;
    switch (fatura.statusEnum) {
      case StatusFatura.paga:
        return 1.0;
      case StatusFatura.parcial:
        if (fatura.valorTotal <= 0) return 0.0;
        return (fatura.valorPago / fatura.valorTotal).clamp(0.0, 1.0);
      case StatusFatura.aberta:
      case StatusFatura.fechada:
        return 0.0;
    }
  }

  static double _impactoTransacao(
    TransacaoModel t, {
    required bool minhaCotaOnly,
    required String activeUserId,
    required Map<String, ContatoModel> contatosById,
    required Set<String> selectedContaIds,
    Set<String> selectedCartaoIds = const {},
  }) {
    final double val = effectiveValor(
      t,
      minhaCotaOnly: minhaCotaOnly,
      activeUserId: activeUserId,
      contatosById: contatosById,
    );
    if (t.tipo == 'receita') return val;
    if (t.tipo == 'despesa') return -val;
    if (t.isPagamentoFatura) {
      if (minhaCotaOnly || selectedContaIds.isEmpty) return 0.0;
      final bool contaSel =
          t.conta != null && selectedContaIds.contains(t.conta!.id);
      final String? pagCartaoId =
          (t.cartaoCredito != null && t.cartaoCredito!.id.isNotEmpty)
          ? t.cartaoCredito!.id
          : (t.fatura != null && t.fatura!.cartaoId.isNotEmpty
                ? t.fatura!.cartaoId
                : null);
      final bool cartaoSel =
          pagCartaoId != null && selectedCartaoIds.contains(pagCartaoId);
      if (contaSel && !cartaoSel) {
        return -val;
      }
      return 0.0;
    }
    if (t.tipo == 'transferencia') {
      if (minhaCotaOnly || selectedContaIds.isEmpty) return 0.0;
      final bool origemSel =
          t.conta != null && selectedContaIds.contains(t.conta!.id);
      final bool destinoSel =
          t.contaDestino != null &&
          selectedContaIds.contains(t.contaDestino!.id);
      if (origemSel && !destinoSel) return -val;
      if (destinoSel && !origemSel) return val;
    }
    return 0.0;
  }

  static bool _shouldIncludeInFluxo(
    TransacaoModel t, {
    required bool minhaCotaOnly,
    required Set<String> selectedContaIds,
    Set<String> selectedCartaoIds = const {},
  }) {
    if (!matchesSelectedContas(
      t,
      selectedContaIds,
      selectedCartaoIds: selectedCartaoIds,
    )) {
      return false;
    }
    if (minhaCotaOnly && isReembolsoTerceiro(t)) return false;
    return true;
  }

  /// Constrói o snapshot completo do dashboard para o mês e filtros informados.
  static FinancasDashboardSnapshot buildSnapshot({
    required List<TransacaoModel> allTransactions,
    required List<ContaModel> contas,
    required List<ContatoModel> contatos,
    required DateTime selectedMonth,
    required String activeUserId,
    bool minhaCotaOnly = false,
    bool incluirPrevistas = true,
    Set<String> selectedContaIds = const {},
    Set<String> selectedCartaoIds = const {},
    List<CartaoCreditoModel> cartoes = const [],
    Map<String, FaturaModel> faturasById = const {},
    int evolutionMonths = 6,
    int horizonMonths = 6,
    int spendingWindowMonths = 1,
    bool contactsAllOpen = true,
    bool dailyBalanceAccumulate = true,
    DateTime? referenceToday,
  }) {
    final Map<String, ContatoModel> contatosById = {
      for (final c in contatos) c.id: c,
    };
    final DateTime month = _monthStart(selectedMonth);
    final DateTime today = _dayOnly(referenceToday ?? DateTime.now());

    final thermometer = computeMonthlyThermometer(
      allTransactions: allTransactions,
      selectedMonth: month,
      activeUserId: activeUserId,
      contatosById: contatosById,
      minhaCotaOnly: minhaCotaOnly,
      incluirPrevistas: incluirPrevistas,
      selectedContaIds: selectedContaIds,
      selectedCartaoIds: selectedCartaoIds,
      faturasById: faturasById,
    );

    final dailyBalance = computeDailyBalanceCurve(
      allTransactions: allTransactions,
      contas: contas,
      selectedMonth: month,
      activeUserId: activeUserId,
      contatosById: contatosById,
      minhaCotaOnly: minhaCotaOnly,
      incluirPrevistas: incluirPrevistas,
      selectedContaIds: selectedContaIds,
      selectedCartaoIds: selectedCartaoIds,
      cartoes: cartoes,
      faturasById: faturasById,
      accumulatePreviousMonths: dailyBalanceAccumulate,
      referenceToday: today,
    );

    final categoryBreakdown = computeCategoryBreakdown(
      allTransactions: allTransactions,
      selectedMonth: month,
      activeUserId: activeUserId,
      contatosById: contatosById,
      minhaCotaOnly: minhaCotaOnly,
      incluirPrevistas: incluirPrevistas,
      selectedContaIds: selectedContaIds,
      selectedCartaoIds: selectedCartaoIds,
      faturasById: faturasById,
    );

    final budgetRigidity = computeBudgetRigidity(
      allTransactions: allTransactions,
      selectedMonth: month,
      activeUserId: activeUserId,
      contatosById: contatosById,
      minhaCotaOnly: minhaCotaOnly,
      incluirPrevistas: incluirPrevistas,
      selectedContaIds: selectedContaIds,
      selectedCartaoIds: selectedCartaoIds,
      faturasById: faturasById,
    );

    final monthlyEvolution = computeMonthlyEvolution(
      allTransactions: allTransactions,
      selectedMonth: month,
      activeUserId: activeUserId,
      contatosById: contatosById,
      minhaCotaOnly: minhaCotaOnly,
      incluirPrevistas: incluirPrevistas,
      selectedContaIds: selectedContaIds,
      selectedCartaoIds: selectedCartaoIds,
      faturasById: faturasById,
      monthsCount: evolutionMonths,
    );

    final installmentHorizon = computeInstallmentHorizon(
      allTransactions: allTransactions,
      selectedMonth: month,
      activeUserId: activeUserId,
      contatosById: contatosById,
      minhaCotaOnly: minhaCotaOnly,
      selectedContaIds: selectedContaIds,
      selectedCartaoIds: selectedCartaoIds,
      faturasById: faturasById,
      horizonMonths: horizonMonths,
    );

    final spendingPattern = computeSpendingPattern(
      allTransactions: allTransactions,
      selectedMonth: month,
      activeUserId: activeUserId,
      contatosById: contatosById,
      minhaCotaOnly: minhaCotaOnly,
      incluirPrevistas: incluirPrevistas,
      selectedContaIds: selectedContaIds,
      selectedCartaoIds: selectedCartaoIds,
      faturasById: faturasById,
      windowMonths: spendingWindowMonths,
    );

    final accountProjection = computeAccountProjections(
      allTransactions: allTransactions,
      contas: contas,
      selectedMonth: month,
      selectedContaIds: selectedContaIds,
      selectedCartaoIds: selectedCartaoIds,
      cartoes: cartoes,
      faturasById: faturasById,
    );

    final contactsBalance = computeContactsBalance(
      allTransactions: allTransactions,
      contatos: contatos,
      selectedMonth: month,
      selectedContaIds: selectedContaIds,
      selectedCartaoIds: selectedCartaoIds,
      resultadoProjetadoMes: thermometer.resultadoProjetado,
      allOpenMode: contactsAllOpen,
    );

    final insights = generateInsights(
      thermometer: thermometer,
      dailyBalance: dailyBalance,
      categoryBreakdown: categoryBreakdown,
      budgetRigidity: budgetRigidity,
      installmentHorizon: installmentHorizon,
      spendingPattern: spendingPattern,
      contactsBalance: contactsBalance,
      minhaCotaOnly: minhaCotaOnly,
    );

    return FinancasDashboardSnapshot(
      thermometer: thermometer,
      dailyBalance: dailyBalance,
      categoryBreakdown: categoryBreakdown,
      budgetRigidity: budgetRigidity,
      monthlyEvolution: monthlyEvolution,
      installmentHorizon: installmentHorizon,
      spendingPattern: spendingPattern,
      accountProjection: accountProjection,
      contactsBalance: contactsBalance,
      insights: insights,
    );
  }

  /// Gráfico #1: Termômetro mensal de receitas e despesas (efetivadas vs previstas).
  static MonthlyThermometerData computeMonthlyThermometer({
    required List<TransacaoModel> allTransactions,
    required DateTime selectedMonth,
    required String activeUserId,
    required Map<String, ContatoModel> contatosById,
    bool minhaCotaOnly = false,
    bool incluirPrevistas = true,
    Set<String> selectedContaIds = const {},
    Set<String> selectedCartaoIds = const {},
    Map<String, FaturaModel> faturasById = const {},
  }) {
    double recEfet = 0.0;
    double recPrev = 0.0;
    double despEfet = 0.0;
    double despPrev = 0.0;

    for (final t in allTransactions) {
      if (t.dataCompetencia.year != selectedMonth.year ||
          t.dataCompetencia.month != selectedMonth.month) {
        continue;
      }
      if (!_shouldIncludeInFluxo(
        t,
        minhaCotaOnly: minhaCotaOnly,
        selectedContaIds: selectedContaIds,
        selectedCartaoIds: selectedCartaoIds,
      )) {
        continue;
      }
      if (!incluirPrevistas && !t.isCartaoCredito && !t.consolidada) continue;

      final double val = effectiveValor(
        t,
        minhaCotaOnly: minhaCotaOnly,
        activeUserId: activeUserId,
        contatosById: contatosById,
      );

      if (t.isCartaoCredito && t.tipo == 'despesa') {
        final double ratio = _cardPaidFraction(t, faturasById);
        despEfet += val * ratio;
        if (incluirPrevistas) {
          despPrev += val * (1.0 - ratio);
        }
      } else if (t.isCartaoCredito && t.tipo == 'receita') {
        final double ratio = _cardPaidFraction(t, faturasById);
        recEfet += val * ratio;
        if (incluirPrevistas) {
          recPrev += val * (1.0 - ratio);
        }
      } else if (t.tipo == 'receita') {
        if (t.consolidada) {
          recEfet += val;
        } else {
          recPrev += val;
        }
      } else if (t.tipo == 'despesa') {
        if (t.consolidada) {
          despEfet += val;
        } else {
          despPrev += val;
        }
      } else if (t.isPagamentoFatura &&
          !minhaCotaOnly &&
          selectedContaIds.isNotEmpty) {
        final double impacto = _impactoTransacao(
          t,
          minhaCotaOnly: minhaCotaOnly,
          activeUserId: activeUserId,
          contatosById: contatosById,
          selectedContaIds: selectedContaIds,
          selectedCartaoIds: selectedCartaoIds,
        );
        if (impacto < 0) {
          if (t.consolidada) {
            despEfet += -impacto;
          } else {
            despPrev += -impacto;
          }
        }
      } else if (t.tipo == 'transferencia' &&
          !minhaCotaOnly &&
          selectedContaIds.isNotEmpty) {
        final double impacto = _impactoTransacao(
          t,
          minhaCotaOnly: minhaCotaOnly,
          activeUserId: activeUserId,
          contatosById: contatosById,
          selectedContaIds: selectedContaIds,
          selectedCartaoIds: selectedCartaoIds,
        );
        if (impacto > 0) {
          if (t.consolidada) {
            recEfet += impacto;
          } else {
            recPrev += impacto;
          }
        } else if (impacto < 0) {
          if (t.consolidada) {
            despEfet += -impacto;
          } else {
            despPrev += -impacto;
          }
        }
      }
    }

    return MonthlyThermometerData(
      receitaEfetivada: recEfet,
      receitaPrevista: recPrev,
      despesaEfetivada: despEfet,
      despesaPrevista: despPrev,
    );
  }

  /// Gráfico #2: Curva de saldo diário e projeção de caixa até o fim do mês.
  static DailyBalanceCurveData computeDailyBalanceCurve({
    required List<TransacaoModel> allTransactions,
    required List<ContaModel> contas,
    required DateTime selectedMonth,
    required String activeUserId,
    required Map<String, ContatoModel> contatosById,
    bool minhaCotaOnly = false,
    bool incluirPrevistas = true,
    Set<String> selectedContaIds = const {},
    Set<String> selectedCartaoIds = const {},
    List<CartaoCreditoModel> cartoes = const [],
    Map<String, FaturaModel> faturasById = const {},
    bool accumulatePreviousMonths = true,
    DateTime? referenceToday,
  }) {
    final DateTime month = _monthStart(selectedMonth);
    final DateTime today = _dayOnly(referenceToday ?? DateTime.now());
    final DateTime firstDayOfTodayMonth = DateTime(today.year, today.month);
    final DateTime firstDayOfMonth = DateTime(month.year, month.month);
    final int daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    final List<ContaModel> filteredContas = selectedContaIds.isEmpty
        ? contas
        : contas.where((c) => selectedContaIds.contains(c.id)).toList();

    final bool isCardOnlyFlow =
        !minhaCotaOnly &&
        selectedCartaoIds.isNotEmpty &&
        selectedContaIds.isEmpty;

    final bool isShareOnlyFlow =
        minhaCotaOnly || filteredContas.isEmpty || isCardOnlyFlow;

    final Map<int, double> byDayDelta = {};
    final Map<int, bool> byDayHasTx = {};
    double saldoInicialMes = 0.0;

    if (!isShareOnlyFlow) {
      final Set<String> filteredContaIds = {
        for (final c in filteredContas) c.id,
      };
      final Map<String, CartaoCreditoModel> cartoesById = {
        for (final c in cartoes) c.id: c,
      };
      final double sumSaldoAtual = filteredContas.fold(
        0.0,
        (sum, c) => sum + c.saldoAtual,
      );
      double consolidadoDesdeInicioMes = 0.0;
      double previstasIntermediarias = 0.0;
      final bool isFutureMonth = firstDayOfMonth.isAfter(firstDayOfTodayMonth);

      final Map<String, double> scheduledPaymentsByFatura = {};
      if (incluirPrevistas) {
        for (final t in allTransactions) {
          if (!t.isPagamentoFatura || t.consolidada) continue;
          if (t.conta == null || !filteredContaIds.contains(t.conta!.id)) {
            continue;
          }
          final fid = t.fatura?.id;
          if (fid == null || fid.isEmpty) continue;
          final DateTime txDay = _dayOnly(t.dataCompetencia);
          final bool inTargetMonth =
              t.dataCompetencia.year == month.year &&
              t.dataCompetencia.month == month.month;
          final bool inIntermediateWindow =
              isFutureMonth &&
              !txDay.isBefore(firstDayOfTodayMonth) &&
              txDay.isBefore(firstDayOfMonth);
          if (inTargetMonth || inIntermediateWindow) {
            scheduledPaymentsByFatura[fid] =
                (scheduledPaymentsByFatura[fid] ?? 0.0) + t.valor;
          }
        }
      }

      final unscheduledUnpaidFraction = _buildUnscheduledUnpaidFractionFn(
        allTransactions: allTransactions,
        faturasById: faturasById,
        scheduledPaymentsByFatura: scheduledPaymentsByFatura,
      );

      for (final t in allTransactions) {
        final DateTime txDay = _dayOnly(t.dataCompetencia);
        final bool inTargetMonth =
            t.dataCompetencia.year == month.year &&
            t.dataCompetencia.month == month.month;

        if (!t.isCartaoCredito) {
          final double cashImpact = _bankCashImpact(t, filteredContaIds);
          if (cashImpact == 0.0) continue;

          if (t.consolidada && !txDay.isBefore(firstDayOfMonth)) {
            consolidadoDesdeInicioMes += cashImpact;
          }
          if (isFutureMonth &&
              incluirPrevistas &&
              !t.consolidada &&
              !txDay.isBefore(firstDayOfTodayMonth) &&
              txDay.isBefore(firstDayOfMonth)) {
            previstasIntermediarias += cashImpact;
          }
          if (inTargetMonth && (incluirPrevistas || t.consolidada)) {
            final int day = t.dataCompetencia.day;
            byDayDelta[day] = (byDayDelta[day] ?? 0.0) + cashImpact;
            byDayHasTx[day] = true;
          }
        } else if (incluirPrevistas) {
          final bool inIntermediateWindow =
              isFutureMonth &&
              !txDay.isBefore(firstDayOfTodayMonth) &&
              txDay.isBefore(firstDayOfMonth);
          if (!inTargetMonth && !inIntermediateWindow) continue;

          if (!_isCardSelectedOrLinkedToConta(
            t,
            selectedContaIds: selectedContaIds,
            selectedCartaoIds: selectedCartaoIds,
            cartoesById: cartoesById,
          )) {
            continue;
          }

          final double unpaidFrac = unscheduledUnpaidFraction(t);
          if (unpaidFrac <= 0) continue;

          final double signedVal = t.tipo == 'receita'
              ? t.valor
              : (t.tipo == 'despesa' ? -t.valor : 0.0);
          if (signedVal == 0.0) continue;

          final double cardImpact = signedVal * unpaidFrac;
          if (inIntermediateWindow) {
            previstasIntermediarias += cardImpact;
          }
          if (inTargetMonth) {
            final int day = t.dataCompetencia.day;
            byDayDelta[day] = (byDayDelta[day] ?? 0.0) + cardImpact;
            byDayHasTx[day] = true;
          }
        }
      }

      saldoInicialMes = accumulatePreviousMonths
          ? (sumSaldoAtual - consolidadoDesdeInicioMes + previstasIntermediarias)
          : 0.0;
    } else {
      for (final t in allTransactions) {
        if (t.dataCompetencia.year != month.year ||
            t.dataCompetencia.month != month.month) {
          continue;
        }
        if (!_shouldIncludeInFluxo(
          t,
          minhaCotaOnly: minhaCotaOnly,
          selectedContaIds: selectedContaIds,
          selectedCartaoIds: selectedCartaoIds,
        )) {
          continue;
        }
        double scale = 1.0;
        if (!incluirPrevistas) {
          if (t.isCartaoCredito) {
            scale = _cardPaidFraction(t, faturasById);
            if (scale <= 0) continue;
          } else if (!t.consolidada) {
            continue;
          }
        }
        final double impact =
            _impactoTransacao(
              t,
              minhaCotaOnly: minhaCotaOnly,
              activeUserId: activeUserId,
              contatosById: contatosById,
              selectedContaIds: selectedContaIds,
              selectedCartaoIds: selectedCartaoIds,
            ) *
            scale;
        final int day = t.dataCompetencia.day;
        byDayDelta[day] = (byDayDelta[day] ?? 0.0) + impact;
        byDayHasTx[day] = true;
      }
    }

    final List<DailyBalancePoint> points = [];
    double running = saldoInicialMes;
    DailyBalancePoint? minPoint;
    DailyBalancePoint? maxPoint;

    for (int day = 1; day <= daysInMonth; day++) {
      running += byDayDelta[day] ?? 0.0;

      final DateTime dayDate = DateTime(month.year, month.month, day);
      final bool isProjected;
      if (firstDayOfMonth.isAfter(firstDayOfTodayMonth)) {
        isProjected = true;
      } else if (firstDayOfMonth.isBefore(firstDayOfTodayMonth)) {
        isProjected = false;
      } else {
        isProjected = dayDate.isAfter(today);
      }

      final point = DailyBalancePoint(
        day: day,
        date: dayDate,
        saldo: running,
        isProjected: isProjected,
        hasTransactions: byDayHasTx[day] ?? false,
      );
      points.add(point);

      if (minPoint == null || point.saldo < minPoint.saldo) {
        minPoint = point;
      }
      if (maxPoint == null || point.saldo > maxPoint.saldo) {
        maxPoint = point;
      }
    }

    final int? todayDayIndex =
        (month.year == today.year && month.month == today.month)
        ? today.day - 1
        : null;

    return DailyBalanceCurveData(
      points: points,
      saldoInicialMes: saldoInicialMes,
      endingBalance: points.isNotEmpty ? points.last.saldo : saldoInicialMes,
      minPoint: minPoint,
      maxPoint: maxPoint,
      hasNegativeRisk: points.any((p) => p.saldo < 0),
      todayDayIndex: todayDayIndex,
      isShareOnlyFlow: isShareOnlyFlow,
      isCardOnlyFlow: isCardOnlyFlow,
      accumulatePreviousMonths: !isShareOnlyFlow && accumulatePreviousMonths,
    );
  }

  /// Gráfico #3: Distribuição de despesas por categoria com comparação histórica.
  static CategoryBreakdownData computeCategoryBreakdown({
    required List<TransacaoModel> allTransactions,
    required DateTime selectedMonth,
    required String activeUserId,
    required Map<String, ContatoModel> contatosById,
    bool minhaCotaOnly = false,
    bool incluirPrevistas = true,
    Set<String> selectedContaIds = const {},
    Set<String> selectedCartaoIds = const {},
    Map<String, FaturaModel> faturasById = const {},
  }) {
    final DateTime month = _monthStart(selectedMonth);
    final DateTime m1 = DateTime(month.year, month.month - 1);
    final DateTime m2 = DateTime(month.year, month.month - 2);
    final DateTime m3 = DateTime(month.year, month.month - 3);

    double totalBruto = 0.0;
    double totalMinhaCota = 0.0;

    final Map<String, _CategoryAcc> currentAcc = {};
    final Map<String, double> prevMonthTotals = {};
    final Map<String, double> threeMonthTotals = {};

    for (final t in allTransactions) {
      if (t.tipo != 'despesa') continue;
      if (!matchesSelectedContas(
        t,
        selectedContaIds,
        selectedCartaoIds: selectedCartaoIds,
      )) {
        continue;
      }

      double cardScale = 1.0;
      if (!incluirPrevistas) {
        if (t.isCartaoCredito) {
          cardScale = _cardPaidFraction(t, faturasById);
          if (cardScale <= 0) continue;
        } else if (!t.consolidada) {
          continue;
        }
      }

      final bool isSelectedMonth =
          t.dataCompetencia.year == month.year &&
          t.dataCompetencia.month == month.month;

      if (isSelectedMonth) {
        totalBruto += t.valor * cardScale;
        if (!isReembolsoTerceiro(t)) {
          totalMinhaCota +=
              effectiveValor(
                t,
                minhaCotaOnly: true,
                activeUserId: activeUserId,
                contatosById: contatosById,
              ) *
              cardScale;
        }
      }

      if (minhaCotaOnly && isReembolsoTerceiro(t)) continue;

      final double val =
          effectiveValor(
            t,
            minhaCotaOnly: minhaCotaOnly,
            activeUserId: activeUserId,
            contatosById: contatosById,
          ) *
          cardScale;
      if (val <= 0) continue;

      final String catId = t.categoria?.id ?? '__sem_categoria__';
      final String catName = (t.categoria?.name.trim().isNotEmpty ?? false)
          ? t.categoria!.name
          : 'Sem categoria';

      if (isSelectedMonth) {
        final acc = currentAcc.putIfAbsent(
          catId,
          () => _CategoryAcc(
            categoryId: catId,
            name: catName,
            icone: t.categoria?.icone,
            color: _resolveCategoryColor(catId, t.categoria?.cor),
          ),
        );
        acc.valor += val;
        acc.count += 1;
      } else {
        final txMonth = _monthStart(t.dataCompetencia);
        if (txMonth == m1) {
          prevMonthTotals[catId] = (prevMonthTotals[catId] ?? 0.0) + val;
          threeMonthTotals[catId] = (threeMonthTotals[catId] ?? 0.0) + val;
        } else if (txMonth == m2 || txMonth == m3) {
          threeMonthTotals[catId] = (threeMonthTotals[catId] ?? 0.0) + val;
        }
      }
    }

    final double totalDespesas = currentAcc.values.fold(
      0.0,
      (sum, item) => sum + item.valor,
    );

    final List<CategoryBreakdownItem> items = currentAcc.values.map((acc) {
      final double prevVal = prevMonthTotals[acc.categoryId] ?? 0.0;
      final double media3m = (threeMonthTotals[acc.categoryId] ?? 0.0) / 3.0;
      final double? deltaMoM = prevVal > 0
          ? ((acc.valor - prevVal) / prevVal) * 100.0
          : null;
      final double? delta3m = media3m > 0
          ? ((acc.valor - media3m) / media3m) * 100.0
          : null;

      return CategoryBreakdownItem(
        categoryId: acc.categoryId,
        name: acc.name,
        icone: acc.icone,
        color: acc.color,
        valor: acc.valor,
        percentual: totalDespesas > 0 ? (acc.valor / totalDespesas) * 100.0 : 0.0,
        transactionCount: acc.count,
        valorMesAnterior: prevVal,
        mediaUltimos3Meses: media3m,
        deltaPercentualVsMesAnterior: deltaMoM,
        deltaPercentualVsMedia3m: delta3m,
      );
    }).toList()..sort((a, b) => b.valor.compareTo(a.valor));

    return CategoryBreakdownData(
      items: items,
      totalDespesas: totalDespesas,
      totalDespesasBruto: totalBruto,
      totalDespesasMinhaCota: totalMinhaCota,
    );
  }

  static Color _resolveCategoryColor(String catId, Color? rawColor) {
    if (catId == '__sem_categoria__') {
      return AppColors.customizablePastelColors.last;
    }
    if (rawColor != null) {
      return AppColors.toHarmoniousPastel(rawColor);
    }
    final int idx =
        catId.hashCode.abs() % AppColors.customizablePastelColors.length;
    return AppColors.customizablePastelColors[idx];
  }

  /// Gráfico #4: Rigidez do orçamento (Fixos vs Parcelados vs Variáveis).
  static BudgetRigidityData computeBudgetRigidity({
    required List<TransacaoModel> allTransactions,
    required DateTime selectedMonth,
    required String activeUserId,
    required Map<String, ContatoModel> contatosById,
    bool minhaCotaOnly = false,
    bool incluirPrevistas = true,
    Set<String> selectedContaIds = const {},
    Set<String> selectedCartaoIds = const {},
    Map<String, FaturaModel> faturasById = const {},
  }) {
    double valorFixo = 0.0;
    int countFixo = 0;
    double valorParcelado = 0.0;
    int countParcelado = 0;
    double valorVariavel = 0.0;
    int countVariavel = 0;
    double totalReceitas = 0.0;

    for (final t in allTransactions) {
      if (t.dataCompetencia.year != selectedMonth.year ||
          t.dataCompetencia.month != selectedMonth.month) {
        continue;
      }
      if (!_shouldIncludeInFluxo(
        t,
        minhaCotaOnly: minhaCotaOnly,
        selectedContaIds: selectedContaIds,
        selectedCartaoIds: selectedCartaoIds,
      )) {
        continue;
      }

      double cardScale = 1.0;
      if (!incluirPrevistas) {
        if (t.isCartaoCredito) {
          cardScale = _cardPaidFraction(t, faturasById);
          if (cardScale <= 0) continue;
        } else if (!t.consolidada) {
          continue;
        }
      }

      final double val =
          effectiveValor(
            t,
            minhaCotaOnly: minhaCotaOnly,
            activeUserId: activeUserId,
            contatosById: contatosById,
          ) *
          cardScale;

      if (t.tipo == 'receita') {
        totalReceitas += val;
      } else if (t.tipo == 'despesa') {
        switch (classifyNatureza(t)) {
          case NaturezaGasto.fixo:
            valorFixo += val;
            countFixo++;
          case NaturezaGasto.parcelado:
            valorParcelado += val;
            countParcelado++;
          case NaturezaGasto.variavel:
            valorVariavel += val;
            countVariavel++;
        }
      }
    }

    final double totalDespesas = valorFixo + valorParcelado + valorVariavel;
    final double comprometido = valorFixo + valorParcelado;

    return BudgetRigidityData(
      valorFixo: valorFixo,
      countFixo: countFixo,
      pctFixo: totalDespesas > 0 ? (valorFixo / totalDespesas) * 100.0 : 0.0,
      valorParcelado: valorParcelado,
      countParcelado: countParcelado,
      pctParcelado: totalDespesas > 0
          ? (valorParcelado / totalDespesas) * 100.0
          : 0.0,
      valorVariavel: valorVariavel,
      countVariavel: countVariavel,
      pctVariavel: totalDespesas > 0
          ? (valorVariavel / totalDespesas) * 100.0
          : 0.0,
      totalDespesas: totalDespesas,
      totalReceitas: totalReceitas,
      comprometimentoFixoEParceladoSobreReceita: totalReceitas > 0
          ? (comprometido / totalReceitas) * 100.0
          : (comprometido > 0 ? 100.0 : 0.0),
      margemLivreParaVariaveis: totalReceitas - comprometido,
    );
  }

  /// Gráfico #5: Evolução mensal (últimos 6 ou 12 meses até o mês selecionado).
  static MonthlyEvolutionData computeMonthlyEvolution({
    required List<TransacaoModel> allTransactions,
    required DateTime selectedMonth,
    required String activeUserId,
    required Map<String, ContatoModel> contatosById,
    bool minhaCotaOnly = false,
    bool incluirPrevistas = true,
    Set<String> selectedContaIds = const {},
    Set<String> selectedCartaoIds = const {},
    Map<String, FaturaModel> faturasById = const {},
    int monthsCount = 6,
  }) {
    final int count = monthsCount.clamp(1, 24);
    final DateTime target = _monthStart(selectedMonth);
    final List<DateTime> windowMonths = List.generate(
      count,
      (idx) => DateTime(target.year, target.month - (count - 1 - idx)),
    );
    final Map<DateTime, ({double rec, double desp})> buckets = {
      for (final m in windowMonths) m: (rec: 0.0, desp: 0.0),
    };

    for (final t in allTransactions) {
      if (!_shouldIncludeInFluxo(
        t,
        minhaCotaOnly: minhaCotaOnly,
        selectedContaIds: selectedContaIds,
        selectedCartaoIds: selectedCartaoIds,
      )) {
        continue;
      }

      final DateTime txMonth = _monthStart(t.dataCompetencia);
      final current = buckets[txMonth];
      if (current == null) continue;

      if (t.tipo == 'receita' || t.tipo == 'despesa') {
        double cardScale = 1.0;
        if (!incluirPrevistas) {
          if (t.isCartaoCredito) {
            cardScale = _cardPaidFraction(t, faturasById);
            if (cardScale <= 0) continue;
          } else if (!t.consolidada) {
            continue;
          }
        }

        final double val =
            effectiveValor(
              t,
              minhaCotaOnly: minhaCotaOnly,
              activeUserId: activeUserId,
              contatosById: contatosById,
            ) *
            cardScale;
        if (t.tipo == 'receita') {
          buckets[txMonth] = (rec: current.rec + val, desp: current.desp);
        } else {
          buckets[txMonth] = (rec: current.rec, desp: current.desp + val);
        }
      } else if ((t.isPagamentoFatura || t.tipo == 'transferencia') &&
          !minhaCotaOnly &&
          selectedContaIds.isNotEmpty) {
        if (!incluirPrevistas && !t.consolidada) continue;
        final double impacto = _impactoTransacao(
          t,
          minhaCotaOnly: minhaCotaOnly,
          activeUserId: activeUserId,
          contatosById: contatosById,
          selectedContaIds: selectedContaIds,
          selectedCartaoIds: selectedCartaoIds,
        );
        if (impacto > 0) {
          buckets[txMonth] = (rec: current.rec + impacto, desp: current.desp);
        } else if (impacto < 0) {
          buckets[txMonth] = (rec: current.rec, desp: current.desp - impacto);
        }
      }
    }

    final List<MonthlyEvolutionPoint> points = [];
    int mesesPositivos = 0;
    int mesesComDados = 0;
    double sumRec = 0.0;
    double sumDesp = 0.0;
    MonthlyEvolutionPoint? maiorDesp;
    MonthlyEvolutionPoint? menorDesp;

    for (final m in windowMonths) {
      final b = buckets[m]!;
      final double saldo = b.rec - b.desp;
      final point = MonthlyEvolutionPoint(
        month: m,
        label: formatShortMonth(m),
        receitas: b.rec,
        despesas: b.desp,
        saldoLiquido: saldo,
      );
      points.add(point);

      if (b.rec > 0 || b.desp > 0) {
        mesesComDados++;
        if (saldo >= 0) mesesPositivos++;
      }
      if (b.desp > 0) {
        if (maiorDesp == null || b.desp > maiorDesp.despesas) {
          maiorDesp = point;
        }
        if (menorDesp == null || b.desp < menorDesp.despesas) {
          menorDesp = point;
        }
      }
      sumRec += b.rec;
      sumDesp += b.desp;
    }

    final int divisor = mesesComDados > 0 ? mesesComDados : count;
    return MonthlyEvolutionData(
      points: points,
      mediaReceitas: sumRec / divisor,
      mediaDespesas: sumDesp / divisor,
      mediaSaldoLiquido: (sumRec - sumDesp) / divisor,
      mesesPositivos: mesesPositivos,
      mesesComDados: mesesComDados,
      mesMaiorDespesa: maiorDesp,
      mesMenorDespesa: menorDesp,
    );
  }

  /// Gráfico #6: Horizonte de comprometimento e alívio de parcelas (6 ou 12 meses).
  static InstallmentHorizonData computeInstallmentHorizon({
    required List<TransacaoModel> allTransactions,
    required DateTime selectedMonth,
    required String activeUserId,
    required Map<String, ContatoModel> contatosById,
    bool minhaCotaOnly = false,
    Set<String> selectedContaIds = const {},
    Set<String> selectedCartaoIds = const {},
    Map<String, FaturaModel> faturasById = const {},
    int horizonMonths = 6,
  }) {
    final int count = horizonMonths.clamp(1, 24);
    final DateTime startMonth = _monthStart(selectedMonth);
    final DateTime endMonth = DateTime(
      startMonth.year,
      startMonth.month + count - 1,
    );
    final DateTime endOfSelectedMonth = DateTime(
      startMonth.year,
      startMonth.month + 1,
      0,
      23,
      59,
      59,
    );
    final DateTime endOfHorizonDate = DateTime(
      endMonth.year,
      endMonth.month + 1,
      0,
      23,
      59,
      59,
    );

    final List<DateTime> horizonList = List.generate(
      count,
      (i) => DateTime(startMonth.year, startMonth.month + i),
    );
    final Map<DateTime, _HorizonAcc> accMap = {
      for (final m in horizonList) m: _HorizonAcc(),
    };

    final Set<String> futureRecIdsWithRealRows = {};
    final Map<String, _ParcelSeriesTracker> seriesTrackers = {};

    void trackParcelSeries(
      TransacaoModel t,
      DateTime txMonth,
      double val, {
      String? explicitBaseDesc,
    }) {
      final match = _parcelRegex.firstMatch(t.descricao);
      final String baseDesc =
          explicitBaseDesc ??
          (match != null ? match.group(1)!.trim() : t.descricao.trim());
      final String recId = t.recorrencia?.id ?? '';
      final String sourceId = t.isCartaoCredito
          ? (t.cartaoCredito?.id ?? '')
          : (t.conta?.id ?? '');
      final String seriesKey = recId.isNotEmpty
          ? recId
          : '${baseDesc}_$sourceId';

      final existing = seriesTrackers[seriesKey];
      if (existing == null || txMonth.isAfter(existing.lastMonth)) {
        seriesTrackers[seriesKey] = _ParcelSeriesTracker(
          baseDescription: baseDesc,
          lastMonth: txMonth,
          lastValue: val,
        );
      }
    }

    // 1. Primeira passagem: identificar séries recorrentes que já possuem linhas futuras no cache
    //    e acumular todas as transações reais dentro do horizonte.
    for (final t in allTransactions) {
      if (t.tipo != 'despesa') continue;
      if (!_shouldIncludeInFluxo(
        t,
        minhaCotaOnly: minhaCotaOnly,
        selectedContaIds: selectedContaIds,
        selectedCartaoIds: selectedCartaoIds,
      )) {
        continue;
      }

      if (t.recorrencia != null &&
          t.recorrencia!.id.isNotEmpty &&
          t.dataCompetencia.isAfter(endOfSelectedMonth)) {
        futureRecIdsWithRealRows.add(t.recorrencia!.id);
      }

      final DateTime txMonth = _monthStart(t.dataCompetencia);
      final acc = accMap[txMonth];
      if (acc == null) continue;

      final double val = effectiveValor(
        t,
        minhaCotaOnly: minhaCotaOnly,
        activeUserId: activeUserId,
        contatosById: contatosById,
      );
      if (val <= 0) continue;

      final natureza = classifyNatureza(t);
      switch (natureza) {
        case NaturezaGasto.fixo:
          acc.fixo += val;
        case NaturezaGasto.parcelado:
          acc.parcelado += val;
          trackParcelSeries(t, txMonth, val);
        case NaturezaGasto.variavel:
          if (t.isCartaoCredito) {
            final double unpaidRatio = 1.0 - _cardPaidFraction(t, faturasById);
            if (unpaidRatio > 0) {
              acc.avulsoPrevisto += val * unpaidRatio;
            }
          } else if (!t.consolidada) {
            acc.avulsoPrevisto += val;
          }
      }
    }

    // 2. Segunda passagem: projetar despesas recorrentes do mês selecionado que ainda
    //    não possuam linhas futuras geradas no cache local.
    for (final t in allTransactions) {
      if (t.tipo != 'despesa' || t.recorrencia == null) continue;
      if (t.dataCompetencia.year != startMonth.year ||
          t.dataCompetencia.month != startMonth.month) {
        continue;
      }
      if (!_shouldIncludeInFluxo(
        t,
        minhaCotaOnly: minhaCotaOnly,
        selectedContaIds: selectedContaIds,
        selectedCartaoIds: selectedCartaoIds,
      )) {
        continue;
      }

      final String recId = t.recorrencia!.id;
      if (recId.isNotEmpty && futureRecIdsWithRealRows.contains(recId)) {
        continue;
      }

      final double val = effectiveValor(
        t,
        minhaCotaOnly: minhaCotaOnly,
        activeUserId: activeUserId,
        contatosById: contatosById,
      );
      if (val <= 0) continue;

      final natureza = classifyNatureza(t);
      final String tipoRec = t.recorrencia!.tipoRecorrencia;
      final int freq = (t.recorrencia!.frequencia ?? 1).clamp(1, 365);

      if (natureza == NaturezaGasto.parcelado) {
        final match = _parcelRegex.firstMatch(t.descricao);
        final int currentParcel =
            (match != null ? int.tryParse(match.group(2)!) : null) ??
            t.recorrencia!.parcelaInicio ??
            1;
        final int totalParcelas =
            t.recorrencia!.totalParcelas ??
            (match != null ? int.tryParse(match.group(3)!) : null) ??
            currentParcel;
        final int remaining = (totalParcelas - currentParcel).clamp(0, 360);

        for (int step = 1; step <= remaining; step++) {
          final nextDate = RecorrenciaService.calcularDataParcela(
            dataBase: t.dataCompetencia,
            tipoRecorrencia: tipoRec,
            frequencia: freq,
            stepIndex: step,
          );
          final DateTime nextMonth = _monthStart(nextDate);
          final acc = accMap[nextMonth];
          if (acc != null) {
            acc.parcelado += val;
          }
          trackParcelSeries(t, nextMonth, val);
        }
      } else {
        for (int step = 1; step <= 400; step++) {
          final nextDate = RecorrenciaService.calcularDataParcela(
            dataBase: t.dataCompetencia,
            tipoRecorrencia: tipoRec,
            frequencia: freq,
            stepIndex: step,
          );
          if (nextDate.isAfter(endOfHorizonDate)) break;
          final DateTime nextMonth = _monthStart(nextDate);
          final acc = accMap[nextMonth];
          if (acc != null) {
            acc.fixo += val;
          }
        }
      }
    }

    // 3. Agregar eventos de alívio (mês imediatamente seguinte ao último pagamento)
    final DateTime minReliefMonth = DateTime(
      startMonth.year,
      startMonth.month + 1,
    );
    final DateTime maxReliefMonth = DateTime(
      startMonth.year,
      startMonth.month + count,
    );
    final Map<DateTime, ({double valor, List<String> nomes})> reliefByMonth =
        {};

    for (final tracker in seriesTrackers.values) {
      final DateTime reliefMonth = DateTime(
        tracker.lastMonth.year,
        tracker.lastMonth.month + 1,
      );
      if (reliefMonth.isBefore(minReliefMonth) ||
          reliefMonth.isAfter(maxReliefMonth)) {
        continue;
      }
      final existing = reliefByMonth[reliefMonth];
      if (existing == null) {
        reliefByMonth[reliefMonth] = (
          valor: tracker.lastValue,
          nomes: [tracker.baseDescription],
        );
      } else {
        final names = List<String>.from(existing.nomes);
        if (!names.contains(tracker.baseDescription)) {
          names.add(tracker.baseDescription);
        }
        reliefByMonth[reliefMonth] = (
          valor: existing.valor + tracker.lastValue,
          nomes: names,
        );
      }
    }

    final List<InstallmentReliefEvent> reliefEvents =
        reliefByMonth.entries
            .map(
              (e) => InstallmentReliefEvent(
                reliefMonth: e.key,
                valorLiberado: e.value.valor,
                descricoesEncerradas: e.value.nomes,
              ),
            )
            .toList()
          ..sort((a, b) => a.reliefMonth.compareTo(b.reliefMonth));

    final List<HorizonMonthPoint> months = horizonList.map((m) {
      final acc = accMap[m]!;
      return HorizonMonthPoint(
        month: m,
        label: formatShortMonthYear(m),
        valorFixo: acc.fixo,
        valorParcelado: acc.parcelado,
        valorAvulsoPrevisto: acc.avulsoPrevisto,
      );
    }).toList();

    return InstallmentHorizonData(months: months, reliefEvents: reliefEvents);
  }

  /// Gráfico #7: Padrão de gastos variáveis por dia da semana e semana do mês.
  static SpendingPatternData computeSpendingPattern({
    required List<TransacaoModel> allTransactions,
    required DateTime selectedMonth,
    required String activeUserId,
    required Map<String, ContatoModel> contatosById,
    bool minhaCotaOnly = false,
    bool incluirPrevistas = true,
    Set<String> selectedContaIds = const {},
    Set<String> selectedCartaoIds = const {},
    Map<String, FaturaModel> faturasById = const {},
    int windowMonths = 1,
  }) {
    final int window = windowMonths == 3 ? 3 : 1;
    final DateTime target = _monthStart(selectedMonth);
    final DateTime minMonth = DateTime(target.year, target.month - (window - 1));

    final List<double> weekdayTotals = List.filled(7, 0.0);
    final List<int> weekdayCounts = List.filled(7, 0);
    final List<double> weekTotals = List.filled(4, 0.0);
    final List<int> weekCounts = List.filled(4, 0);
    double totalVariavel = 0.0;

    for (final t in allTransactions) {
      if (t.tipo != 'despesa') continue;
      if (classifyNatureza(t) != NaturezaGasto.variavel) continue;
      if (!_shouldIncludeInFluxo(
        t,
        minhaCotaOnly: minhaCotaOnly,
        selectedContaIds: selectedContaIds,
        selectedCartaoIds: selectedCartaoIds,
      )) {
        continue;
      }

      double cardScale = 1.0;
      if (!incluirPrevistas) {
        if (t.isCartaoCredito) {
          cardScale = _cardPaidFraction(t, faturasById);
          if (cardScale <= 0) continue;
        } else if (!t.consolidada) {
          continue;
        }
      }

      final DateTime txMonth = _monthStart(t.dataCompetencia);
      if (txMonth.isBefore(minMonth) || txMonth.isAfter(target)) continue;

      final double val =
          effectiveValor(
            t,
            minhaCotaOnly: minhaCotaOnly,
            activeUserId: activeUserId,
            contatosById: contatosById,
          ) *
          cardScale;
      if (val <= 0) continue;

      totalVariavel += val;

      final DateTime spendDate = t.isCartaoCredito
          ? (t.dataCompra ?? t.dataCompetencia)
          : t.dataCompetencia;
      final int wdIdx = (spendDate.weekday - 1).clamp(0, 6);
      weekdayTotals[wdIdx] += val;
      weekdayCounts[wdIdx] += 1;

      final int weekIdx = ((spendDate.day - 1) ~/ 7).clamp(0, 3);
      weekTotals[weekIdx] += val;
      weekCounts[weekIdx] += 1;
    }

    final List<WeekdaySpendingItem> byWeekday = List.generate(7, (idx) {
      final int count = weekdayCounts[idx];
      final double total = weekdayTotals[idx];
      return WeekdaySpendingItem(
        weekday: idx + 1,
        label: _weekdayLabelsPt[idx],
        total: total,
        count: count,
        mediaPorOcorrencia: count > 0 ? total / count : 0.0,
      );
    });

    final List<MonthWeekSpendingItem> byMonthWeek = List.generate(4, (idx) {
      final double total = weekTotals[idx];
      return MonthWeekSpendingItem(
        weekIndex: idx + 1,
        label: 'Sem ${idx + 1}',
        total: total,
        percentual: totalVariavel > 0 ? (total / totalVariavel) * 100.0 : 0.0,
        count: weekCounts[idx],
      );
    });

    final double weekendTotal =
        weekdayTotals[4] + weekdayTotals[5] + weekdayTotals[6];
    final double weekendSharePct = totalVariavel > 0
        ? (weekendTotal / totalVariavel) * 100.0
        : 0.0;

    WeekdaySpendingItem? peakWeekday;
    for (final item in byWeekday) {
      if (item.total > 0 &&
          (peakWeekday == null || item.total > peakWeekday.total)) {
        peakWeekday = item;
      }
    }

    MonthWeekSpendingItem? peakWeek;
    for (final item in byMonthWeek) {
      if (item.total > 0 && (peakWeek == null || item.total > peakWeek.total)) {
        peakWeek = item;
      }
    }

    return SpendingPatternData(
      byWeekday: byWeekday,
      byMonthWeek: byMonthWeek,
      totalVariavel: totalVariavel,
      weekendSharePct: weekendSharePct,
      peakWeekday: peakWeekday,
      peakWeek: peakWeek,
      windowMonths: window,
    );
  }

  /// Gráfico #8: Saldo atual vs saldo projetado por conta bancária no mês.
  static AccountProjectionData computeAccountProjections({
    required List<TransacaoModel> allTransactions,
    required List<ContaModel> contas,
    required DateTime selectedMonth,
    Set<String> selectedContaIds = const {},
    Set<String> selectedCartaoIds = const {},
    List<CartaoCreditoModel> cartoes = const [],
    Map<String, FaturaModel> faturasById = const {},
  }) {
    final List<ContaModel> targetContas = selectedContaIds.isEmpty
        ? contas
        : contas.where((c) => selectedContaIds.contains(c.id)).toList();

    final Map<String, double> pendingDeltaByConta = {
      for (final c in targetContas) c.id: 0.0,
    };
    final Map<String, CartaoCreditoModel> cartoesById = {
      for (final c in cartoes) c.id: c,
    };
    final Map<String, double> scheduledPaymentsByFatura = {};
    final Map<String, double> consolidatedPaymentsByFatura = {};

    for (final t in allTransactions) {
      if (t.isPagamentoFatura &&
          t.consolidada &&
          t.fatura != null &&
          t.fatura!.id.isNotEmpty) {
        consolidatedPaymentsByFatura[t.fatura!.id] =
            (consolidatedPaymentsByFatura[t.fatura!.id] ?? 0.0) + t.valor;
      }

      if (t.consolidada) continue;
      if (t.dataCompetencia.year != selectedMonth.year ||
          t.dataCompetencia.month != selectedMonth.month) {
        continue;
      }

      if (t.tipo == 'receita' && !t.isCartaoCredito && t.conta != null) {
        if (pendingDeltaByConta.containsKey(t.conta!.id)) {
          pendingDeltaByConta[t.conta!.id] =
              pendingDeltaByConta[t.conta!.id]! + t.valor;
        }
      } else if ((t.tipo == 'despesa' && !t.isCartaoCredito) &&
          t.conta != null) {
        if (pendingDeltaByConta.containsKey(t.conta!.id)) {
          pendingDeltaByConta[t.conta!.id] =
              pendingDeltaByConta[t.conta!.id]! - t.valor;
        }
      } else if (t.isPagamentoFatura && t.conta != null) {
        if (pendingDeltaByConta.containsKey(t.conta!.id)) {
          pendingDeltaByConta[t.conta!.id] =
              pendingDeltaByConta[t.conta!.id]! - t.valor;
          final fid = t.fatura?.id;
          if (fid != null && fid.isNotEmpty) {
            scheduledPaymentsByFatura[fid] =
                (scheduledPaymentsByFatura[fid] ?? 0.0) + t.valor;
          }
        }
      } else if (t.tipo == 'transferencia') {
        if (t.conta != null && pendingDeltaByConta.containsKey(t.conta!.id)) {
          pendingDeltaByConta[t.conta!.id] =
              pendingDeltaByConta[t.conta!.id]! - t.valor;
        }
        if (t.contaDestino != null &&
            pendingDeltaByConta.containsKey(t.contaDestino!.id)) {
          pendingDeltaByConta[t.contaDestino!.id] =
              pendingDeltaByConta[t.contaDestino!.id]! + t.valor;
        }
      }
    }

    // Agrega faturas do mês selecionado (via transações do mês e/ou faturasById)
    final Map<String, _InvoiceProjectionAcc> invoiceGroups = {};
    for (final t in allTransactions) {
      if (!t.isCartaoCredito) continue;
      if (t.dataCompetencia.year != selectedMonth.year ||
          t.dataCompetencia.month != selectedMonth.month) {
        continue;
      }
      final String? faturaId =
          (t.fatura != null && t.fatura!.id.isNotEmpty) ? t.fatura!.id : null;
      final String cardId =
          (t.cartaoCredito != null && t.cartaoCredito!.id.isNotEmpty)
          ? t.cartaoCredito!.id
          : (t.fatura?.cartaoId ?? '');
      final String groupKey = faturaId ?? '__no_fatura_$cardId';

      final acc = invoiceGroups.putIfAbsent(
        groupKey,
        () => _InvoiceProjectionAcc(
          faturaId: faturaId,
          cartaoId: cardId,
          fallbackCartao: t.cartaoCredito,
          fallbackFatura: t.fatura,
        ),
      );
      if (t.tipo == 'despesa') {
        acc.netTxValor += t.valor;
      } else if (t.tipo == 'receita') {
        acc.netTxValor -= t.valor;
      }
    }

    for (final f in faturasById.values) {
      if (f.dataVencimento.year != selectedMonth.year ||
          f.dataVencimento.month != selectedMonth.month) {
        continue;
      }
      invoiceGroups.putIfAbsent(
        f.id,
        () => _InvoiceProjectionAcc(
          faturaId: f.id,
          cartaoId: f.cartaoId,
          fallbackCartao: null,
          fallbackFatura: f,
        ),
      );
    }

    double faturasSemContaPagadora = 0.0;
    for (final acc in invoiceGroups.values) {
      if (selectedCartaoIds.isNotEmpty &&
          !selectedCartaoIds.contains(acc.cartaoId)) {
        continue;
      }
      final FaturaModel? resolvedFatura = acc.faturaId != null
          ? (faturasById[acc.faturaId!] ?? acc.fallbackFatura)
          : acc.fallbackFatura;
      if (resolvedFatura?.statusEnum == StatusFatura.paga) continue;

      final double totalFatura =
          (resolvedFatura != null && resolvedFatura.valorTotal > 0)
          ? resolvedFatura.valorTotal
          : (acc.netTxValor > 0 ? acc.netTxValor : 0.0);
      final double valorPago =
          (resolvedFatura != null && resolvedFatura.valorPago > 0)
          ? resolvedFatura.valorPago
          : (acc.faturaId != null
                ? (consolidatedPaymentsByFatura[acc.faturaId!] ?? 0.0)
                : 0.0);
      final double valorAgendado = acc.faturaId != null
          ? (scheduledPaymentsByFatura[acc.faturaId!] ?? 0.0)
          : 0.0;
      final double unscheduledUnpaid =
          (totalFatura - valorPago - valorAgendado).clamp(0.0, double.infinity);
      if (unscheduledUnpaid <= 0) continue;

      final CartaoCreditoModel? cartao =
          cartoesById[acc.cartaoId] ?? acc.fallbackCartao;
      final String? contaPagId = cartao?.contaPagamentoId;
      if (contaPagId != null && pendingDeltaByConta.containsKey(contaPagId)) {
        pendingDeltaByConta[contaPagId] =
            pendingDeltaByConta[contaPagId]! - unscheduledUnpaid;
      } else if (selectedContaIds.isEmpty) {
        faturasSemContaPagadora += unscheduledUnpaid;
      }
    }

    double patrimonioAtual = 0.0;
    double patrimonioProjetado = 0.0;
    final List<AccountProjectionItem> items = [];

    for (final c in targetContas) {
      final double impacto = pendingDeltaByConta[c.id] ?? 0.0;
      final double projetado = c.saldoAtual + impacto;
      final bool emRisco = projetado < 0;
      final double deficit = emRisco ? -projetado : 0.0;

      patrimonioAtual += c.saldoAtual;
      patrimonioProjetado += projetado;

      items.add(
        AccountProjectionItem(
          conta: c,
          saldoAtual: c.saldoAtual,
          impactoPrevistoMes: impacto,
          saldoProjetado: projetado,
          deficitProjetado: deficit,
          emRisco: emRisco,
        ),
      );
    }

    patrimonioProjetado -= faturasSemContaPagadora;
    items.sort((a, b) => a.saldoProjetado.compareTo(b.saldoProjetado));

    return AccountProjectionData(
      items: items,
      patrimonioAtual: patrimonioAtual,
      patrimonioProjetado: patrimonioProjetado,
      contasEmRisco: items.where((i) => i.emRisco).toList(),
      faturasSemContaPagadora: faturasSemContaPagadora,
    );
  }

  /// Gráfico #9: Balanço com contatos terceiros (a receber vs a pagar em aberto).
  static ContactsBalanceData computeContactsBalance({
    required List<TransacaoModel> allTransactions,
    required List<ContatoModel> contatos,
    required DateTime selectedMonth,
    Set<String> selectedContaIds = const {},
    Set<String> selectedCartaoIds = const {},
    double resultadoProjetadoMes = 0.0,
    bool allOpenMode = true,
  }) {
    final Map<String, _ContactAcc> accById = {};
    double aReceberNoMes = 0.0;

    for (final t in allTransactions) {
      if (t.consolidada) continue;
      if (t.devedorContato == null && t.credorContato == null) continue;
      if (!matchesSelectedContas(
        t,
        selectedContaIds,
        selectedCartaoIds: selectedCartaoIds,
      )) {
        continue;
      }

      final bool isSelectedMonth =
          t.dataCompetencia.year == selectedMonth.year &&
          t.dataCompetencia.month == selectedMonth.month;

      if (t.devedorContato != null && isSelectedMonth) {
        aReceberNoMes += t.valor;
      }

      if (!allOpenMode && !isSelectedMonth) continue;

      if (t.devedorContato != null) {
        final c = t.devedorContato!;
        final acc = accById.putIfAbsent(c.id, () => _ContactAcc(c));
        acc.aReceber += t.valor;
        acc.count += 1;
      }
      if (t.credorContato != null) {
        final c = t.credorContato!;
        final acc = accById.putIfAbsent(c.id, () => _ContactAcc(c));
        acc.aPagar += t.valor;
        acc.count += 1;
      }
    }

    final List<ContactBalanceItem> items = accById.values
        .map(
          (acc) => ContactBalanceItem(
            contato: acc.contato,
            aReceber: acc.aReceber,
            aPagar: acc.aPagar,
            saldoLiquido: acc.aReceber - acc.aPagar,
            pendingCount: acc.count,
          ),
        )
        .toList()
      ..sort(
        (a, b) => (b.aReceber + b.aPagar).compareTo(a.aReceber + a.aPagar),
      );

    final double totalAReceber = items.fold(0.0, (s, i) => s + i.aReceber);
    final double totalAPagar = items.fold(0.0, (s, i) => s + i.aPagar);
    final double dependenciaPct =
        (resultadoProjetadoMes > 0 && aReceberNoMes > 0)
        ? ((aReceberNoMes / resultadoProjetadoMes) * 100.0).clamp(0.0, 100.0)
        : 0.0;

    return ContactsBalanceData(
      items: items,
      totalAReceber: totalAReceber,
      totalAPagar: totalAPagar,
      saldoLiquidoTotal: totalAReceber - totalAPagar,
      aReceberNoMes: aReceberNoMes,
      dependenciaReembolsoPct: dependenciaPct,
      allOpenMode: allOpenMode,
    );
  }

  /// Gera lista priorizada de insights automáticos a partir dos blocos calculados.
  static List<DashboardInsight> generateInsights({
    required MonthlyThermometerData thermometer,
    required DailyBalanceCurveData dailyBalance,
    required CategoryBreakdownData categoryBreakdown,
    required BudgetRigidityData budgetRigidity,
    required InstallmentHorizonData installmentHorizon,
    required SpendingPatternData spendingPattern,
    required ContactsBalanceData contactsBalance,
    required bool minhaCotaOnly,
  }) {
    final List<DashboardInsight> insights = [];

    // 1. Alerta de Vale de Caixa negativo (apenas quando ancorado no saldo acumulado)
    if (dailyBalance.accumulatePreviousMonths &&
        dailyBalance.hasNegativeRisk &&
        dailyBalance.minPoint != null) {
      final minPt = dailyBalance.minPoint!;
      final dateStr = DateFormat('dd/MM', 'pt_BR').format(minPt.date);
      insights.add(
        DashboardInsight(
          id: 'cash_valley_negative',
          severity: InsightSeverity.error,
          title: 'Risco de vale no caixa em $dateStr',
          description:
              'Menor saldo projetado de ${minPt.saldo.toCurrency()} no dia $dateStr.',
          iconName: 'warning_amber_rounded',
          tooltip:
              'Identifica o dia do mês em que o saldo acumulado fica mais baixo (negativo), considerando o saldo atual e os lançamentos efetivados e previstos até essa data.',
        ),
      );
    }

    // 2. Despesas superando receitas do mês
    if (thermometer.despesaTotal > thermometer.receitaTotal &&
        thermometer.despesaTotal > 0) {
      final deficit = thermometer.despesaTotal - thermometer.receitaTotal;
      insights.add(
        DashboardInsight(
          id: 'expenses_above_income',
          severity: InsightSeverity.warning,
          title: 'Despesas acima da receita',
          description:
              'As despesas superam as receitas em ${deficit.toCurrency()} neste mês.',
          iconName: 'warning',
          tooltip:
              'Compara a soma total de despesas com a soma total de receitas do mês selecionado (incluindo previstas, quando habilitadas).',
        ),
      );
    }

    // 4. Rigidez orçamentária alta (>= 70%)
    if (budgetRigidity.totalReceitas > 0 &&
        budgetRigidity.comprometimentoFixoEParceladoSobreReceita >= 70.0) {
      final pct = budgetRigidity.comprometimentoFixoEParceladoSobreReceita
          .toStringAsFixed(0);
      insights.add(
        DashboardInsight(
          id: 'high_budget_rigidity',
          severity: InsightSeverity.warning,
          title: '$pct% da receita comprometida',
          description:
              'Fixos e parcelas deixam ${budgetRigidity.margemLivreParaVariaveis.toCurrency()} livres para gastos variáveis.',
          iconName: 'pie_chart_outline_rounded',
          tooltip:
              'Calcula quanto da receita mensal já está comprometido com despesas fixas contínuas e parcelas, mostrando a margem que sobra para gastos variáveis.',
        ),
      );
    }

    // 5. Categoria com forte alta vs média dos últimos 3 meses (>= +20% e > R$ 50)
    final risingCats =
        categoryBreakdown.items
            .where(
              (c) =>
                  c.deltaPercentualVsMedia3m != null &&
                  c.deltaPercentualVsMedia3m! >= 20.0 &&
                  c.valor > 50.0,
            )
            .toList()
          ..sort(
            (a, b) => b.deltaPercentualVsMedia3m!.compareTo(
              a.deltaPercentualVsMedia3m!,
            ),
          );
    if (risingCats.isNotEmpty) {
      final topRising = risingCats.first;
      final pct = topRising.deltaPercentualVsMedia3m!.toStringAsFixed(0);
      insights.add(
        DashboardInsight(
          id: 'category_spike_${topRising.categoryId}',
          severity: InsightSeverity.warning,
          title: '${topRising.name} subiu +$pct%',
          description:
              'Gasto de ${topRising.valor.toCurrency()} contra média trimestral de ${topRising.mediaUltimos3Meses.toCurrency()}.',
          iconName: 'trending_up_rounded',
          tooltip:
              'Destaca categorias com gasto acima de R\$ 50 que subiram pelo menos 20% em relação à média dos últimos 3 meses.',
        ),
      );
    }

    // 6. Próximo alívio de parcelamentos
    final relief = installmentHorizon.proximoAlivio;
    if (relief != null && relief.valorLiberado > 0) {
      final mesLabel = formatShortMonthYear(relief.reliefMonth);
      final qtd = relief.descricoesEncerradas.length;
      final plural = qtd == 1 ? 'parcelamento termina' : 'parcelamentos terminam';
      insights.add(
        DashboardInsight(
          id: 'installment_relief',
          severity: InsightSeverity.success,
          title: 'Alívio de parcelas em $mesLabel',
          description:
              '$qtd $plural e liberam ${relief.valorLiberado.toCurrency()}/mês no orçamento.',
          iconName: 'celebration_rounded',
          tooltip:
              'Aponta o próximo mês em que um ou mais parcelamentos terminam, liberando esse valor mensal no seu orçamento futuro.',
        ),
      );
    }

    // 7. Taxa de poupança saudável (>= 20%)
    if (thermometer.receitaTotal > 0 &&
        thermometer.taxaPoupancaProjetada >= 20.0) {
      final pct = thermometer.taxaPoupancaProjetada.toStringAsFixed(0);
      insights.add(
        DashboardInsight(
          id: 'healthy_savings_rate',
          severity: InsightSeverity.success,
          title: 'Taxa de poupança de $pct%',
          description:
              'Projeção de sobra positiva de ${thermometer.resultadoProjetado.toCurrency()} no mês.',
          iconName: 'savings_outlined',
          tooltip:
              'Exibido quando a sobra projetada (receitas menos despesas) atinge pelo menos 20% da receita total do mês.',
        ),
      );
    }

    // 8. Balanço com terceiros e dependência de reembolso
    if (contactsBalance.totalAReceber > 0 || contactsBalance.totalAPagar > 0) {
      final String depNote = contactsBalance.dependenciaReembolsoPct >= 30.0
          ? ' (${contactsBalance.dependenciaReembolsoPct.toStringAsFixed(0)}% da sobra do mês depende de reembolsos).'
          : '.';
      insights.add(
        DashboardInsight(
          id: 'contacts_balance_summary',
          severity: contactsBalance.dependenciaReembolsoPct >= 30.0
              ? InsightSeverity.warning
              : InsightSeverity.info,
          title: 'Acertos com ${contactsBalance.items.length} contato(s)',
          description:
              'A receber ${contactsBalance.totalAReceber.toCurrency()} e a pagar ${contactsBalance.totalAPagar.toCurrency()}$depNote',
          iconName: 'people_outline_rounded',
          tooltip:
              'Resume valores em aberto com contatos (reembolsos e partilhas pendentes) e alerta quando 30% ou mais da sobra do mês depende de recebê-los.',
        ),
      );
    }

    // 9. Economia ao olhar para Minha Cota (divisões)
    if (categoryBreakdown.economiaPorDivisoes > 0) {
      final prefix = minhaCotaOnly
          ? 'Sua cota real reduz os gastos em'
          : 'Descontando a parte de terceiros, seu gasto cai';
      insights.add(
        DashboardInsight(
          id: 'division_savings',
          severity: InsightSeverity.info,
          title: 'Impacto das divisões',
          description:
              '$prefix ${categoryBreakdown.economiaPorDivisoes.toCurrency()} no mês.',
          iconName: 'pie_chart_outline_rounded',
          tooltip:
              'Mostra a diferença entre o valor bruto das despesas do mês e a sua cota real após descontar a parte de terceiros nas divisões.',
        ),
      );
    }

    // 10. Padrão de gastos variáveis no fim de semana ou dia de pico
    if (spendingPattern.totalVariavel > 0 &&
        spendingPattern.peakWeekday != null) {
      final peak = spendingPattern.peakWeekday!;
      final wkndPct = spendingPattern.weekendSharePct.toStringAsFixed(0);
      insights.add(
        DashboardInsight(
          id: 'spending_pattern_peak',
          severity: InsightSeverity.info,
          title: 'Pico variável na ${peak.label}',
          description:
              '$wkndPct% dos gastos variáveis ocorrem entre sexta e domingo.',
          iconName: 'calendar_today_rounded',
          tooltip:
              'Identifica o dia da semana com maior volume de gastos variáveis (excluindo fixos e parcelados) e a concentração entre sexta e domingo.',
        ),
      );
    }

    return insights;
  }
}

class _CategoryAcc {
  _CategoryAcc({
    required this.categoryId,
    required this.name,
    required this.icone,
    required this.color,
  });

  final String categoryId;
  final String name;
  final String? icone;
  final Color color;
  double valor = 0.0;
  int count = 0;
}

class _HorizonAcc {
  double fixo = 0.0;
  double parcelado = 0.0;
  double avulsoPrevisto = 0.0;
}

class _ParcelSeriesTracker {
  const _ParcelSeriesTracker({
    required this.baseDescription,
    required this.lastMonth,
    required this.lastValue,
  });

  final String baseDescription;
  final DateTime lastMonth;
  final double lastValue;
}

class _ContactAcc {
  _ContactAcc(this.contato);

  final ContatoModel contato;
  double aReceber = 0.0;
  double aPagar = 0.0;
  int count = 0;
}

class _InvoiceProjectionAcc {
  _InvoiceProjectionAcc({
    required this.faturaId,
    required this.cartaoId,
    required this.fallbackCartao,
    required this.fallbackFatura,
  });

  final String? faturaId;
  final String cartaoId;
  final CartaoCreditoModel? fallbackCartao;
  final FaturaModel? fallbackFatura;
  double netTxValor = 0.0;
}
