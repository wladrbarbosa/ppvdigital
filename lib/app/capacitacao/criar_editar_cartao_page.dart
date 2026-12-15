import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/cartao_fatura_service.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/routes.g.dart';
import 'package:ppvdigital/util.dart';
import 'package:routefly/routefly.dart';

Route routeBuilder(BuildContext context, RouteSettings settings) {
  final args = settings.arguments;
  String? lastRoute;
  CartaoCreditoModel? editingItem;

  if (args is String) {
    lastRoute = args;
  } else if (args is Map) {
    lastRoute = args['lastRoute'] as String?;
    editingItem = args['cartao'] as CartaoCreditoModel?;
  }
  lastRoute ??= routePaths.capacitacao.financas;

  return DialogRoute(
    context: context,
    settings: settings,
    builder: (context) => PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (lastRoute != null) {
          Routefly.navigate(lastRoute);
        }
      },
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.roundedLg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: CriarEditarCartaoPage(
            editingItem: editingItem,
            lastRoute: lastRoute,
          ),
        ),
      ),
    ),
  );
}

class CriarEditarCartaoPage extends StatefulWidget {
  const CriarEditarCartaoPage({
    super.key,
    this.editingItem,
    this.lastRoute,
    this.controller,
    this.referenceDate,
  });

  final CartaoCreditoModel? editingItem;
  final String? lastRoute;
  final FinancasController? controller;
  final DateTime? referenceDate;

  @override
  State<CriarEditarCartaoPage> createState() => _CriarEditarCartaoPageState();
}

