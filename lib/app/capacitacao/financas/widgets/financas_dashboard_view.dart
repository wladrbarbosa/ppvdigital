import 'dart:convert';

import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/financas_dashboard_logic.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/dashboard/accounts_and_contacts_cards.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/dashboard/category_and_rigidity_cards.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/dashboard/dashboard_insights_strip.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/dashboard/evolution_and_horizon_cards.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/dashboard/thermometer_and_balance_cards.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/seletor_mes_widget.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/fatura_model.dart';

/// Aba principal de Dashboard Financeiro reunindo os 9 blocos gráficos,
/// faixa de insights automáticos e filtros interativos persistidos localmente.
class FinancasDashboardView extends StatefulWidget {
  const FinancasDashboardView({
    super.key,
    required this.selectedMonth,
    required this.displayMonth,
    required this.onMonthChanged,
    required this.activeUserId,
    this.referenceToday,
  });

  final DateTime selectedMonth;
  final DateTime displayMonth;
  final ValueChanged<DateTime> onMonthChanged;
  final String activeUserId;
  final DateTime? referenceToday;

  @override
  State<FinancasDashboardView> createState() => _FinancasDashboardViewState();
}

class _FinancasDashboardViewState extends State<FinancasDashboardView> {
  static const String _prefsKey = 'financas_dashboard_prefs';

