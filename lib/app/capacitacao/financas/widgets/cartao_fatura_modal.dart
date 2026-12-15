import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/cartao_fatura_service.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/util.dart';

class CartaoFaturaModal extends StatefulWidget {
  const CartaoFaturaModal({
    super.key,
    required this.cartao,
    this.controller,
    this.initialMonth,
    this.onEditCartao,
    this.onNovaCompra,
    this.onEditTransacao,
  });

  final CartaoCreditoModel cartao;
  final FinancasController? controller;
  final DateTime? initialMonth;
  final VoidCallback? onEditCartao;
  final ValueChanged<FaturaModel>? onNovaCompra;
  final ValueChanged<TransacaoModel>? onEditTransacao;

  static Future<void> show(
    BuildContext context, {
    required CartaoCreditoModel cartao,
    FinancasController? controller,
    DateTime? initialMonth,
    VoidCallback? onEditCartao,
    ValueChanged<FaturaModel>? onNovaCompra,
    ValueChanged<TransacaoModel>? onEditTransacao,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(AppSpacing.md),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.roundedXl),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 640,
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.9,
          ),
          child: CartaoFaturaModal(
            cartao: cartao,
            controller: controller,
            initialMonth: initialMonth,
            onEditCartao: onEditCartao,
            onNovaCompra: onNovaCompra,
            onEditTransacao: onEditTransacao,
          ),
        ),
      ),
    );
  }

  @override
  State<CartaoFaturaModal> createState() => _CartaoFaturaModalState();
}

class _CartaoFaturaModalState extends State<CartaoFaturaModal> {
  late DateTime _selectedMonth;
  bool _isBusy = false;

  FinancasController get _controller =>
      widget.controller ?? Core.financasController;