class _CriarEditarCartaoPageState extends State<CriarEditarCartaoPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _diaVencimentoController = TextEditingController(text: '10');
  final _diaFechamentoController = TextEditingController(text: '7');
  final _limiteController = TextEditingController();

  ModoFechamentoCartao _modoFechamento = ModoFechamentoCartao.diasAntes;
  String? _contaPagamentoId;
  Color _selectedColor = AppColors.customizablePastelColors.first;
  bool _arquivado = false;
  bool _isLoading = false;

  FinancasController get _controller =>
      widget.controller ?? Core.financasController;

  @override
  void initState() {
    super.initState();
    final item = widget.editingItem;
    if (item != null) {
      _nomeController.text = item.nome;
      _diaVencimentoController.text = item.diaVencimento.toString();
      _modoFechamento = item.modoFechamentoEnum;
      _diaFechamentoController.text = item.diaFechamento.toString();
      if (item.limite != null) {
        _limiteController.text = item.limite!.toPtBr();
      }
      _contaPagamentoId = item.contaPagamentoId;
      _selectedColor = item.cor ?? AppColors.customizablePastelColors.first;
      _arquivado = item.arquivado;
    }

    _diaVencimentoController.addListener(_onScheduleFieldsChanged);
    _diaFechamentoController.addListener(_onScheduleFieldsChanged);
  }

  void _onScheduleFieldsChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _diaVencimentoController.removeListener(_onScheduleFieldsChanged);
    _diaFechamentoController.removeListener(_onScheduleFieldsChanged);
    _nomeController.dispose();
    _diaVencimentoController.dispose();
    _diaFechamentoController.dispose();
    _limiteController.dispose();
    super.dispose();
  }

  void _closePage() {
    if (widget.lastRoute != null) {
      Routefly.navigate(widget.lastRoute!);
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  CicloFaturaDatas _buildPreviewCycle() {
    final ref = widget.referenceDate ?? DateTime.now();
    final int parsedVenc = int.tryParse(_diaVencimentoController.text.trim()) ??
        10;
    final int safeVenc = parsedVenc.clamp(1, 31);
    final int parsedFech = int.tryParse(_diaFechamentoController.text.trim()) ??
        (_modoFechamento.isDiasAntes ? 7 : 1);
    final int safeFech = _modoFechamento.isDiasAntes
        ? parsedFech.clamp(1, 28)
        : parsedFech.clamp(1, 31);

    final previewCartao = CartaoCreditoModel(
      id: 'preview',
      userId: '',
      nome: '',
      modoFechamento: _modoFechamento.value,
      diaFechamento: safeFech,
      diaVencimento: safeVenc,
    );

    return CartaoFaturaService.calcularDatasCiclo(
      cartao: previewCartao,
      ano: ref.year,
      mes: ref.month,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final String nome = _nomeController.text.trim();
    final int diaVenc = int.parse(_diaVencimentoController.text.trim());
    final int diaFech = int.parse(_diaFechamentoController.text.trim());
    final String limiteText = _limiteController.text.trim();
    final double? limite = limiteText.isEmpty
        ? null
        : evaluateMathExpression(limiteText);
    final String corHex = _selectedColor.toHex();

    bool success = false;
    if (widget.editingItem != null) {
      final updated = widget.editingItem!.copyWith(
        nome: nome,
        modoFechamento: _modoFechamento.value,
        diaFechamento: diaFech,
        diaVencimento: diaVenc,
        limite: limite,
        contaPagamentoId: _contaPagamentoId,
        corHex: corHex,
        arquivado: _arquivado,
      );
      success = await _controller.updateCartao(updated);
    } else {
      final created = await _controller.createCartao(
        nome: nome,
        modoFechamento: _modoFechamento.value,
        diaFechamento: diaFech,
        diaVencimento: diaVenc,
        limite: limite,
        contaPagamentoId: _contaPagamentoId,
        corHex: corHex,
        arquivado: _arquivado,
      );
      success = created != null;
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cartão salvo com sucesso!')),
      );
      _closePage();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao salvar cartão.')),
      );
    }
  }

  Future<void> _delete() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir cartão'),
        content: const Text(
          'Deseja realmente remover este cartão? Recomendamos arquivá-lo se houver faturas históricas que você deseja preservar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            key: const Key('cartao_confirmar_exclusao_button'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.onPastelErrorContainer,
              backgroundColor: AppColors.pastelErrorContainer,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() {
      _isLoading = true;
    });

    final bool success = await _controller.deleteCartao(widget.editingItem!.id);

    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cartão excluído com sucesso!')),
      );
      _closePage();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao excluir cartão.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final dateFmt = DateFormat('dd/MM/yyyy');
    final preview = _buildPreviewCycle();
    final List<ContaModel> contas = _controller.contasList.toList();
    final bool hasContaSelected =
        _contaPagamentoId != null &&
        contas.any((c) => c.id == _contaPagamentoId);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.mdLg,
      ),
      child: Form(
        key: _formKey,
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
                    Icons.credit_card_rounded,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    widget.editingItem == null
                        ? 'Novo Cartão de Crédito'
                        : 'Editar Cartão de Crédito',
                    style: textTheme.titleLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: 'Fechar',
                  icon: const Icon(Icons.close),
                  onPressed: _closePage,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Divider(
              color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('cartao_nome_field'),
              controller: _nomeController,
              decoration: const InputDecoration(
                labelText: 'Nome do Cartão',
                hintText: 'Ex.: Nubank Ultravioleta',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Insira o nome do cartão.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('cartao_vencimento_field'),
              controller: _diaVencimentoController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Dia do Vencimento (1 a 31)',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final parsed = int.tryParse(value?.trim() ?? '');
                if (parsed == null || parsed < 1 || parsed > 31) {
                  return 'Informe um dia entre 1 e 31.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Regra de Fechamento da Fatura',
              style: textTheme.labelLarge,
            ),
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
                      final current =
                          int.tryParse(_diaFechamentoController.text.trim()) ??
                          7;
                      if (current < 1 || current > 28) {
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
              key: const Key('cartao_fechamento_field'),
              controller: _diaFechamentoController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: _modoFechamento.isDiasAntes
                    ? 'Dias antes do vencimento (1 a 28)'
                    : 'Dia fixo de fechamento (1 a 31)',
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                final parsed = int.tryParse(value?.trim() ?? '');
                if (_modoFechamento.isDiasAntes) {
                  if (parsed == null || parsed < 1 || parsed > 28) {
                    return 'Informe um número entre 1 e 28 dias.';
                  }
                } else {
                  if (parsed == null || parsed < 1 || parsed > 31) {
                    return 'Informe um dia entre 1 e 31.';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.mdSm),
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
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.event_available_rounded,
                    color: AppColors.onPastelInfoContainer,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Prévia do ciclo atual',
                          style: textTheme.labelLarge?.copyWith(
                            color: isDark
                                ? AppColors.pastelInfo
                                : AppColors.onPastelInfoContainer,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Fechamento: ${dateFmt.format(preview.dataFechamento)} • Vencimento: ${dateFmt.format(preview.dataVencimento)}',
                          style: textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.onPastelInfoContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('cartao_limite_field'),
              controller: _limiteController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Limite do Cartão (R\$ — opcional)',
                hintText: 'Ex.: 5000,00',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return null;
                final parsed = evaluateMathExpression(text);
                if (parsed == null || parsed < 0) {
                  return 'Informe um limite numérico válido.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String?>(
              key: const Key('cartao_conta_pagamento_dropdown'),
              isExpanded: true,
              initialValue: hasContaSelected ? _contaPagamentoId : null,
              decoration: const InputDecoration(
                labelText: 'Conta de Pagamento Padrão (opcional)',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String?>(
                  child: Text('Nenhuma conta padrão'),
                ),
                ...contas.map(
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
                  key: Key('cartao_cor_${color.toHex()}'),
                  onTap: () {
                    setState(() {
                      _selectedColor = color;
                    });
                  },
                  child: Container(
                    width: 34,
                    height: 34,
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
                            size: 18,
                            color: color.computeLuminance() > 0.55
                                ? AppColors.textPrimaryLight
                                : AppColors.surfaceLight,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
            if (widget.editingItem != null) ...[
              const SizedBox(height: AppSpacing.md),
              SwitchListTile(
                key: const Key('cartao_arquivado_switch'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Arquivar cartão'),
                subtitle: const Text(
                  'Oculta o cartão de novas compras preservando faturas antigas.',
                ),
                value: _arquivado,
                onChanged: (val) {
                  setState(() {
                    _arquivado = val;
                  });
                },
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                if (widget.editingItem != null)
                  ElevatedButton.icon(
                    key: const Key('cartao_excluir_button'),
                    onPressed: _isLoading ? null : _delete,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Excluir'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.pastelErrorContainer,
                      foregroundColor: AppColors.onPastelErrorContainer,
                    ),
                  )
                else
                  const SizedBox.shrink(),
                ElevatedButton.icon(
                  key: const Key('cartao_salvar_button'),
                  onPressed: _isLoading ? null : _save,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_rounded),
                  label: const Text('Salvar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