  bool _minhaCotaOnly = false;
  bool _incluirPrevistas = true;
  int _evolutionMonths = 6;
  int _horizonMonths = 6;
  int _spendingWindowMonths = 1;
  bool _contactsAllOpen = true;
  bool _dailyBalanceAccumulate = true;
  final Set<String> _selectedContaIds = {};
  final Set<String> _selectedCartaoIds = {};
  bool _prefsLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    try {
      final raw = await Core.financasController.repository.getSetting(
        _prefsKey,
      );
      if (raw != null && raw.isNotEmpty && mounted) {
        final map = json.decode(raw) as Map<String, dynamic>;
        setState(() {
          if (map['minhaCotaOnly'] is bool) {
            _minhaCotaOnly = map['minhaCotaOnly'] as bool;
          }
          if (map['incluirPrevistas'] is bool) {
            _incluirPrevistas = map['incluirPrevistas'] as bool;
          }
          if (map['evolutionMonths'] is int) {
            final v = map['evolutionMonths'] as int;
            _evolutionMonths = v == 12 ? 12 : 6;
          }
          if (map['horizonMonths'] is int) {
            final v = map['horizonMonths'] as int;
            _horizonMonths = v == 12 ? 12 : 6;
          }
          if (map['spendingWindowMonths'] is int) {
            final v = map['spendingWindowMonths'] as int;
            _spendingWindowMonths = v == 3 ? 3 : 1;
          }
          if (map['contactsAllOpen'] is bool) {
            _contactsAllOpen = map['contactsAllOpen'] as bool;
          }
          if (map['dailyBalanceAccumulate'] is bool) {
            _dailyBalanceAccumulate = map['dailyBalanceAccumulate'] as bool;
          }
          if (map['selectedContaIds'] is List) {
            _selectedContaIds
              ..clear()
              ..addAll((map['selectedContaIds'] as List).cast<String>());
          }
          if (map['selectedCartaoIds'] is List) {
            _selectedCartaoIds
              ..clear()
              ..addAll((map['selectedCartaoIds'] as List).cast<String>());
          }
        });
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() {
          _prefsLoaded = true;
        });
      }
    }
  }

  void _persistPrefs() {
    if (!_prefsLoaded) return;
    try {
      final map = {
        'minhaCotaOnly': _minhaCotaOnly,
        'incluirPrevistas': _incluirPrevistas,
        'evolutionMonths': _evolutionMonths,
        'horizonMonths': _horizonMonths,
        'spendingWindowMonths': _spendingWindowMonths,
        'contactsAllOpen': _contactsAllOpen,
        'dailyBalanceAccumulate': _dailyBalanceAccumulate,
        'selectedContaIds': _selectedContaIds.toList(),
        'selectedCartaoIds': _selectedCartaoIds.toList(),
      };
      Core.financasController.repository.saveSetting(
        _prefsKey,
        json.encode(map),
      );
    } catch (_) {}
  }

  Future<void> _openAccountsFilterDialog(List<ContaModel> contas) async {
    final Set<String> tempSelection = Set<String>.from(_selectedContaIds);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Filtrar por Contas'),
              content: SizedBox(
                width: 340,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: contas.map((c) {
                      final bool checked = tempSelection.contains(c.id);
                      return CheckboxListTile(
                        title: Text(c.name),
                        value: checked,
                        onChanged: (val) {
                          setDialogState(() {
                            if (val == true) {
                              tempSelection.add(c.id);
                            } else {
                              tempSelection.remove(c.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setDialogState(() {
                      tempSelection.clear();
                    });
                  },
                  child: const Text('Todas'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(false),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(true),
                  child: const Text('Aplicar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() {
        _selectedContaIds
          ..clear()
          ..addAll(tempSelection);
      });
      _persistPrefs();
    }
  }

  Future<void> _openCardsFilterDialog(List<CartaoCreditoModel> cartoes) async {
    final Set<String> tempSelection = Set<String>.from(_selectedCartaoIds);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Filtrar por Cartões'),
              content: SizedBox(
                width: 340,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: cartoes.map((c) {
                      final bool checked = tempSelection.contains(c.id);
                      return CheckboxListTile(
                        title: Text(c.nome),
                        subtitle: Text(
                          'Vence dia ${c.diaVencimento}${c.arquivado ? ' • Arquivado' : ''}',
                        ),
                        value: checked,
                        onChanged: (val) {
                          setDialogState(() {
                            if (val == true) {
                              tempSelection.add(c.id);
                            } else {
                              tempSelection.remove(c.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setDialogState(() {
                      tempSelection.clear();
                    });
                  },
                  child: const Text('Todos'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(false),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(true),
                  child: const Text('Aplicar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() {
        _selectedCartaoIds
          ..clear()
          ..addAll(tempSelection);
      });
      _persistPrefs();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Observer(
      builder: (context) {
        final ctrl = Core.financasController;
        final allTransactions = ctrl.transacoesList.toList();
        final contas = ctrl.contasList.toList();
        final cartoes = ctrl.cartoesList.toList();
        final faturas = ctrl.faturasList.toList();
        final contatos = ctrl.contatosList.toList();
        final bool isSyncing = ctrl.isSyncing;

        final Set<String> validContaIds = {for (final c in contas) c.id};
        final Set<String> effectiveSelectedContas = _selectedContaIds
            .where(validContaIds.contains)
            .toSet();
        final Set<String> validCartaoIds = {for (final c in cartoes) c.id};
        final Set<String> effectiveSelectedCartoes = _selectedCartaoIds
            .where(validCartaoIds.contains)
            .toSet();
        final Map<String, FaturaModel> faturasById = {
          for (final f in faturas) f.id: f,
        };

        if (allTransactions.isEmpty &&
            contas.isEmpty &&
            cartoes.isEmpty &&
            isSyncing) {
          return Column(
            children: [
              SeletorMesWidget(
                selectedMonth: widget.displayMonth,
                onMonthChanged: widget.onMonthChanged,
              ),
              const LinearProgressIndicator(minHeight: 2),
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
          );
        }

        final snapshot = FinancasDashboardLogic.buildSnapshot(
          allTransactions: allTransactions,
          contas: contas,
          contatos: contatos,
          selectedMonth: widget.selectedMonth,
          activeUserId: widget.activeUserId,
          minhaCotaOnly: _minhaCotaOnly,
          incluirPrevistas: _incluirPrevistas,
          selectedContaIds: effectiveSelectedContas,
          selectedCartaoIds: effectiveSelectedCartoes,
          cartoes: cartoes,
          faturasById: faturasById,
          evolutionMonths: _evolutionMonths,
          horizonMonths: _horizonMonths,
          spendingWindowMonths: _spendingWindowMonths,
          contactsAllOpen: _contactsAllOpen,
          dailyBalanceAccumulate: _dailyBalanceAccumulate,
          referenceToday: widget.referenceToday,
        );

        return Column(
          children: [
            SeletorMesWidget(
              selectedMonth: widget.displayMonth,
              onMonthChanged: widget.onMonthChanged,
            ),
            if (isSyncing) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final bool isTwoCol = constraints.maxWidth >= 900;

                  final thermometerCard = MonthlyThermometerCard(
                    data: snapshot.thermometer,
                    incluirPrevistas: _incluirPrevistas,
                  );
                  final dailyCurveCard = DailyBalanceCurveCard(
                    data: snapshot.dailyBalance,
                    accumulatePreviousMonths: _dailyBalanceAccumulate,
                    onAccumulateChanged: (val) {
                      setState(() => _dailyBalanceAccumulate = val);
                      _persistPrefs();
                    },
                  );
                  final categoryCard = CategoryBreakdownCard(
                    data: snapshot.categoryBreakdown,
                    minhaCotaOnly: _minhaCotaOnly,
                  );
                  final rigidityCard = BudgetRigidityCard(
                    data: snapshot.budgetRigidity,
                  );
                  final evolutionCard = MonthlyEvolutionCard(
                    data: snapshot.monthlyEvolution,
                    monthsCount: _evolutionMonths,
                    onMonthsCountChanged: (val) {
                      setState(() => _evolutionMonths = val);
                      _persistPrefs();
                    },
                  );
                  final horizonCard = InstallmentHorizonCard(
                    data: snapshot.installmentHorizon,
                    horizonMonths: _horizonMonths,
                    onHorizonMonthsChanged: (val) {
                      setState(() => _horizonMonths = val);
                      _persistPrefs();
                    },
                  );
                  final patternCard = SpendingPatternCard(
                    data: snapshot.spendingPattern,
                    windowMonths: _spendingWindowMonths,
                    onWindowMonthsChanged: (val) {
                      setState(() => _spendingWindowMonths = val);
                      _persistPrefs();
                    },
                  );
                  final accountCard = AccountProjectionCard(
                    data: snapshot.accountProjection,
                  );
                  final contactsCard = ContactsBalanceCard(
                    data: snapshot.contactsBalance,
                    allOpenMode: _contactsAllOpen,
                    onModeChanged: (val) {
                      setState(() => _contactsAllOpen = val);
                      _persistPrefs();
                    },
                  );

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      96,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildControlsBar(
                          context,
                          isDark: isDark,
                          contas: contas,
                          effectiveSelectedContas: effectiveSelectedContas,
                          cartoes: cartoes,
                          effectiveSelectedCartoes: effectiveSelectedCartoes,
                        ),
                        if (snapshot.insights.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          DashboardInsightsStrip(insights: snapshot.insights),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        if (isTwoCol) ...[
                          _TwoColRow(
                            left: thermometerCard,
                            right: dailyCurveCard,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _TwoColRow(
                            left: categoryCard,
                            right: rigidityCard,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _TwoColRow(
                            left: evolutionCard,
                            right: horizonCard,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _TwoColRow(
                            left: patternCard,
                            right: accountCard,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          contactsCard,
                        ] else ...[
                          thermometerCard,
                          const SizedBox(height: AppSpacing.md),
                          dailyCurveCard,
                          const SizedBox(height: AppSpacing.md),
                          categoryCard,
                          const SizedBox(height: AppSpacing.md),
                          rigidityCard,
                          const SizedBox(height: AppSpacing.md),
                          evolutionCard,
                          const SizedBox(height: AppSpacing.md),
                          horizonCard,
                          const SizedBox(height: AppSpacing.md),
                          patternCard,
                          const SizedBox(height: AppSpacing.md),
                          accountCard,
                          const SizedBox(height: AppSpacing.md),
                          contactsCard,
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildControlsBar(
    BuildContext context, {
    required bool isDark,
    required List<ContaModel> contas,
    required Set<String> effectiveSelectedContas,
    required List<CartaoCreditoModel> cartoes,
    required Set<String> effectiveSelectedCartoes,
  }) {
    final Color activeBg = isDark
        ? AppColors.primaryContainerDark
        : AppColors.primaryContainerLight;
    final Color activeFg = isDark
        ? AppColors.onPrimaryContainerDark
        : AppColors.onPrimaryContainerLight;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Tooltip(
          message:
              'Considera apenas a sua parcela nas despesas/receitas divididas e oculta reembolsos para evitar dupla contagem.',
          child: FilterChip(
            label: const Text('Minha Cota'),
            avatar: Icon(
              Icons.pie_chart_outline_rounded,
              size: 16,
              color: _minhaCotaOnly ? activeFg : null,
            ),
            selected: _minhaCotaOnly,
            selectedColor: activeBg,
            checkmarkColor: activeFg,
            onSelected: (val) {
              setState(() => _minhaCotaOnly = val);
              _persistPrefs();
            },
          ),
        ),
        Tooltip(
          message:
              'Inclui lançamentos ainda não efetivados (previstos) nos cálculos e gráficos do mês.',
          child: FilterChip(
            label: const Text('Incluir Previstas'),
            avatar: Icon(
              Icons.schedule_outlined,
              size: 16,
              color: _incluirPrevistas ? activeFg : null,
            ),
            selected: _incluirPrevistas,
            selectedColor: activeBg,
            checkmarkColor: activeFg,
            onSelected: (val) {
              setState(() => _incluirPrevistas = val);
              _persistPrefs();
            },
          ),
        ),
        if (contas.isNotEmpty)
          Tooltip(
            message:
                'Filtra os gráficos e métricas do dashboard para mostrar apenas as contas selecionadas.',
            child: ActionChip(
              avatar: Icon(
                Icons.account_balance_wallet_outlined,
                size: 16,
                color: effectiveSelectedContas.isNotEmpty ? activeFg : null,
              ),
              backgroundColor: effectiveSelectedContas.isNotEmpty
                  ? activeBg
                  : null,
              label: Text(
                effectiveSelectedContas.isEmpty
                    ? 'Contas: Todas'
                    : 'Contas (${effectiveSelectedContas.length})',
                style: effectiveSelectedContas.isNotEmpty
                    ? TextStyle(color: activeFg, fontWeight: FontWeight.w600)
                    : null,
              ),
              onPressed: () => _openAccountsFilterDialog(contas),
            ),
          ),
        if (cartoes.isNotEmpty)
          Tooltip(
            message:
                'Filtra os gráficos e métricas do dashboard para mostrar apenas os cartões selecionados.',
            child: ActionChip(
              avatar: Icon(
                Icons.credit_card_outlined,
                size: 16,
                color: effectiveSelectedCartoes.isNotEmpty ? activeFg : null,
              ),
              backgroundColor: effectiveSelectedCartoes.isNotEmpty
                  ? activeBg
                  : null,
              label: Text(
                effectiveSelectedCartoes.isEmpty
                    ? 'Cartões: Todos'
                    : 'Cartões (${effectiveSelectedCartoes.length})',
                style: effectiveSelectedCartoes.isNotEmpty
                    ? TextStyle(color: activeFg, fontWeight: FontWeight.w600)
                    : null,
              ),
              onPressed: () => _openCardsFilterDialog(cartoes),
            ),
          ),
      ],
    );
  }
}

class _TwoColRow extends StatelessWidget {
  const _TwoColRow({
    required this.left,
    required this.right,
  });

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: right),
      ],
    );
  }
}
