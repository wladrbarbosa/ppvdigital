import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/financas_dashboard_logic.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/dashboard/dashboard_card_shell.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/util.dart';

/// Gráfico #5: Evolução Mensal (Receitas x Despesas x Saldo Líquido em 6/12 meses).
class MonthlyEvolutionCard extends StatefulWidget {
  const MonthlyEvolutionCard({
    super.key,
    required this.data,
    required this.monthsCount,
    required this.onMonthsCountChanged,
  });

  final MonthlyEvolutionData data;
  final int monthsCount;
  final ValueChanged<int> onMonthsCountChanged;

  @override
  State<MonthlyEvolutionCard> createState() => _MonthlyEvolutionCardState();
}

class _MonthlyEvolutionCardState extends State<MonthlyEvolutionCard> {
  bool _showReceitas = true;
  bool _showDespesas = true;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color mutedText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final points = widget.data.points;
    final bool hasData = widget.data.mesesComDados > 0;

    double maxY = 100.0;
    for (final p in points) {
      if (_showReceitas) maxY = math.max(maxY, p.receitas);
      if (_showDespesas) maxY = math.max(maxY, p.despesas);
    }
    maxY = maxY * 1.15;

    return DashboardCardShell(
      title: 'Evolução Mensal',
      subtitle: 'Receitas × Despesas nos últimos ${widget.monthsCount} meses',
      helpTooltip:
          'Compara receitas e despesas ao longo dos últimos 6 ou 12 meses. Toque nas legendas para ocultar ou exibir séries.',
      trailing: DashboardSegmentedChip<int>(
        options: const [6, 12],
        selected: widget.monthsCount,
        labelBuilder: (v) => '${v}m',
        tooltip: 'Alternar janela histórica entre 6 e 12 meses',
        onSelected: widget.onMonthsCountChanged,
      ),
      insightText: hasData ? _buildInsight() : null,
      insightSeverity: widget.data.mediaSaldoLiquido >= 0
          ? InsightSeverity.success
          : InsightSeverity.warning,
      insightIcon: 'trending_up_rounded',
      child: !hasData
          ? const DashboardEmptyState(
              message: 'Sem histórico suficiente nos últimos meses.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _InteractiveLegend(
                      label: 'Receitas',
                      color: AppColors.pastelSuccess,
                      active: _showReceitas,
                      onTap: () =>
                          setState(() => _showReceitas = !_showReceitas),
                    ),
                    _InteractiveLegend(
                      label: 'Despesas',
                      color: AppColors.pastelError,
                      active: _showDespesas,
                      onTap: () =>
                          setState(() => _showDespesas = !_showDespesas),
                    ),
                    Text(
                      'Média desp.: ${widget.data.mediaDespesas.toCurrency()}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 210,
                  child: BarChart(
                    BarChartData(
                      maxY: maxY,
                      alignment: BarChartAlignment.spaceAround,
                      gridData: FlGridData(
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: isDark
                              ? AppColors.dividerDark
                              : AppColors.dividerLight,
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      extraLinesData: ExtraLinesData(
                        horizontalLines: [
                          if (_showDespesas && widget.data.mediaDespesas > 0)
                            HorizontalLine(
                              y: widget.data.mediaDespesas,
                              color: AppColors.pastelError.withValues(
                                alpha: 0.7,
                              ),
                              strokeWidth: 1.2,
                              dashArray: [5, 4],
                            ),
                        ],
                      ),
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (_) => isDark
                              ? AppColors.surfaceDark
                              : AppColors.textPrimaryLight,
                          getTooltipItem: (group, _, _, _) {
                            final p = points[group.x];
                            return BarTooltipItem(
                              '${FinancasDashboardLogic.formatShortMonthYear(p.month)}\n'
                              'Receitas: ${p.receitas.toCurrency()}\n'
                              'Despesas: ${p.despesas.toCurrency()}\n'
                              'Líquido: ${p.saldoLiquido.toCurrency()}',
                              const TextStyle(
                                color: AppColors.surfaceLight,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(),
                        rightTitles: const AxisTitles(),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1,
                            reservedSize: 26,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= points.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(
                                  top: AppSpacing.xs,
                                ),
                                child: Text(
                                  points[idx].label,
                                  style: TextStyle(
                                    fontSize: widget.monthsCount > 6 ? 9 : 11,
                                    color: mutedText,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 52,
                            getTitlesWidget: (value, meta) {
                              if (value == meta.max) {
                                return const SizedBox.shrink();
                              }
                              return Text(
                                _compactCurrency(value),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: mutedText,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: points.asMap().entries.map((entry) {
                        final p = entry.value;
                        final double rodW = widget.monthsCount > 6 ? 7 : 11;
                        return BarChartGroupData(
                          x: entry.key,
                          barsSpace: 3,
                          barRods: [
                            if (_showReceitas)
                              BarChartRodData(
                                toY: p.receitas,
                                color: AppColors.pastelSuccess,
                                width: rodW,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(AppRadius.xs),
                                ),
                              ),
                            if (_showDespesas)
                              BarChartRodData(
                                toY: p.despesas,
                                color: AppColors.pastelError,
                                width: rodW,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(AppRadius.xs),
                                ),
                              ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  String _buildInsight() {
    final d = widget.data;
    final base =
        'Você fechou no azul em ${d.mesesPositivos} de ${d.mesesComDados} meses com movimento (resultado médio de ${d.mediaSaldoLiquido.toCurrency()}/mês).';
    if (d.mesMaiorDespesa != null) {
      final maior = d.mesMaiorDespesa!;
      return '$base Pico de gasto em ${FinancasDashboardLogic.formatShortMonthYear(maior.month)} (${maior.despesas.toCurrency()}).';
    }
    return base;
  }
}

/// Gráfico #6: Horizonte de Comprometimento e Alívio de Parcelas (6 ou 12 meses).
class InstallmentHorizonCard extends StatelessWidget {
  const InstallmentHorizonCard({
    super.key,
    required this.data,
    required this.horizonMonths,
    required this.onHorizonMonthsChanged,
  });

  final InstallmentHorizonData data;
  final int horizonMonths;
  final ValueChanged<int> onHorizonMonthsChanged;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color fixoColor = isDark
        ? AppColors.secondaryDark
        : AppColors.secondaryLight;
    final Color parceladoColor = isDark
        ? AppColors.tertiaryDark
        : AppColors.tertiaryLight;
    const Color avulsoColor = AppColors.pastelInfo;
    final Color mutedText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

    final bool hasData = data.months.any((m) => m.total > 0);
    double maxY = 100.0;
    for (final m in data.months) {
      maxY = math.max(maxY, m.total);
    }
    maxY = maxY * 1.15;

    final relief = data.proximoAlivio;
    final String? insightText = relief != null
        ? 'Em ${FinancasDashboardLogic.formatShortMonthYear(relief.reliefMonth)}, ${relief.descricoesEncerradas.length} parcelamento(s) encerram e liberam ${relief.valorLiberado.toCurrency()}/mês.'
        : (hasData
              ? 'Nenhuma parcela com término previsto dentro dos próximos $horizonMonths meses.'
              : null);

    return DashboardCardShell(
      title: 'Horizonte de Parcelas e Fixos',
      subtitle: 'Projeção de comprometimento nos próximos ${horizonMonths}m',
      helpTooltip:
          'Projeta despesas fixas e parcelamentos futuros e indica em quais meses o encerramento de parcelas libera orçamento.',
      trailing: DashboardSegmentedChip<int>(
        options: const [6, 12],
        selected: horizonMonths,
        labelBuilder: (v) => '${v}m',
        tooltip: 'Alternar projeção futura entre 6 e 12 meses',
        onSelected: onHorizonMonthsChanged,
      ),
      insightText: insightText,
      insightSeverity: relief != null
          ? InsightSeverity.success
          : InsightSeverity.info,
      insightIcon: relief != null
          ? 'celebration_rounded'
          : 'calendar_today_rounded',
      child: !hasData
          ? const DashboardEmptyState(
              message: 'Sem despesas recorrentes ou parceladas futuras projetadas.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _StaticLegendDot(color: fixoColor, label: 'Fixo'),
                    _StaticLegendDot(color: parceladoColor, label: 'Parcelado'),
                    const _StaticLegendDot(
                      color: avulsoColor,
                      label: 'Avulso prev.',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      maxY: maxY,
                      alignment: BarChartAlignment.spaceAround,
                      gridData: FlGridData(
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: isDark
                              ? AppColors.dividerDark
                              : AppColors.dividerLight,
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (_) => isDark
                              ? AppColors.surfaceDark
                              : AppColors.textPrimaryLight,
                          getTooltipItem: (group, _, _, _) {
                            final m = data.months[group.x];
                            return BarTooltipItem(
                              '${m.label}\n'
                              'Fixo: ${m.valorFixo.toCurrency()}\n'
                              'Parcelado: ${m.valorParcelado.toCurrency()}\n'
                              'Avulso: ${m.valorAvulsoPrevisto.toCurrency()}',
                              const TextStyle(
                                color: AppColors.surfaceLight,
                                fontSize: 11.5,
                              ),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(),
                        rightTitles: const AxisTitles(),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1,
                            reservedSize: 26,
                            getTitlesWidget: (value, _) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= data.months.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(
                                  top: AppSpacing.xs,
                                ),
                                child: Text(
                                  FinancasDashboardLogic.formatShortMonth(
                                    data.months[idx].month,
                                  ),
                                  style: TextStyle(
                                    fontSize: horizonMonths > 6 ? 9 : 11,
                                    color: mutedText,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 52,
                            getTitlesWidget: (value, meta) {
                              if (value == meta.max) {
                                return const SizedBox.shrink();
                              }
                              return Text(
                                _compactCurrency(value),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: mutedText,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: data.months.asMap().entries.map((entry) {
                        final m = entry.value;
                        final double total = m.total;
                        final double rodW = horizonMonths > 6 ? 12 : 18;
                        return BarChartGroupData(
                          x: entry.key,
                          barRods: [
                            BarChartRodData(
                              toY: total,
                              width: rodW,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(AppRadius.xs),
                              ),
                              rodStackItems: [
                                if (m.valorFixo > 0)
                                  BarChartRodStackItem(
                                    0,
                                    m.valorFixo,
                                    fixoColor,
                                  ),
                                if (m.valorParcelado > 0)
                                  BarChartRodStackItem(
                                    m.valorFixo,
                                    m.valorFixo + m.valorParcelado,
                                    parceladoColor,
                                  ),
                                if (m.valorAvulsoPrevisto > 0)
                                  BarChartRodStackItem(
                                    m.valorFixo + m.valorParcelado,
                                    total,
                                    avulsoColor,
                                  ),
                              ],
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
                if (data.reliefEvents.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: data.reliefEvents.take(3).map((ev) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: AppDecorations.badge(
                          backgroundColor: AppColors.pastelSuccessContainer,
                          borderColor: AppColors.pastelSuccess,
                        ),
                        child: Text(
                          '${FinancasDashboardLogic.formatShortMonthYear(ev.reliefMonth)}: +${ev.valorLiberado.toCurrency()} livres',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.onPastelSuccessContainer,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
    );
  }
}

/// Gráfico #7: Padrão de Gastos Variáveis (Dia da Semana ou Semana do Mês).
class SpendingPatternCard extends StatefulWidget {
  const SpendingPatternCard({
    super.key,
    required this.data,
    required this.windowMonths,
    required this.onWindowMonthsChanged,
  });

  final SpendingPatternData data;
  final int windowMonths;
  final ValueChanged<int> onWindowMonthsChanged;

  @override
  State<SpendingPatternCard> createState() => _SpendingPatternCardState();
}

enum _PatternMode { weekday, monthWeek }

class _SpendingPatternCardState extends State<SpendingPatternCard> {
  _PatternMode _mode = _PatternMode.weekday;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color mutedText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final Color peakColor = isDark
        ? AppColors.tertiaryDark
        : AppColors.tertiaryLight;
    const Color baseColor = AppColors.pastelInfo;

    final bool hasData = widget.data.totalVariavel > 0;
    final List<({String label, double value, bool isPeak, int count})> bars =
        _mode == _PatternMode.weekday
        ? widget.data.byWeekday
              .map(
                (w) => (
                  label: w.label,
                  value: w.total,
                  isPeak: widget.data.peakWeekday?.weekday == w.weekday,
                  count: w.count,
                ),
              )
              .toList()
        : widget.data.byMonthWeek
              .map(
                (w) => (
                  label: w.label,
                  value: w.total,
                  isPeak: widget.data.peakWeek?.weekIndex == w.weekIndex,
                  count: w.count,
                ),
              )
              .toList();

    double maxY = 50.0;
    for (final b in bars) {
      maxY = math.max(maxY, b.value);
    }
    maxY = maxY * 1.15;

    return DashboardCardShell(
      title: 'Padrão de Gastos Variáveis',
      subtitle: 'Exclui fixos e parcelados para evitar distorções',
      helpTooltip:
          'Analisa em quais dias da semana ou semanas do mês você concentra gastos variáveis (excluindo contas fixas e parcelas).',
      trailing: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          DashboardSegmentedChip<_PatternMode>(
            options: const [_PatternMode.weekday, _PatternMode.monthWeek],
            selected: _mode,
            labelBuilder: (m) =>
                m == _PatternMode.weekday ? 'Dia sem.' : 'Semana',
            tooltip: 'Alternar agrupamento por dia da semana ou semana do mês',
            onSelected: (m) => setState(() => _mode = m),
          ),
          DashboardSegmentedChip<int>(
            options: const [1, 3],
            selected: widget.windowMonths,
            labelBuilder: (w) => w == 1 ? 'Mês' : '3m',
            tooltip: 'Alternar período de análise entre mês atual e últimos 3 meses',
            onSelected: widget.onWindowMonthsChanged,
          ),
        ],
      ),
      insightText: hasData ? _buildInsight() : null,
      insightIcon: 'calendar_today_rounded',
      child: !hasData
          ? const DashboardEmptyState(
              message: 'Sem gastos variáveis no recorte selecionado.',
            )
          : SizedBox(
              height: 195,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  alignment: BarChartAlignment.spaceAround,
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: isDark
                          ? AppColors.dividerDark
                          : AppColors.dividerLight,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => isDark
                          ? AppColors.surfaceDark
                          : AppColors.textPrimaryLight,
                      getTooltipItem: (group, _, _, _) {
                        final b = bars[group.x];
                        return BarTooltipItem(
                          '${b.label}\n${b.value.toCurrency()} (${b.count}x)',
                          const TextStyle(
                            color: AppColors.surfaceLight,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        reservedSize: 26,
                        getTitlesWidget: (value, _) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= bars.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xs),
                            child: Text(
                              bars[idx].label,
                              style: TextStyle(fontSize: 11, color: mutedText),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 52,
                        getTitlesWidget: (value, meta) {
                          if (value == meta.max) {
                            return const SizedBox.shrink();
                          }
                          return Text(
                            _compactCurrency(value),
                            style: TextStyle(fontSize: 10, color: mutedText),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: bars.asMap().entries.map((entry) {
                    final b = entry.value;
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: b.value,
                          color: b.isPeak ? peakColor : baseColor,
                          width: _mode == _PatternMode.weekday ? 16 : 24,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppRadius.xs),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
    );
  }

  String _buildInsight() {
    if (_mode == _PatternMode.weekday && widget.data.peakWeekday != null) {
      final pk = widget.data.peakWeekday!;
      return '${widget.data.weekendSharePct.toStringAsFixed(0)}% dos gastos variáveis acontecem entre sexta e domingo. Pico em ${pk.label} (${pk.total.toCurrency()}).';
    }
    if (widget.data.peakWeek != null) {
      final pw = widget.data.peakWeek!;
      return 'A ${pw.label} concentra ${pw.percentual.toStringAsFixed(0)}% dos seus gastos variáveis (${pw.total.toCurrency()}).';
    }
    return 'Total variável de ${widget.data.totalVariavel.toCurrency()} no recorte.';
  }
}

class _InteractiveLegend extends StatelessWidget {
  const _InteractiveLegend({
    required this.label,
    required this.color,
    required this.active,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: active
          ? 'Toque para ocultar $label'
          : 'Toque para exibir $label',
      child: InkWell(
        borderRadius: AppRadius.roundedSm,
        onTap: onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: active ? 1.0 : 0.4,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  decoration: active
                      ? TextDecoration.none
                      : TextDecoration.lineThrough,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StaticLegendDot extends StatelessWidget {
  const _StaticLegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

String _compactCurrency(double value) {
  final absVal = value.abs();
  final sign = value < 0 ? '-' : '';
  if (absVal >= 1000) {
    return '${sign}R\$${(absVal / 1000).toStringAsFixed(1)}k';
  }
  return '${sign}R\$${absVal.toStringAsFixed(0)}';
}
