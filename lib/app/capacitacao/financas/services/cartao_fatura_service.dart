import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';

/// Datas calculadas para uma competência mensal (ano/mês) de um cartão de crédito.
class CicloFaturaDatas {
  const CicloFaturaDatas({
    required this.ano,
    required this.mes,
    required this.dataFechamento,
    required this.dataVencimento,
  });

  final int ano;
  final int mes;
  final DateTime dataFechamento;
  final DateTime dataVencimento;

  String get competenciaKey => '$ano-${mes.toString().padLeft(2, '0')}';
}

/// Representação visual de uma fatura agrupada no dia do vencimento na lista de transações.
class FaturaGrupoVisual {
  const FaturaGrupoVisual({
    required this.fatura,
    required this.cartao,
    required this.transacoes,
    required this.totalExibido,
    required this.autoExpandir,
  });

  final FaturaModel fatura;
  final CartaoCreditoModel? cartao;
  final List<TransacaoModel> transacoes;
  final double totalExibido;
  final bool autoExpandir;

  String get groupKey => '${fatura.id}_${fatura.competenciaKey}';
}

/// Resultado do agrupamento de transações de um dia entre faturas colapsáveis e itens avulsos.
class TransacoesDiaAgrupadas {
  const TransacoesDiaAgrupadas({
    required this.gruposFatura,
    required this.transacoesAvulsas,
  });

  final List<FaturaGrupoVisual> gruposFatura;
  final List<TransacaoModel> transacoesAvulsas;
}

/// Prévia de uma fatura mensal gerada durante o planejamento de migração de conta para cartão.
class MigracaoFaturaPreview {
  const MigracaoFaturaPreview({
    required this.ano,
    required this.mes,
    required this.dataFechamento,
    required this.dataVencimento,
    required this.compras,
    required this.pagamentos,
    required this.valorTotal,
    required this.valorPago,
    required this.status,
  });

  final int ano;
  final int mes;
  final DateTime dataFechamento;
  final DateTime dataVencimento;
  final List<TransacaoModel> compras;
  final List<TransacaoModel> pagamentos;
  final double valorTotal;
  final double valorPago;
  final String status;

  String get competenciaKey => '$ano-${mes.toString().padLeft(2, '0')}';
}

/// Transação atípica encontrada na conta de origem durante a análise prévia de migração.
class MigracaoExcecaoItem {
  const MigracaoExcecaoItem({
    required this.transacao,
    required this.motivo,
  });

  final TransacaoModel transacao;
  final String motivo;
}

/// Plano completo (*dry-run*) gerado antes da conversão de uma conta em cartão de crédito.
class MigracaoCartaoPlano {
  const MigracaoCartaoPlano({
    required this.contaOrigem,
    required this.cartaoConfigurado,
    required this.faturas,
    required this.excecoes,
  });

  final ContaModel contaOrigem;
  final CartaoCreditoModel cartaoConfigurado;
  final List<MigracaoFaturaPreview> faturas;
  final List<MigracaoExcecaoItem> excecoes;

  int get totalFaturas => faturas.length;

  int get totalComprasMigraveis =>
      faturas.fold(0, (sum, f) => sum + f.compras.length);

  int get totalPagamentosMigraveis =>
      faturas.fold(0, (sum, f) => sum + f.pagamentos.length);
}

/// Serviço puro de domínio para cálculo de ciclos de cartão, recálculo de faturas,
/// agrupamento visual e planejamento de migração de contas legadas.
abstract final class CartaoFaturaService {
  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Normaliza `(ano, mes)` permitindo offsets relativos de mês (ex.: `mes = 0` ou `13`).
  static ({int ano, int mes}) _normalizeYearMonth(int ano, int mes) {
    final normalized = DateTime(ano, mes);
    return (ano: normalized.year, mes: normalized.month);
  }

  /// Retorna o último dia válido do mês informado (tratando anos bissextos).
  static int _daysInMonth(int ano, int mes) {
    return DateTime(ano, mes + 1, 0).day;
  }

  /// Calcula a data de vencimento válida para `(ano, mes)` respeitando o último dia do mês.
  static DateTime calcularDataVencimento(int ano, int mes, int diaVencimento) {
    final norm = _normalizeYearMonth(ano, mes);
    final int maxDay = _daysInMonth(norm.ano, norm.mes);
    final int safeDay = diaVencimento.clamp(1, maxDay);
    return DateTime(norm.ano, norm.mes, safeDay);
  }

