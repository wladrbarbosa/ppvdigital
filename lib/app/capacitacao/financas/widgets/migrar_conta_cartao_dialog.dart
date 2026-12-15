import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/cartao_fatura_service.dart';
import 'package:ppvdigital/controllers/backup_controller.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/util.dart';

class MigrarContaCartaoDialog extends StatefulWidget {
  const MigrarContaCartaoDialog({
    super.key,
    required this.contaOrigem,
    this.controller,
    this.transacoesDaConta,
    this.onBackupShortcut,
  });

  final ContaModel contaOrigem;
  final FinancasController? controller;
  final List<TransacaoModel>? transacoesDaConta;
  final VoidCallback? onBackupShortcut;

  static Future<bool?> show(
    BuildContext context, {
    required ContaModel contaOrigem,
    FinancasController? controller,
    List<TransacaoModel>? transacoesDaConta,
    VoidCallback? onBackupShortcut,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(AppSpacing.md),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.roundedXl),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 580,
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.9,
          ),
          child: MigrarContaCartaoDialog(
            contaOrigem: contaOrigem,
            controller: controller,
            transacoesDaConta: transacoesDaConta,
            onBackupShortcut: onBackupShortcut,
          ),
        ),
      ),
    );
  }

  @override
  State<MigrarContaCartaoDialog> createState() =>
      _MigrarContaCartaoDialogState();
}

