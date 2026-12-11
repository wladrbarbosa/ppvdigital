import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/financas_dashboard_logic.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/dashboard/dashboard_card_shell.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/util.dart';

/// Gráfico #3: Distribuição de Despesas por Categoria (Donut interativo + MoM).
class CategoryBreakdownCard extends StatefulWidget {
  const CategoryBreakdownCard({
    super.key,
    required this.data,
    required this.minhaCotaOnly,
  });

  final CategoryBreakdownData data;
  final bool minhaCotaOnly;

  @override
  State<CategoryBreakdownCard> createState() => _CategoryBreakdownCardState();
}

class _CategoryBreakdownCardState extends State<CategoryBreakdownCard> {
  int? _touchedIndex;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final items = widget.data.items;
    final int? safeTouched =
        (_touchedIndex != null && _touchedIndex! < items.length)
        ? _touchedIndex
        : null;
    final CategoryBreakdownItem? selectedItem = safeTouched != null
        ? items[safeTouched]
        : null;

    final String? insightText = _buildInsight();

    return DashboardCardShell(
      title: 'Despesas por Categoria',
      subtitle: widget.minhaCotaOnly
          ? 'Considerando apenas sua cota nas divisões'
          : 'Valores totais das transações do mês',
      helpTooltip:
          'Distribuição dos gastos por categoria. Toque em uma fatia ou item da lista para destacar detalhes e comparar com o mês anterior.',
      insightText: insightText,
      insightIcon: 'pie_chart_outline_rounded',
      child: items.isEmpty
          ? const DashboardEmptyState(
              message: 'Nenhuma despesa registrada no período para agrupar por categoria.',
              icon: Icons.pie_chart_outline,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 210,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 2.5,
                          centerSpaceRadius: 52,
                          pieTouchData: PieTouchData(
                            touchCallback: (event, response) {
                              if (!event.isInterestedForInteractions ||
                                  response == null ||
                                  response.touchedSection == null) {
                                return;
                              }
                              final idx =
                                  response.touchedSection!.touchedSectionIndex;
                              setState(() {
                                _touchedIndex =
                                    idx >= 0 && idx < items.length ? idx : null;
                              });
                            },
                          ),
                          sections: items.asMap().entries.map((entry) {
                            final bool isTouched = entry.key == safeTouched;
                            final item = entry.value;
                            return PieChartSectionData(
                              color: item.color,
                              value: item.valor,
                              showTitle: false,
                              radius: isTouched ? 48 : 40,
                            );
                          }).toList(),
                        ),
                      ),
                      SizedBox(
                        width: 96,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              selectedItem?.name ?? 'Total',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              (selectedItem?.valor ?? widget.data.totalDespesas)
                                  .toCurrency(),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            if (selectedItem != null)
                              Text(
                                '${selectedItem.percentual.toStringAsFixed(1)}%',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: isDark
                                          ? AppColors.primaryDark
                                          : AppColors.primaryLight,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ...items.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final item = entry.value;
                  final bool isSelected = idx == safeTouched;
                  return InkWell(
                    borderRadius: AppRadius.roundedMd,
                    onTap: () {
                      setState(() {
                        _touchedIndex = _touchedIndex == idx ? null : idx;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? item.color.withValues(alpha: 0.16)
                            : null,
                        borderRadius: AppRadius.roundedMd,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: item.color.withValues(alpha: 0.22),
                              borderRadius: AppRadius.roundedSm,
                            ),
                            child: Icon(
                              AppIcons.resolve(
                                item.icone,
                              ),
                              size: 16,
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.mdSm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${item.transactionCount} lançamento(s) • ${item.percentual.toStringAsFixed(1)}%',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                item.valor.toCurrency(),
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              if (item.deltaPercentualVsMesAnterior != null)
                                _DeltaBadge(
                                  delta: item.deltaPercentualVsMesAnterior!,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }

  String? _buildInsight() {
    if (widget.data.items.isEmpty) return null;
    final top = widget.data.items.first;
    final buffer = StringBuffer(
      '${top.name} lidera os gastos com ${top.percentual.toStringAsFixed(0)}% do total.',
    );
    if (top.deltaPercentualVsMedia3m != null &&
        top.deltaPercentualVsMedia3m! >= 15) {
      buffer.write(
        ' Está +${top.deltaPercentualVsMedia3m!.toStringAsFixed(0)}% acima da média dos últimos 3 meses.',
      );
    }
    if (widget.data.economiaPorDivisoes > 0) {
      buffer.write(
        ' Nas divisões, ${widget.data.economiaPorDivisoes.toCurrency()} pertencem a terceiros.',
      );
    }
    return buffer.toString();
  }
}

class _DeltaBadge extends StatelessWidget {
  const _DeltaBadge({required this.delta});

  final double delta;

  @override
  Widget build(BuildContext context) {
    final bool isUp = delta > 0;
    final Color bg = isUp
        ? AppColors.pastelErrorContainer
        : AppColors.pastelSuccessContainer;
    final Color fg = isUp
        ? AppColors.onPastelErrorContainer
        : AppColors.onPastelSuccessContainer;
    final String sign = isUp ? '+' : '';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: AppDecorations.badge(backgroundColor: bg),
      child: Text(
        '$sign${delta.toStringAsFixed(0)}% vs ant.',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Gráfico #4: Rigidez Orçamentária (Fixos vs Parcelados vs Variáveis).
class BudgetRigidityCard extends StatelessWidget {
  const BudgetRigidityCard({
    super.key,
    required this.data,
  });

  final BudgetRigidityData data;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color fixoColor = isDark
        ? AppColors.secondaryDark
        : AppColors.secondaryLight;
    final Color parceladoColor = isDark
        ? AppColors.tertiaryDark
        : AppColors.tertiaryLight;
    const Color variavelColor = AppColors.pastelInfo;

    final bool hasData = data.totalDespesas > 0;

    return DashboardCardShell(
      title: 'Rigidez do Orçamento',
      subtitle: 'Fixos contínuos vs Parcelados vs Variáveis',
      helpTooltip:
          'Divide seus gastos entre fixos contínuos, parcelamentos finitos e variáveis para revelar quanto da receita já está comprometido.',
      insightText: hasData ? _buildInsight() : null,
      insightSeverity: data.comprometimentoFixoEParceladoSobreReceita >= 70
          ? InsightSeverity.warning
          : InsightSeverity.info,
      insightIcon: 'pie_chart_outline_rounded',
      child: !hasData
          ? const DashboardEmptyState(
              message: 'Sem despesas no mês para classificar rigidez.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: AppRadius.roundedFull,
                  child: SizedBox(
                    height: 18,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final double w = constraints.maxWidth;
                        return Row(
                          children: [
                            if (data.pctFixo > 0)
                              Container(
                                width: w * (data.pctFixo / 100.0),
                                color: fixoColor,
                              ),
                            if (data.pctParcelado > 0)
                              Container(
                                width: w * (data.pctParcelado / 100.0),
                                color: parceladoColor,
                              ),
                            if (data.pctVariavel > 0)
                              Container(
                                width: w * (data.pctVariavel / 100.0),
                                color: variavelColor,
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _RigidityRow(
                  label: 'Fixos Contínuos',
                  count: data.countFixo,
                  valor: data.valorFixo,
                  pct: data.pctFixo,
                  color: fixoColor,
                ),
                const SizedBox(height: AppSpacing.sm),
                _RigidityRow(
                  label: 'Parcelamentos',
                  count: data.countParcelado,
                  valor: data.valorParcelado,
                  pct: data.pctParcelado,
                  color: parceladoColor,
                ),
                const SizedBox(height: AppSpacing.sm),
                _RigidityRow(
                  label: 'Variáveis / Avulsos',
                  count: data.countVariavel,
                  valor: data.valorVariavel,
                  pct: data.pctVariavel,
                  color: variavelColor,
                ),
                if (data.totalReceitas > 0) ...[
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.mdSm),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.backgroundDark
                          : AppColors.backgroundLight,
                      borderRadius: AppRadius.roundedMd,
                      border: Border.all(
                        color: isDark
                            ? AppColors.borderDark
                            : AppColors.borderLight,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Margem livre após fixos/parcelas',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          data.margemLivreParaVariaveis.toCurrency(),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: data.margemLivreParaVariaveis >= 0
                                    ? (isDark
                                          ? AppColors.pastelSuccess
                                          : AppColors.onPastelSuccessContainer)
                                    : (isDark
                                          ? AppColors.pastelError
                                          : AppColors.onPastelErrorContainer),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  String _buildInsight() {
    if (data.totalReceitas <= 0) {
      final rigidez = (data.pctFixo + data.pctParcelado).toStringAsFixed(0);
      return '$rigidez% das despesas do mês são compromissos fixos ou parcelados.';
    }
    final pctComp = data.comprometimentoFixoEParceladoSobreReceita
        .toStringAsFixed(0);
    return '$pctComp% da sua receita já começa comprometida com fixos (${data.pctFixo.toStringAsFixed(0)}%) e parcelas (${data.pctParcelado.toStringAsFixed(0)}%).';
  }
}

class _RigidityRow extends StatelessWidget {
  const _RigidityRow({
    required this.label,
    required this.count,
    required this.valor,
    required this.pct,
    required this.color,
  });

  final String label;
  final int count;
  final double valor;
  final double pct;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            '$label ($count)',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Text(
          '${valor.toCurrency()} (${pct.toStringAsFixed(0)}%)',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