  /// Calcula fechamento e vencimento para uma competência mensal do cartão.
  static CicloFaturaDatas calcularDatasCiclo({
    required CartaoCreditoModel cartao,
    required int ano,
    required int mes,
  }) {
    final norm = _normalizeYearMonth(ano, mes);
    final DateTime vencimento = calcularDataVencimento(
      norm.ano,
      norm.mes,
      cartao.diaVencimento,
    );

    final DateTime fechamento;
    if (cartao.modoFechamentoEnum.isDiasAntes) {
      final int diasAntes = cartao.diaFechamento.clamp(1, 28);
      fechamento = vencimento.subtract(Duration(days: diasAntes));
    } else {
      // No modo dia fixo: se diaFechamento < diaVencimento ocorre no próprio mês;
      // caso contrário ocorre no mês anterior ao vencimento.
      final bool mesmoMes = cartao.diaFechamento < cartao.diaVencimento;
      final fechNorm = mesmoMes
          ? norm
          : _normalizeYearMonth(norm.ano, norm.mes - 1);
      final int maxDay = _daysInMonth(fechNorm.ano, fechNorm.mes);
      final int safeFechDay = cartao.diaFechamento.clamp(1, maxDay);
      fechamento = DateTime(fechNorm.ano, fechNorm.mes, safeFechDay);
    }

    return CicloFaturaDatas(
      ano: norm.ano,
      mes: norm.mes,
      dataFechamento: fechamento,
      dataVencimento: vencimento,
    );
  }

  /// Determina automaticamente em qual competência de fatura entra uma compra feita em [dataCompra].
  ///
  /// Compras realizadas estritamente antes da data de fechamento entram no ciclo corrente;
  /// compras feitas no dia do fechamento ou depois avançam para a fatura seguinte.
  static CicloFaturaDatas determinarCompetenciaParaCompra({
    required CartaoCreditoModel cartao,
    required DateTime dataCompra,
  }) {
    final DateTime compraDia = _dateOnly(dataCompra);

    // Avalia os ciclos candidatos em ordem cronológica ao redor do mês da compra.
    for (int offset = -1; offset <= 2; offset++) {
      final ciclo = calcularDatasCiclo(
        cartao: cartao,
        ano: compraDia.year,
        mes: compraDia.month + offset,
      );
      if (compraDia.isBefore(_dateOnly(ciclo.dataFechamento))) {
        return ciclo;
      }
    }

    return calcularDatasCiclo(
      cartao: cartao,
      ano: compraDia.year,
      mes: compraDia.month + 1,
    );
  }

  /// Lista uma janela contínua de ciclos próximos para seleção manual em formulários/modais.
  static List<CicloFaturaDatas> listarCompetenciasProximas({
    required CartaoCreditoModel cartao,
    required DateTime referencia,
    int mesesAntes = 6,
    int mesesDepois = 18,
  }) {
    final List<CicloFaturaDatas> list = [];
    for (int offset = -mesesAntes; offset <= mesesDepois; offset++) {
      list.add(
        calcularDatasCiclo(
          cartao: cartao,
          ano: referencia.year,
          mes: referencia.month + offset,
        ),
      );
    }
    return list;
  }

  static StatusFatura _deriveStatus({
    required double valorTotal,
    required double valorPago,
    required DateTime dataFechamento,
    required DateTime hoje,
  }) {
    if (valorTotal > 0 && valorPago >= valorTotal - 0.01) {
      return StatusFatura.paga;
    }
    if (valorPago > 0.009) {
      return StatusFatura.parcial;
    }
    if (!_dateOnly(hoje).isBefore(_dateOnly(dataFechamento))) {
      return StatusFatura.fechada;
    }
    return StatusFatura.aberta;
  }

  /// Recalcula `valorTotal`, `valorPago` e `status` de [fatura] a partir de suas transações.
  static FaturaModel recalcularFatura({
    required FaturaModel fatura,
    required List<TransacaoModel> transacoes,
    DateTime? hoje,
  }) {
    double brutoCompras = 0.0;
    double pago = 0.0;

    for (final t in transacoes) {
      if (t.fatura?.id != fatura.id) continue;
      if (t.isPagamentoFatura) {
        if (t.consolidada) {
          pago += t.valor;
        }
      } else if (t.tipo == TipoTransacao.despesa.value) {
        brutoCompras += t.valor;
      } else if (t.tipo == TipoTransacao.receita.value) {
        brutoCompras -= t.valor;
      }
    }

    final double total = brutoCompras < 0 ? 0.0 : brutoCompras;
    final StatusFatura novoStatus = _deriveStatus(
      valorTotal: total,
      valorPago: pago,
      dataFechamento: fatura.dataFechamento,
      hoje: hoje ?? DateTime.now(),
    );

    return fatura.copyWith(
      valorTotal: total,
      valorPago: pago,
      status: novoStatus.value,
    );
  }