  @override
  void initState() {
    super.initState();
    final base = widget.initialMonth ?? DateTime.now();
    _selectedMonth = DateTime(base.year, base.month);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncSelectedMonth();
      }
    });
  }

  Future<void> _syncSelectedMonth() async {
    try {
      await _controller.syncMonth(_selectedMonth);
    } catch (_) {
      // Ignora falhas de rede em ambiente offline ou controllers de teste parciais.
    }
  }

  CartaoCreditoModel _resolveLiveCartao() {
    final matches = _controller.cartoesList.where(
      (c) => c.id == widget.cartao.id,
    );
    return matches.isNotEmpty ? matches.first : widget.cartao;
  }

  FaturaModel? _findPersistedFatura(String cartaoId) {
    final matches = _controller.faturasList.where(
      (f) =>
          f.cartaoId == cartaoId &&
          f.ano == _selectedMonth.year &&
          f.mes == _selectedMonth.month,
    );
    if (matches.isNotEmpty) return matches.first;

    // Fallback: em cenários pós-migração ou antes de o relacionamento cartaoId
    // propagar no cache, resolve a fatura referenciada pelas compras/pagamentos.
    for (final t in _controller.transacoesList) {
      if (t.cartaoCredito?.id != cartaoId) continue;
      final txFat = t.fatura;
      if (txFat == null || txFat.id.isEmpty) continue;
      final bool matchesMonth =
          (txFat.ano == _selectedMonth.year &&
              txFat.mes == _selectedMonth.month) ||
          (t.dataCompetencia.year == _selectedMonth.year &&
              t.dataCompetencia.month == _selectedMonth.month);
      if (!matchesMonth) continue;
      final listMatch = _controller.faturasList.where((f) => f.id == txFat.id);
      if (listMatch.isNotEmpty) {
        final found = listMatch.first;
        return found.cartaoId.isNotEmpty
            ? found
            : found.copyWith(cartaoId: cartaoId);
      }
      return txFat.cartaoId.isNotEmpty
          ? txFat
          : txFat.copyWith(cartaoId: cartaoId);
    }
    return null;
  }

  FaturaModel _resolveDisplayFatura(
    CartaoCreditoModel cartao,
    FaturaModel? persisted,
  ) {
    if (persisted != null) return persisted;
    final ciclo = CartaoFaturaService.calcularDatasCiclo(
      cartao: cartao,
      ano: _selectedMonth.year,
      mes: _selectedMonth.month,
    );
    return FaturaModel(
      id: 'virtual_${cartao.id}_${ciclo.competenciaKey}',
      userId: cartao.userId,
      cartaoId: cartao.id,
      ano: ciclo.ano,
      mes: ciclo.mes,
      dataFechamento: ciclo.dataFechamento,
      dataVencimento: ciclo.dataVencimento,
    );
  }

  List<TransacaoModel> _filterFaturaTransactions({
    required CartaoCreditoModel cartao,
    required FaturaModel displayFatura,
    required FaturaModel? persistedFatura,
  }) {
    final result = _controller.transacoesList.where((t) {
      if (persistedFatura != null && t.fatura?.id == persistedFatura.id) {
        return true;
      }
      if (t.cartaoCredito?.id != cartao.id) return false;
      if (t.fatura != null && t.fatura!.id.isNotEmpty) {
        if (t.fatura!.id == displayFatura.id) return true;
        if (displayFatura.id.startsWith('virtual_')) {
          return (t.fatura!.ano == _selectedMonth.year &&
                  t.fatura!.mes == _selectedMonth.month) ||
              (t.dataCompetencia.year == _selectedMonth.year &&
                  t.dataCompetencia.month == _selectedMonth.month);
        }
        return false;
      }
      return t.dataCompetencia.year == _selectedMonth.year &&
          t.dataCompetencia.month == _selectedMonth.month;
    }).toList();

    result.sort((a, b) {
      final da = a.dataCompra ?? a.dataCompetencia;
      final db = b.dataCompra ?? b.dataCompetencia;
      return db.compareTo(da);
    });
    return result;
  }

  ({Color bg, Color border, Color fg}) _statusBadgeColors(
    StatusFatura status,
    bool isDark,
  ) {
    switch (status) {
      case StatusFatura.paga:
        return (
          bg: AppColors.pastelSuccessContainer,
          border: AppColors.pastelSuccess,
          fg: AppColors.onPastelSuccessContainer,
        );
      case StatusFatura.parcial:
        return (
          bg: AppColors.pastelWarningContainer,
          border: AppColors.pastelWarning,
          fg: AppColors.onPastelWarningContainer,
        );
      case StatusFatura.fechada:
        return (
          bg: AppColors.pastelInfoContainer,
          border: AppColors.pastelInfo,
          fg: AppColors.onPastelInfoContainer,
        );
      case StatusFatura.aberta:
        return (
          bg: isDark
              ? AppColors.secondaryContainerDark
              : AppColors.secondaryContainerLight,
          border: isDark ? AppColors.secondaryDark : AppColors.secondaryLight,
          fg: isDark
              ? AppColors.onSecondaryContainerDark
              : AppColors.onSecondaryContainerLight,
        );
    }
  }

  Future<FaturaModel?> _ensurePersistedFatura(CartaoCreditoModel cartao) {
    final existing = _findPersistedFatura(cartao.id);
    if (existing != null) return Future.value(existing);
    return _controller.obterOuCriarFatura(
      cartao: cartao,
      ano: _selectedMonth.year,
      mes: _selectedMonth.month,
    );
  }

  Future<void> _openPagarFaturaDialog(
    CartaoCreditoModel cartao,
    FaturaModel displayFatura,
  ) async {
    final List<ContaModel> contas = _controller.contasList.toList();
    if (contas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cadastre uma conta bancária antes de pagar a fatura.'),
        ),
      );
      return;
    }

    final initialValor = displayFatura.valorRestante > 0
        ? displayFatura.valorRestante
        : displayFatura.valorTotal;
    final defaultContaId =
        (cartao.contaPagamentoId != null &&
            contas.any((c) => c.id == cartao.contaPagamentoId))
        ? cartao.contaPagamentoId!
        : contas.first.id;

    final result = await showDialog<_PagamentoFaturaFormResult>(
      context: context,
      builder: (_) => _PagarFaturaDialog(
        competenciaKey: displayFatura.competenciaKey,
        initialValor: initialValor,
        contas: contas,
        initialContaId: defaultContaId,
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      _isBusy = true;
    });

    final persisted = await _ensurePersistedFatura(cartao);
    bool ok = false;
    if (persisted != null) {
      ok = await _controller.registrarPagamentoFatura(
        faturaId: persisted.id,
        contaOrigemId: result.contaId,
        valor: result.valor,
        dataPagamento: result.dataPagamento,
        consolidada: result.consolidada,
        abaterSaldoConta: result.abaterSaldoConta,
        cartaoId: cartao.id,
      );
    }

    if (!mounted) return;
    setState(() {
      _isBusy = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Pagamento registrado na fatura!'
              : 'Erro ao registrar pagamento da fatura.',
        ),
      ),
    );
  }

  Future<void> _openEditarDatasDialog(
    CartaoCreditoModel cartao,
    FaturaModel displayFatura,
  ) async {
    DateTime fechamento = displayFatura.dataFechamento;
    DateTime vencimento = displayFatura.dataVencimento;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final dateFmt = DateFormat('dd/MM/yyyy');
          return AlertDialog(
            title: const Text('Ajustar Datas da Fatura'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Alterar o vencimento atualiza a data de competência das compras desta fatura.',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: fechamento,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          fechamento = picked;
                        });
                      }
                    },
                    icon: const Icon(Icons.lock_clock_outlined, size: 18),
                    label: Text('Fechamento: ${dateFmt.format(fechamento)}'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: vencimento,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          vencimento = picked;
                        });
                      }
                    },
                    icon: const Icon(Icons.event_outlined, size: 18),
                    label: Text('Vencimento: ${dateFmt.format(vencimento)}'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                key: const Key('fatura_salvar_datas_button'),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Salvar datas'),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isBusy = true;
    });

    final persisted = await _ensurePersistedFatura(cartao);
    bool ok = false;
    if (persisted != null) {
      ok = await _controller.atualizarDatasFatura(
        faturaId: persisted.id,
        novaDataFechamento: fechamento,
        novaDataVencimento: vencimento,
      );
    }

    if (!mounted) return;
    setState(() {
      _isBusy = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Datas da fatura atualizadas!'
              : 'Erro ao atualizar datas da fatura.',
        ),
      ),
    );
  }

  Future<void> _estornarPagamento(TransacaoModel pagamento) async {
    setState(() {
      _isBusy = true;
    });
    final ok = await _controller.excluirPagamentoFatura(pagamento);
    if (!mounted) return;
    setState(() {
      _isBusy = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Pagamento estornado da fatura!'
              : 'Erro ao estornar pagamento.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final dateFmt = DateFormat('dd/MM/yyyy');

    return Observer(
      builder: (context) {
        final liveCartao = _resolveLiveCartao();
        final bool isSyncing = _controller.isSyncing;
        final persistedFatura = _findPersistedFatura(liveCartao.id);
        final rawDisplayFatura = _resolveDisplayFatura(
          liveCartao,
          persistedFatura,
        );
        final allMonthTxs = _filterFaturaTransactions(
          cartao: liveCartao,
          displayFatura: rawDisplayFatura,
          persistedFatura: persistedFatura,
        );
        final displayFatura =
            (allMonthTxs.isNotEmpty &&
                rawDisplayFatura.valorTotal == 0 &&
                rawDisplayFatura.valorPago == 0)
            ? CartaoFaturaService.recalcularFatura(
                fatura: rawDisplayFatura,
                transacoes: allMonthTxs,
              )
            : rawDisplayFatura;
        final compras = allMonthTxs.where((t) => !t.isPagamentoFatura).toList();
        final pagamentos = allMonthTxs
            .where((t) => t.isPagamentoFatura)
            .toList();

        final double? limite = liveCartao.limite;
        final double limiteUsado = CartaoFaturaService.calcularLimiteUtilizado(
          cartaoId: liveCartao.id,
          faturas: _controller.faturasList.toList(),
        );
        final double? limiteDisponivel = limite != null
            ? limite - limiteUsado
            : null;

        final Color cardAccent = liveCartao.cor ?? AppColors.primaryLight;
        final badgeStyle = _statusBadgeColors(displayFatura.statusEnum, isDark);
        final double progressValue = displayFatura.valorTotal > 0
            ? (displayFatura.valorPago / displayFatura.valorTotal).clamp(
                0.0,
                1.0,
              )
            : 0.0;

        final monthRaw = DateFormat('MMMM yyyy', 'pt_BR').format(_selectedMonth);
        final monthTitle = monthRaw[0].toUpperCase() + monthRaw.substring(1);

        return Container(
          decoration: AppDecorations.card(
            isDark: isDark,
            borderRadius: AppRadius.roundedXl,
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cabeçalho do cartão
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: cardAccent.withValues(alpha: 0.25),
                      borderRadius: AppRadius.roundedMd,
                    ),
                    child: Icon(
                      Icons.credit_card_rounded,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          liveCartao.nome,
                          style: textTheme.titleLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (limite != null && limiteDisponivel != null)
                          Text(
                            'Limite disponível: ${limiteDisponivel.toCurrency()} de ${limite.toCurrency()}',
                            style: textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          )
                        else
                          Text(
                            'Vence todo dia ${liveCartao.diaVencimento}',
                            style: textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  if (Navigator.of(context).canPop())
                    IconButton(
                      tooltip: 'Fechar',
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  if (widget.onEditCartao != null)
                    OutlinedButton.icon(
                      onPressed: _isBusy ? null : widget.onEditCartao,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Editar cartão'),
                    ),
                  if (widget.onNovaCompra != null)
                    ElevatedButton.icon(
                      onPressed: _isBusy
                          ? null
                          : () => widget.onNovaCompra!(displayFatura),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Nova compra'),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.mdSm),
              // Seletor < Mês/Ano >
              Container(
                decoration: AppDecorations.card(
                  isDark: isDark,
                  borderRadius: AppRadius.roundedMd,
                  shadows: AppShadows.soft,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xxs,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Fatura anterior',
                          icon: const Icon(Icons.chevron_left),
                          onPressed: () {
                            setState(() {
                              _selectedMonth = DateTime(
                                _selectedMonth.year,
                                _selectedMonth.month - 1,
                              );
                            });
                            _syncSelectedMonth();
                          },
                        ),
                        IconButton(
                          tooltip: 'Fatura atual',
                          icon: Icon(
                            Icons.today,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          onPressed: () {
                            final now = DateTime.now();
                            setState(() {
                              _selectedMonth = DateTime(now.year, now.month);
                            });
                            _syncSelectedMonth();
                          },
                        ),
                      ],
                    ),
                    Flexible(
                      child: Text(
                        monthTitle,
                        style: textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Próxima fatura',
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () {
                        setState(() {
                          _selectedMonth = DateTime(
                            _selectedMonth.year,
                            _selectedMonth.month + 1,
                          );
                        });
                        _syncSelectedMonth();
                      },
                    ),
                  ],
                ),
              ),
              if (isSyncing)
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.xs),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
              const SizedBox(height: AppSpacing.mdSm),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Resumo da fatura
                      Container(
                        decoration: AppDecorations.card(
                          isDark: isDark,
                          shadows: AppShadows.soft,
                        ),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.mdSm,
                                    vertical: AppSpacing.xs,
                                  ),
                                  decoration: AppDecorations.badge(
                                    backgroundColor: badgeStyle.bg,
                                    borderColor: badgeStyle.border,
                                  ),
                                  child: Text(
                                    displayFatura.statusEnum.label,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: badgeStyle.fg,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  key: const Key('fatura_editar_datas_button'),
                                  onPressed: _isBusy
                                      ? null
                                      : () => _openEditarDatasDialog(
                                          liveCartao,
                                          displayFatura,
                                        ),
                                  icon: const Icon(
                                    Icons.edit_calendar_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Editar datas'),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.md,
                              runSpacing: AppSpacing.xs,
                              children: [
                                Text(
                                  'Fechamento: ${dateFmt.format(displayFatura.dataFechamento)}',
                                  style: textTheme.bodySmall,
                                ),
                                Text(
                                  'Vencimento: ${dateFmt.format(displayFatura.dataVencimento)}',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.mdSm),
                            Wrap(
                              spacing: AppSpacing.md,
                              runSpacing: AppSpacing.sm,
                              children: [
                                _MetricPill(
                                  label: 'Total',
                                  value: displayFatura.valorTotal.toCurrency(),
                                ),
                                _MetricPill(
                                  label: 'Pago',
                                  value: displayFatura.valorPago.toCurrency(),
                                ),
                                _MetricPill(
                                  label: 'Restante',
                                  value: displayFatura.valorRestante
                                      .toCurrency(),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.mdSm),
                            ClipRRect(
                              borderRadius: AppRadius.roundedFull,
                              child: LinearProgressIndicator(
                                value: progressValue,
                                minHeight: 8,
                                backgroundColor: isDark
                                    ? AppColors.borderDark
                                    : AppColors.borderLight,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  displayFatura.statusEnum.isPaga
                                      ? AppColors.pastelSuccess
                                      : AppColors.primaryLight,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.mdSm),
                            Wrap(
                              alignment: WrapAlignment.end,
                              children: [
                                ElevatedButton.icon(
                                  key: const Key('fatura_pagar_button'),
                                  onPressed: _isBusy
                                      ? null
                                      : () => _openPagarFaturaDialog(
                                          liveCartao,
                                          displayFatura,
                                        ),
                                  icon: const Icon(
                                    Icons.payments_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Pagar fatura'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (pagamentos.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Pagamentos realizados',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ...pagamentos.map(
                          (pag) => Container(
                            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                            decoration: AppDecorations.card(
                              isDark: isDark,
                              backgroundColor: AppColors.pastelSuccessContainer
                                  .withValues(alpha: isDark ? 0.16 : 0.6),
                              borderColor: AppColors.pastelSuccess,
                              shadows: AppShadows.none,
                            ),
                            child: Material(
                              type: MaterialType.transparency,
                              borderRadius: AppRadius.roundedLg,
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                leading: const Icon(
                                  Icons.check_circle_outline_rounded,
                                  color: AppColors.onPastelSuccessContainer,
                                ),
                                title: Text(
                                  pag.descricao,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  '${dateFmt.format(pag.dataCompetencia)}${pag.conta != null ? ' • ${pag.conta!.name}' : ''}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: AppSpacing.xs,
                                  children: [
                                    Text(
                                      pag.valor.toCurrency(),
                                      style: textTheme.labelLarge,
                                    ),
                                    IconButton(
                                      tooltip: 'Estornar pagamento',
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 20,
                                      ),
                                      onPressed: _isBusy
                                          ? null
                                          : () => _estornarPagamento(pag),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Lançamentos da fatura (${compras.length})',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (compras.isEmpty && isSyncing)
                        const Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (compras.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: AppDecorations.card(
                            isDark: isDark,
                            shadows: AppShadows.none,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 32,
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondaryLight,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'Nenhuma compra lançada nesta fatura.',
                                style: textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      else
                        ...compras.map((tx) {
                          final bool isEstorno =
                              tx.tipo == TipoTransacao.receita.value;
                          final Color badgeColor = isEstorno
                              ? AppColors.pastelSuccessContainer
                              : (tx.categoria?.cor?.withValues(alpha: 0.25) ??
                                    AppColors.tertiaryContainerLight);
                          final DateTime compraDt =
                              tx.dataCompra ?? tx.dataCompetencia;
                          return Container(
                            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                            decoration: AppDecorations.card(
                              isDark: isDark,
                              shadows: AppShadows.none,
                            ),
                            child: Material(
                              type: MaterialType.transparency,
                              borderRadius: AppRadius.roundedLg,
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                onTap: widget.onEditTransacao != null
                                    ? () => widget.onEditTransacao!(tx)
                                    : null,
                                leading: CircleAvatar(
                                  backgroundColor: badgeColor,
                                  child: Icon(
                                    AppIcons.resolve(
                                      tx.categoria?.icone,
                                      fallback: Icons.credit_card_outlined,
                                    ),
                                    size: 20,
                                    color: isDark
                                        ? AppColors.textPrimaryDark
                                        : AppColors.textPrimaryLight,
                                  ),
                                ),
                                title: Text(
                                  tx.descricao,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  'Compra ${dateFmt.format(compraDt)}${tx.categoria != null ? ' • ${tx.categoria!.name}' : ''}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: Text(
                                  '${isEstorno ? '+' : '-'}${tx.valor.toCurrency()}',
                                  style: textTheme.labelLarge?.copyWith(
                                    color: isEstorno
                                        ? AppColors.onPastelSuccessContainer
                                        : (isDark
                                              ? AppColors.textPrimaryDark
                                              : AppColors.textPrimaryLight),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PagamentoFaturaFormResult {
  const _PagamentoFaturaFormResult({
    required this.valor,
    required this.contaId,
    required this.dataPagamento,
    required this.consolidada,
    required this.abaterSaldoConta,
  });

  final double valor;
  final String contaId;
  final DateTime dataPagamento;
  final bool consolidada;
  final bool abaterSaldoConta;
}

class _PagarFaturaDialog extends StatefulWidget {
  const _PagarFaturaDialog({
    required this.competenciaKey,
    required this.initialValor,
    required this.contas,
    required this.initialContaId,
  });

  final String competenciaKey;
  final double initialValor;
  final List<ContaModel> contas;
  final String initialContaId;

  @override
  State<_PagarFaturaDialog> createState() => _PagarFaturaDialogState();
}

class _PagarFaturaDialogState extends State<_PagarFaturaDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _valorCtrl;
  late String _selectedContaId;
  DateTime _dataPagamento = DateTime.now();
  bool _abaterSaldoConta = true;

  @override
  void initState() {
    super.initState();
    _valorCtrl = TextEditingController(text: widget.initialValor.toPtBr());
    _selectedContaId = widget.initialContaId;
  }

  @override
  void dispose() {
    _valorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd/MM/yyyy');
    return AlertDialog(
      title: Text('Pagar fatura (${widget.competenciaKey})'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('pagamento_fatura_valor_field'),
                controller: _valorCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Valor do pagamento (R\$)',
                  helperText: 'Você pode informar um valor parcial ou total.',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final parsed = evaluateMathExpression(v ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Informe um valor maior que zero.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedContaId,
                decoration: const InputDecoration(
                  labelText: 'Conta pagadora',
                  border: OutlineInputBorder(),
                ),
                items: widget.contas
                    .map(
                      (c) => DropdownMenuItem<String>(
                        value: c.id,
                        child: Text(
                          '${c.name} (${c.saldoAtual.toCurrency()})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedContaId = val;
                    });
                  }
                },
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dataPagamento,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null && mounted) {
                    setState(() {
                      _dataPagamento = picked;
                    });
                  }
                },
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text('Data: ${dateFmt.format(_dataPagamento)}'),
              ),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile(
                key: const Key('pagamento_fatura_abater_saldo_switch'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Abater do saldo da conta'),
                subtitle: const Text(
                  'Desative para dar baixa em faturas já pagas sem alterar o saldo atual.',
                ),
                value: _abaterSaldoConta,
                onChanged: (val) {
                  setState(() {
                    _abaterSaldoConta = val;
                  });
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          key: const Key('pagamento_fatura_confirmar_button'),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final parsed = evaluateMathExpression(_valorCtrl.text);
              if (parsed != null && parsed > 0) {
                Navigator.of(context).pop(
                  _PagamentoFaturaFormResult(
                    valor: parsed,
                    contaId: _selectedContaId,
                    dataPagamento: _dataPagamento,
                    consolidada: true,
                    abaterSaldoConta: _abaterSaldoConta,
                  ),
                );
              }
            }
          },
          child: const Text('Confirmar pagamento'),
        ),
      ],
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: textTheme.bodySmall),
        Text(value, style: textTheme.titleMedium),
      ],
    );
  }
}