class _MigrarContaCartaoDialogState extends State<MigrarContaCartaoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _diaVencimentoController = TextEditingController();
  final _diaFechamentoController = TextEditingController(text: '7');
  final _limiteController = TextEditingController();

  int _step = 0; // 0 = Configurar, 1 = Prévia, 2 = Execução
  ModoFechamentoCartao _modoFechamento = ModoFechamentoCartao.diasAntes;
  String? _contaPagamentoId;
  Color _selectedColor = AppColors.customizablePastelColors.first;
  bool _excluirContaAntiga = true;
  bool _isExecuting = false;
  bool _isLoadingTransactions = false;

  late List<TransacaoModel> _todasTransacoesConta;
  MigracaoCartaoPlano? _plano;
  MigracaoContaResultado? _resultado;
  final Set<String> _faturasPassadasPagas = {};

  FinancasController get _controller =>
      widget.controller ?? Core.financasController;

  @override
  void initState() {
    super.initState();
    _nomeController.text = widget.contaOrigem.name;
    _todasTransacoesConta = _collectInitialTransactions();
    final int suggestedDay = CartaoFaturaService.sugerirDiaVencimento(
      _todasTransacoesConta,
    );
    _diaVencimentoController.text = suggestedDay.toString();

    final otherAccounts = _controller.contasList
        .where((c) => c.id != widget.contaOrigem.id)
        .toList();
    if (otherAccounts.isNotEmpty) {
      _contaPagamentoId = otherAccounts.first.id;
    }

    if (widget.transacoesDaConta == null) {
      _isLoadingTransactions = true;
      _loadAccountTransactions();
    }
  }

  List<TransacaoModel> _collectInitialTransactions() {
    if (widget.transacoesDaConta != null) {
      return List.from(widget.transacoesDaConta!);
    }
    return _controller.transacoesList
        .where(
          (t) =>
              t.conta?.id == widget.contaOrigem.id ||
              t.contaDestino?.id == widget.contaOrigem.id,
        )
        .toList();
  }

  Future<void> _loadAccountTransactions() async {
    try {
      List<TransacaoModel> txs;
      try {
        // Busca completa remotamente (forceLocal padrão = false) para incluir faturas futuras.
        txs = await _controller.repository.getTransacoes(
          usuarioId: widget.contaOrigem.userId,
          contaIds: [widget.contaOrigem.id],
        );
      } catch (_) {
        txs = await _controller.repository.getTransacoes(
          usuarioId: widget.contaOrigem.userId,
          contaIds: [widget.contaOrigem.id],
          forceLocal: true,
        );
      }
      if (!mounted) return;
      final merged = <String, TransacaoModel>{
        for (final t in _todasTransacoesConta) t.id: t,
        for (final t in txs) t.id: t,
      };
      setState(() {
        _todasTransacoesConta = merged.values.toList();
        if (_step == 0) {
          final day = CartaoFaturaService.sugerirDiaVencimento(
            _todasTransacoesConta,
          );
          _diaVencimentoController.text = day.toString();
        } else if (_step == 1) {
          final card = _buildConfiguredCard();
          _plano = CartaoFaturaService.planejarMigracaoContaParaCartao(
            contaOrigem: widget.contaOrigem,
            todasTransacoesDaConta: _todasTransacoesConta,
            cartaoConfigurado: card,
          );
        }
      });
    } catch (_) {
      // Silencioso em fakes parciais ou ambiente offline
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingTransactions = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _diaVencimentoController.dispose();
    _diaFechamentoController.dispose();
    _limiteController.dispose();
    super.dispose();
  }

  CartaoCreditoModel _buildConfiguredCard() {
    final int diaVenc =
        int.tryParse(_diaVencimentoController.text.trim()) ?? 10;
    final int diaFech = int.tryParse(_diaFechamentoController.text.trim()) ?? 7;
    final String limiteStr = _limiteController.text.trim();
    final double? limite = limiteStr.isEmpty
        ? null
        : evaluateMathExpression(limiteStr);

    return CartaoCreditoModel(
      id: 'migrated_${widget.contaOrigem.id}',
      userId: widget.contaOrigem.userId,
      nome: _nomeController.text.trim(),
      modoFechamento: _modoFechamento.value,
      diaFechamento: diaFech,
      diaVencimento: diaVenc,
      limite: limite,
      contaPagamentoId: _contaPagamentoId,
      corHex: _selectedColor.toHex(),
    );
  }

  void _goToPreview() {
    if (!_formKey.currentState!.validate()) return;
    final card = _buildConfiguredCard();
    final plano = CartaoFaturaService.planejarMigracaoContaParaCartao(
      contaOrigem: widget.contaOrigem,
      todasTransacoesDaConta: _todasTransacoesConta,
      cartaoConfigurado: card,
    );
    setState(() {
      _plano = plano;
      final validPastKeys = _extractPastUnpaidKeys(plano);
      _faturasPassadasPagas.removeWhere((k) => !validPastKeys.contains(k));
      _step = 1;
    });
  }

  Set<String> _extractPastUnpaidKeys(MigracaoCartaoPlano plano) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return {
      for (final f in plano.faturas)
        if (_isPastUnpaid(f, today)) f.competenciaKey,
    };
  }

  bool _isPastUnpaid(MigracaoFaturaPreview f, DateTime today) {
    final venc = DateTime(
      f.dataVencimento.year,
      f.dataVencimento.month,
      f.dataVencimento.day,
    );
    return venc.isBefore(today) && (f.valorTotal - f.valorPago) > 0.009;
  }

  Future<void> _executeMigration() async {
    final card = _plano?.cartaoConfigurado ?? _buildConfiguredCard();
    setState(() {
      _step = 2;
      _isExecuting = true;
      _resultado = null;
    });

    final result = await _controller.migrarContaParaCartao(
      contaOrigem: widget.contaOrigem,
      todasTransacoesDaConta: _todasTransacoesConta,
      cartaoConfigurado: card,
      excluirContaAntiga: _excluirContaAntiga,
      faturasPassadasComoPagas: Set<String>.from(_faturasPassadasPagas),
    );

    if (!mounted) return;
    setState(() {
      _isExecuting = false;
      _resultado = result;
    });
  }

  Future<void> _triggerBackupShortcut() async {
    if (widget.onBackupShortcut != null) {
      widget.onBackupShortcut!();
      return;
    }
    if (Core.getIt.isRegistered<BackupController>()) {
      await Core.getIt<BackupController>().downloadManualBackup();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Backup local iniciado antes da migração.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Acesse Início → Backup para salvar uma cópia antes.'),
      ),
    );
  }

  void _closeDialog([bool result = false]) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: _selectedColor.withValues(alpha: 0.25),
                  borderRadius: AppRadius.roundedMd,
                ),
                child: Icon(
                  Icons.auto_fix_high_rounded,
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
                      'Converter em Cartão de Crédito',
                      style: textTheme.titleLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Origem: ${widget.contaOrigem.name}',
                      style: textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (!_isExecuting && Navigator.of(context).canPop())
                IconButton(
                  tooltip: 'Fechar',
                  icon: const Icon(Icons.close),
                  onPressed: () => _closeDialog(_resultado?.sucesso ?? false),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              _StepBadge(
                index: 1,
                label: 'Configurar',
                active: _step == 0,
                done: _step > 0,
              ),
              _StepBadge(
                index: 2,
                label: 'Prévia',
                active: _step == 1,
                done: _step > 1,
              ),
              _StepBadge(
                index: 3,
                label: 'Migrar',
                active: _step == 2,
                done: _resultado?.sucesso ?? false,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Divider(
            color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
          ),
          if (_isLoadingTransactions)
            const LinearProgressIndicator(minHeight: 2),
          const SizedBox(height: AppSpacing.sm),
          Flexible(
            child: SingleChildScrollView(
              child: switch (_step) {
                0 => _buildConfigStep(context, isDark),
                1 => _buildPreviewStep(context, isDark),
                _ => _buildExecutionStep(context, isDark),
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _buildFooterActions(),
        ],
      ),
    );
  }

  Widget _buildConfigStep(BuildContext context, bool isDark) {
    final textTheme = Theme.of(context).textTheme;
    final otherContas = _controller.contasList
        .where((c) => c.id != widget.contaOrigem.id)
        .toList();
    final bool hasContaPagamento =
        _contaPagamentoId != null &&
        otherContas.any((c) => c.id == _contaPagamentoId);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.mdSm),
            decoration: AppDecorations.card(
              isDark: isDark,
              backgroundColor: AppColors.pastelInfoContainer.withValues(
                alpha: isDark ? 0.16 : 0.75,
              ),
              borderColor: AppColors.pastelInfo,
              shadows: AppShadows.none,
            ),
            child: Text(
              'Suas compras históricas serão agrupadas em faturas mensais preservando categorias, divisões e recorrências.',
              style: textTheme.bodySmall?.copyWith(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.onPastelInfoContainer,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            key: const Key('migrar_nome_field'),
            controller: _nomeController,
            decoration: const InputDecoration(
              labelText: 'Nome do Cartão',
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Informe o nome do cartão.';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            key: const Key('migrar_vencimento_field'),
            controller: _diaVencimentoController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Dia de Vencimento (sugerido pelo histórico)',
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              final p = int.tryParse(v?.trim() ?? '');
              if (p == null || p < 1 || p > 31) {
                return 'Informe um dia entre 1 e 31.';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Regra de Fechamento', style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ChoiceChip(
                label: Text(ModoFechamentoCartao.diasAntes.label),
                selected: _modoFechamento.isDiasAntes,
                onSelected: (_) {
                  setState(() {
                    _modoFechamento = ModoFechamentoCartao.diasAntes;
                    final cur =
                        int.tryParse(_diaFechamentoController.text.trim()) ?? 7;
                    if (cur < 1 || cur > 28) {
                      _diaFechamentoController.text = '7';
                    }
                  });
                },
              ),
              ChoiceChip(
                label: Text(ModoFechamentoCartao.diaFixo.label),
                selected: _modoFechamento.isDiaFixo,
                onSelected: (_) {
                  setState(() {
                    _modoFechamento = ModoFechamentoCartao.diaFixo;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            key: const Key('migrar_fechamento_field'),
            controller: _diaFechamentoController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: _modoFechamento.isDiasAntes
                  ? 'Dias antes do vencimento (1 a 28)'
                  : 'Dia fixo de fechamento (1 a 31)',
              border: const OutlineInputBorder(),
            ),
            validator: (v) {
              final p = int.tryParse(v?.trim() ?? '');
              if (_modoFechamento.isDiasAntes) {
                if (p == null || p < 1 || p > 28) {
                  return 'Informe um valor entre 1 e 28.';
                }
              } else if (p == null || p < 1 || p > 31) {
                return 'Informe um dia entre 1 e 31.';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            key: const Key('migrar_limite_field'),
            controller: _limiteController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Limite do Cartão (R\$ — opcional)',
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              final txt = v?.trim() ?? '';
              if (txt.isEmpty) return null;
              final parsed = evaluateMathExpression(txt);
              if (parsed == null || parsed < 0) {
                return 'Informe um limite numérico válido.';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String?>(
            key: const Key('migrar_conta_pagamento_dropdown'),
            isExpanded: true,
            initialValue: hasContaPagamento ? _contaPagamentoId : null,
            decoration: const InputDecoration(
              labelText: 'Conta de Pagamento Padrão (opcional)',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem<String?>(
                child: Text('Nenhuma conta padrão'),
              ),
              ...otherContas.map(
                (c) => DropdownMenuItem<String?>(
                  value: c.id,
                  child: Text(c.name, overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
            onChanged: (val) {
              setState(() {
                _contaPagamentoId = val;
              });
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Cor do Cartão', style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: AppColors.customizablePastelColors.map((color) {
              final bool isSelected =
                  _selectedColor.toARGB32() == color.toARGB32();
              return GestureDetector(
                key: Key('migrar_cor_${color.toHex()}'),
                onTap: () {
                  setState(() {
                    _selectedColor = color;
                  });
                },
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? (isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight)
                          : (isDark
                                ? AppColors.borderDark
                                : AppColors.borderLight),
                      width: isSelected ? 2.5 : 1.0,
                    ),
                  ),
                  child: isSelected
                      ? Icon(
                          Icons.check,
                          size: 16,
                          color: color.computeLuminance() > 0.55
                              ? AppColors.textPrimaryLight
                              : AppColors.surfaceLight,
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewStep(BuildContext context, bool isDark) {
    final textTheme = Theme.of(context).textTheme;
    final dateFmt = DateFormat('dd/MM/yyyy');
    final plano = _plano!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _PreviewCountCard(
              label: 'Faturas',
              count: '${plano.totalFaturas}',
              isDark: isDark,
            ),
            _PreviewCountCard(
              label: 'Compras/Estornos',
              count: '${plano.totalComprasMigraveis}',
              isDark: isDark,
            ),
            _PreviewCountCard(
              label: 'Pagamentos',
              count: '${plano.totalPagamentosMigraveis}',
              isDark: isDark,
            ),
          ],
        ),
        if (plano.excecoes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.mdSm),
            decoration: AppDecorations.card(
              isDark: isDark,
              backgroundColor: AppColors.pastelWarningContainer.withValues(
                alpha: isDark ? 0.16 : 0.85,
              ),
              borderColor: AppColors.pastelWarning,
              shadows: AppShadows.none,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${plano.excecoes.length} exceção(ões) detectada(s)',
                  style: textTheme.labelLarge?.copyWith(
                    color: isDark
                        ? AppColors.pastelWarning
                        : AppColors.onPastelWarningContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                ...plano.excecoes
                    .take(4)
                    .map(
                      (ex) => Text(
                        '• ${ex.transacao.descricao}: ${ex.motivo}',
                        style: textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Builder(
          builder: (context) {
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);
            final pastUnpaidKeys = plano.faturas
                .where((f) => _isPastUnpaid(f, today))
                .map((f) => f.competenciaKey)
                .toList();
            final bool allPastSelected =
                pastUnpaidKeys.isNotEmpty &&
                pastUnpaidKeys.every(_faturasPassadasPagas.contains);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text('Faturas previstas', style: textTheme.titleMedium),
                    if (pastUnpaidKeys.isNotEmpty)
                      TextButton.icon(
                        key: const Key('migrar_marcar_todas_passadas_button'),
                        onPressed: () {
                          setState(() {
                            if (allPastSelected) {
                              _faturasPassadasPagas.removeAll(pastUnpaidKeys);
                            } else {
                              _faturasPassadasPagas.addAll(pastUnpaidKeys);
                            }
                          });
                        },
                        icon: Icon(
                          allPastSelected
                              ? Icons.check_box_rounded
                              : Icons.done_all_rounded,
                          size: 18,
                        ),
                        label: Text(
                          allPastSelected
                              ? 'Desmarcar todas passadas'
                              : 'Marcar todas passadas',
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (plano.faturas.isEmpty)
                  Text(
                    'Nenhuma transação encontrada para migrar nesta conta.',
                    style: textTheme.bodySmall,
                  )
                else
                  ...plano.faturas.map((f) {
                    final bool showPastToggle = _isPastUnpaid(f, today);
                    final bool marcadaPaga =
                        showPastToggle &&
                        _faturasPassadasPagas.contains(f.competenciaKey);
                    final StatusFatura effectiveStatus = marcadaPaga
                        ? StatusFatura.paga
                        : StatusFatura.fromString(f.status);

                    return Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: AppDecorations.card(
                        isDark: isDark,
                        shadows: AppShadows.none,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${f.mes.toString().padLeft(2, '0')}/${f.ano} • ${f.compras.length} item(ns)',
                                      style: textTheme.labelLarge,
                                    ),
                                    const SizedBox(height: AppSpacing.xxs),
                                    Wrap(
                                      spacing: AppSpacing.xs,
                                      runSpacing: AppSpacing.xxs,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          'Venc. ${dateFmt.format(f.dataVencimento)}',
                                          style: textTheme.bodySmall,
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.xs,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                effectiveStatus ==
                                                    StatusFatura.paga
                                                ? AppColors
                                                      .pastelSuccessContainer
                                                : (effectiveStatus ==
                                                          StatusFatura.parcial
                                                      ? AppColors
                                                            .pastelWarningContainer
                                                      : AppColors
                                                            .pastelInfoContainer),
                                            borderRadius: AppRadius.roundedSm,
                                          ),
                                          child: Text(
                                            effectiveStatus.label,
                                            style: textTheme.labelSmall
                                                ?.copyWith(
                                                  color:
                                                      effectiveStatus ==
                                                          StatusFatura.paga
                                                      ? AppColors
                                                            .onPastelSuccessContainer
                                                      : (effectiveStatus ==
                                                                StatusFatura
                                                                    .parcial
                                                            ? AppColors
                                                                  .onPastelWarningContainer
                                                            : AppColors
                                                                  .onPastelInfoContainer),
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                f.valorTotal.toCurrency(),
                                style: textTheme.labelLarge,
                              ),
                            ],
                          ),
                          if (showPastToggle) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Material(
                              type: MaterialType.transparency,
                              borderRadius: AppRadius.roundedMd,
                              clipBehavior: Clip.antiAlias,
                              child: CheckboxListTile(
                                key: Key(
                                  'migrar_fatura_paga_${f.competenciaKey}',
                                ),
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                title: const Text('Migrar fatura como paga'),
                                subtitle: const Text(
                                  'Dá baixa histórica sem alterar o saldo das contas.',
                                ),
                                value: marcadaPaga,
                                onChanged: (val) {
                                  setState(() {
                                    if (val ?? false) {
                                      _faturasPassadasPagas.add(
                                        f.competenciaKey,
                                      );
                                    } else {
                                      _faturasPassadasPagas.remove(
                                        f.competenciaKey,
                                      );
                                    }
                                  });
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: AppDecorations.card(
            isDark: isDark,
            shadows: AppShadows.none,
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: AppRadius.roundedLg,
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              key: const Key('migrar_excluir_conta_switch'),
              title: const Text('Excluir conta antiga após migrar'),
              subtitle: const Text(
                'Desative para manter a conta antiga zerada como histórico.',
              ),
              value: _excluirContaAntiga,
              onChanged: (val) {
                setState(() {
                  _excluirContaAntiga = val;
                });
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          children: [
            OutlinedButton.icon(
              key: const Key('migrar_backup_shortcut_button'),
              onPressed: _triggerBackupShortcut,
              icon: const Icon(Icons.backup_outlined, size: 18),
              label: const Text('Fazer backup antes'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExecutionStep(BuildContext context, bool isDark) {
    final textTheme = Theme.of(context).textTheme;
    if (_isExecuting || _resultado == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: AppSpacing.md),
            Text('Convertendo conta e gerando faturas...'),
          ],
        ),
      );
    }

    final res = _resultado!;
    if (res.sucesso) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: AppDecorations.card(
          isDark: isDark,
          backgroundColor: AppColors.pastelSuccessContainer.withValues(
            alpha: isDark ? 0.16 : 0.85,
          ),
          borderColor: AppColors.pastelSuccess,
          shadows: AppShadows.none,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.onPastelSuccessContainer,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Migração concluída com sucesso!',
                    style: textTheme.titleMedium?.copyWith(
                      color: isDark
                          ? AppColors.pastelSuccess
                          : AppColors.onPastelSuccessContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Faturas geradas: ${res.faturasCriadas} • Transações migradas: ${res.transacoesMigradas}',
              style: textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppDecorations.card(
        isDark: isDark,
        backgroundColor: AppColors.pastelErrorContainer.withValues(
          alpha: isDark ? 0.16 : 0.85,
        ),
        borderColor: AppColors.pastelError,
        shadows: AppShadows.none,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Não foi possível concluir a migração',
            style: textTheme.titleMedium?.copyWith(
              color: isDark
                  ? AppColors.pastelError
                  : AppColors.onPastelErrorContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            res.erro ?? 'Erro inesperado durante a migração.',
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildFooterActions() {
    if (_step == 0) {
      return Wrap(
        alignment: WrapAlignment.end,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          TextButton(
            onPressed: () => _closeDialog(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton.icon(
            key: const Key('migrar_avancar_previa_button'),
            onPressed: _isLoadingTransactions ? null : _goToPreview,
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: const Text('Avançar para Prévia'),
          ),
        ],
      );
    }

    if (_step == 1) {
      return Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _step = 0;
              });
            },
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: const Text('Voltar'),
          ),
          ElevatedButton.icon(
            key: const Key('migrar_executar_button'),
            onPressed: _executeMigration,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Executar Migração'),
          ),
        ],
      );
    }

    if (_isExecuting) {
      return const SizedBox.shrink();
    }

    final bool ok = _resultado?.sucesso ?? false;
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: AppSpacing.sm,
      children: [
        if (!ok)
          OutlinedButton(
            onPressed: () {
              setState(() {
                _step = 1;
              });
            },
            child: const Text('Voltar'),
          ),
        ElevatedButton(
          key: const Key('migrar_concluir_button'),
          onPressed: () => _closeDialog(ok),
          child: const Text('Concluir'),
        ),
      ],
    );
  }
}

class _StepBadge extends StatelessWidget {
  const _StepBadge({
    required this.index,
    required this.label,
    required this.active,
    required this.done,
  });

  final int index;
  final String label;
  final bool active;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg;
    final Color border;
    final Color fg;
    if (done) {
      bg = AppColors.pastelSuccessContainer;
      border = AppColors.pastelSuccess;
      fg = AppColors.onPastelSuccessContainer;
    } else if (active) {
      bg = isDark
          ? AppColors.primaryContainerDark
          : AppColors.primaryContainerLight;
      border = isDark ? AppColors.primaryDark : AppColors.primaryLight;
      fg = isDark
          ? AppColors.onPrimaryContainerDark
          : AppColors.onPrimaryContainerLight;
    } else {
      bg = isDark ? AppColors.surfaceDark : AppColors.backgroundLight;
      border = isDark ? AppColors.borderDark : AppColors.borderLight;
      fg = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: AppDecorations.badge(
        backgroundColor: bg,
        borderColor: border,
      ),
      child: Text(
        '$index. $label',
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _PreviewCountCard extends StatelessWidget {
  const _PreviewCountCard({
    required this.label,
    required this.count,
    required this.isDark,
  });

  final String label;
  final String count;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 110),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.mdSm,
        vertical: AppSpacing.sm,
      ),
      decoration: AppDecorations.card(
        isDark: isDark,
        shadows: AppShadows.none,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(count, style: textTheme.titleLarge),
          Text(label, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}