  /// Soma o valor em aberto (`valorRestante`) de todas as faturas não quitadas de um cartão.
  static double calcularLimiteUtilizado({
    required String cartaoId,
    required List<FaturaModel> faturas,
  }) {
    double utilizado = 0.0;
    for (final f in faturas) {
      if (f.cartaoId != cartaoId) continue;
      if (f.statusEnum.isPaga) continue;
      utilizado += f.valorRestante;
    }
    return utilizado;
  }

  /// Calcula o limite disponível do cartão ou `null` quando não há limite configurado.
  static double? calcularLimiteDisponivel({
    required CartaoCreditoModel cartao,
    required List<FaturaModel> faturas,
  }) {
    final double? limite = cartao.limite;
    if (limite == null) return null;
    final double utilizado = calcularLimiteUtilizado(
      cartaoId: cartao.id,
      faturas: faturas,
    );
    return limite - utilizado;
  }

  /// Agrupa transações de cartão por fatura e separa itens avulsos para exibição diária.
  ///
  /// Na visão global (sem filtro específico de conta bancária e sem filtro explícito
  /// por `pagamento_fatura`), os registros de pagamento não são repetidos como itens
  /// avulsos pois já constam no resumo do cabeçalho da fatura.
  static TransacoesDiaAgrupadas agruparTransacoesDiaComFaturas({
    required List<TransacaoModel> dayTransactions,
    required Map<String, FaturaModel> faturasById,
    required Map<String, CartaoCreditoModel> cartoesById,
    String query = '',
    Set<String> selectedContaIds = const {},
    Set<String> selectedCartaoIds = const {},
    bool incluirPagamentosFatura = false,
  }) {
    final Map<String, List<TransacaoModel>> porFatura = {};
    final List<TransacaoModel> avulsas = [];
    final bool hasSearch = query.trim().isNotEmpty;
    final bool showPaymentsAsRows =
        selectedContaIds.isNotEmpty || incluirPagamentosFatura;

    for (final t in dayTransactions) {
      if (t.isPagamentoFatura) {
        final String? pagCartaoId =
            (t.cartaoCredito != null && t.cartaoCredito!.id.isNotEmpty)
            ? t.cartaoCredito!.id
            : (t.fatura != null && t.fatura!.cartaoId.isNotEmpty
                  ? t.fatura!.cartaoId
                  : null);
        final bool hideBecauseCardSelected =
            !incluirPagamentosFatura &&
            pagCartaoId != null &&
            selectedCartaoIds.contains(pagCartaoId);
        if (showPaymentsAsRows && !hideBecauseCardSelected) {
          avulsas.add(t);
        }
        continue;
      }

      final String? faturaId = t.fatura?.id;
      if (t.isCartaoCredito && faturaId != null && faturaId.isNotEmpty) {
        (porFatura[faturaId] ??= []).add(t);
      } else {
        avulsas.add(t);
      }
    }

    final List<FaturaGrupoVisual> grupos = [];
    for (final entry in porFatura.entries) {
      final List<TransacaoModel> items = entry.value;
      final FaturaModel? faturaFromMap = faturasById[entry.key];
      final FaturaModel? faturaStub = items.first.fatura;
      final FaturaModel? resolvedFatura = faturaFromMap ?? faturaStub;
      if (resolvedFatura == null) {
        avulsas.addAll(items);
        continue;
      }

      final String resolvedCartaoId = resolvedFatura.cartaoId.isNotEmpty
          ? resolvedFatura.cartaoId
          : (items.first.cartaoCredito?.id ?? '');
      final CartaoCreditoModel? cartao =
          cartoesById[resolvedCartaoId] ?? items.first.cartaoCredito;

      double totalExibido = 0.0;
      for (final item in items) {
        if (item.tipo == TipoTransacao.receita.value) {
          totalExibido -= item.valor;
        } else {
          totalExibido += item.valor;
        }
      }

      grupos.add(
        FaturaGrupoVisual(
          fatura: resolvedFatura,
          cartao: cartao,
          transacoes: items,
          totalExibido: totalExibido < 0 ? 0.0 : totalExibido,
          autoExpandir: hasSearch,
        ),
      );
    }

    return TransacoesDiaAgrupadas(
      gruposFatura: grupos,
      transacoesAvulsas: avulsas,
    );
  }

  /// Sugere o dia de vencimento mais frequente dentre as despesas/receitas de uma conta legada.
  static int sugerirDiaVencimento(List<TransacaoModel> transacoesDaConta) {
    final Map<int, int> counts = {};
    for (final t in transacoesDaConta) {
      if (t.tipo == TipoTransacao.transferencia.value || t.isPagamentoFatura) {
        continue;
      }
      final int day = t.dataCompetencia.day;
      counts[day] = (counts[day] ?? 0) + 1;
    }
    if (counts.isEmpty) return 10;

    int bestDay = 10;
    int bestCount = -1;
    for (final entry in counts.entries) {
      if (entry.value > bestCount) {
        bestCount = entry.value;
        bestDay = entry.key;
      }
    }
    return bestDay;
  }

  /// Constrói o plano *dry-run* de migração de uma conta bancária legada para cartão de crédito.
  static MigracaoCartaoPlano planejarMigracaoContaParaCartao({
    required ContaModel contaOrigem,
    required List<TransacaoModel> todasTransacoesDaConta,
    required CartaoCreditoModel cartaoConfigurado,
  }) {
    final Map<String, ({int ano, int mes, List<TransacaoModel> compras, List<TransacaoModel> pagamentos})>
        buckets = {};
    final List<MigracaoExcecaoItem> excecoes = [];

    String keyFor(int ano, int mes) => '$ano-${mes.toString().padLeft(2, '0')}';

    void ensureBucket(int ano, int mes) {
      final k = keyFor(ano, mes);
      buckets.putIfAbsent(
        k,
        () => (
          ano: ano,
          mes: mes,
          compras: <TransacaoModel>[],
          pagamentos: <TransacaoModel>[],
        ),
      );
    }

    for (final t in todasTransacoesDaConta) {
      final dt = t.dataCompetencia;
      if (t.tipo == TipoTransacao.transferencia.value) {
        if (t.contaDestino?.id == contaOrigem.id && t.conta?.id != contaOrigem.id) {
          ensureBucket(dt.year, dt.month);
          buckets[keyFor(dt.year, dt.month)]!.pagamentos.add(t);
        } else {
          excecoes.add(
            MigracaoExcecaoItem(
              transacao: t,
              motivo: 'Transferência saindo da conta ou sem conta pagadora distinta',
            ),
          );
        }
        continue;
      }

      if (t.conta?.id == contaOrigem.id) {
        ensureBucket(dt.year, dt.month);
        buckets[keyFor(dt.year, dt.month)]!.compras.add(t);
      }
    }

    final sortedKeys = buckets.keys.toList()..sort();
    final List<MigracaoFaturaPreview> faturas = [];
    final DateTime hoje = _dateOnly(DateTime.now());

    for (final k in sortedKeys) {
      final b = buckets[k]!;
      final ciclo = calcularDatasCiclo(
        cartao: cartaoConfigurado,
        ano: b.ano,
        mes: b.mes,
      );

      double bruto = 0.0;
      for (final c in b.compras) {
        if (c.tipo == TipoTransacao.receita.value) {
          bruto -= c.valor;
        } else {
          bruto += c.valor;
        }
      }
      final double valorTotal = bruto < 0 ? 0.0 : bruto;
      final double valorPago = b.pagamentos
          .where((p) => p.consolidada)
          .fold(0.0, (sum, p) => sum + p.valor);

      final StatusFatura status = _deriveStatus(
        valorTotal: valorTotal,
        valorPago: valorPago,
        dataFechamento: ciclo.dataFechamento,
        hoje: hoje,
      );

      faturas.add(
        MigracaoFaturaPreview(
          ano: b.ano,
          mes: b.mes,
          dataFechamento: ciclo.dataFechamento,
          dataVencimento: ciclo.dataVencimento,
          compras: b.compras,
          pagamentos: b.pagamentos,
          valorTotal: valorTotal,
          valorPago: valorPago,
          status: status.value,
        ),
      );
    }

    return MigracaoCartaoPlano(
      contaOrigem: contaOrigem,
      cartaoConfigurado: cartaoConfigurado,
      faturas: faturas,
      excecoes: excecoes,
    );
  }
}
