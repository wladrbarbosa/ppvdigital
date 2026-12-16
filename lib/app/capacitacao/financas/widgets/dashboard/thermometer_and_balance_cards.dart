import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/financas_dashboard_logic.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/dashboard/dashboard_card_shell.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/util.dart';

/// Gráfico #1: Termômetro do Mês (Receitas vs Despesas — Efetivado e Previsto).
class MonthlyThermometerCard extends StatelessWidget {
  const MonthlyThermometerCard({
    super.key,
    required this.data,
    required this.incluirPrevistas,
  });

  final MonthlyThermometerData data;
  final bool incluirPrevistas;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool hasData = data.receitaTotal > 0 || data.despesaTotal > 0;
    final double maxVal = math.max(data.receitaTotal, data.despesaTotal);

    final String insight = _buildInsight();
    final InsightSeverity severity = data.resultadoProjetado < 0
        ? InsightSeverity.warning
        : (data.taxaPoupancaProjetada >= 20
              ? InsightSeverity.success
              : InsightSeverity.info);

    return DashboardCardShell(
      title: 'Termômetro do Mês',
      subtitle: incluirPrevistas
          ? 'Efetivado (sólido) + Previsto (suave)'
          : 'Apenas transações efetivadas',
      helpTooltip:
          'Compara o total de receitas e despesas do mês (separando efetivadas e previstas), o resultado e a taxa de poupança.',
      insightText: hasData ? insight : null,
      insightSeverity: severity,
      insightIcon: data.resultadoProjetado < 0
          ? 'warning_amber_rounded'
          : 'savings_outlined',
      child: !hasData
          ? const DashboardEmptyState(
              message: 'Sem receitas ou despesas registradas neste mês.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _KpiMiniTile(
                      label: 'Receitas',
                      value: data.receitaTotal.toCurrency(),
                      accent: AppColors.pastelSuccess,
                      container: AppColors.pastelSuccessContainer,
                      onContainer: AppColors.onPastelSuccessContainer,
                    ),
                    _KpiMiniTile(
                      label: 'Despesas',
                      value: data.despesaTotal.toCurrency(),
                      accent: AppColors.pastelError,
                      container: AppColors.pastelErrorContainer,
                      onContainer: AppColors.onPastelErrorContainer,
                    ),
                    _KpiMiniTile(
                      label: 'Resultado',
                      value: data.resultadoProjetado.toCurrency(),
                      accent: data.resultadoProjetado >= 0
                          ? AppColors.pastelSuccess
                          : AppColors.pastelError,
                      container: data.resultadoProjetado >= 0
                          ? AppColors.pastelSuccessContainer
                          : AppColors.pastelErrorContainer,
                      onContainer: data.resultadoProjetado >= 0
                          ? AppColors.onPastelSuccessContainer
                          : AppColors.onPastelErrorContainer,
                    ),
                    _KpiMiniTile(
                      label: 'Poupança',
                      value:
                          '${data.taxaPoupancaProjetada.toStringAsFixed(1)}%',
                      accent: AppColors.pastelInfo,
                      container: AppColors.pastelInfoContainer,
                      onContainer: AppColors.onPastelInfoContainer,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _ThermometerProgressBar(
                  label: 'Receitas',
                  efetivado: data.receitaEfetivada,
                  previsto: data.receitaPrevista,
                  maxScale: maxVal,
                  solidColor: AppColors.pastelSuccess,
                  isDark: isDark,
                ),
                const SizedBox(height: AppSpacing.sm),
                _ThermometerProgressBar(
                  label: 'Despesas',
                  efetivado: data.despesaEfetivada,
                  previsto: data.despesaPrevista,
                  maxScale: maxVal,
                  solidColor: AppColors.pastelError,
                  isDark: isDark,
                ),
              ],
            ),
    );
  }

  String _buildInsight() {
    if (data.receitaTotal <= 0 && data.despesaTotal > 0) {
      return 'Há ${data.despesaTotal.toCurrency()} em despesas sem receitas cadastradas no mês.';
    }
    final pctComprometido = data.percentualComprometido.toStringAsFixed(0);
    if (data.resultadoProjetado < 0) {
      final deficit = (-data.resultadoProjetado).toCurrency();
      return 'Atenção: despesas comprometem $pctComprometido% da receita, gerando déficit projetado de $deficit.';
    }
    return 'Você comprometeu $pctComprometido% da receita. Sobra projetada de ${data.resultadoProjetado.toCurrency()} (poupança de ${data.taxaPoupancaProjetada.toStringAsFixed(0)}%).';
  }
}

class _KpiMiniTile extends StatelessWidget {
  const _KpiMiniTile({
    required this.label,
    required this.value,
    required this.accent,
    required this.container,
    required this.onContainer,
  });

  final String label;
  final String value;
  final Color accent;
  final Color container;
  final Color onContainer;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 120),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.mdSm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: container,
        borderRadius: AppRadius.roundedMd,
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: onContainer.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: onContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThermometerProgressBar extends StatelessWidget {
  const _ThermometerProgressBar({
    required this.label,
    required this.efetivado,
    required this.previsto,
    required this.maxScale,
    required this.solidColor,
    required this.isDark,
  });

  final String label;
  final double efetivado;
  final double previsto;
  final double maxScale;
  final Color solidColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final double total = efetivado + previsto;
    final double safeScale = maxScale > 0 ? maxScale : 1.0;
    final double solidFraction = (efetivado / safeScale).clamp(0.0, 1.0);
    final double totalFraction = (total / safeScale).clamp(0.0, 1.0);
    final double pendingFraction = (totalFraction - solidFraction).clamp(
      0.0,
      1.0,
    );

    final Color trackColor = isDark
        ? AppColors.backgroundDark
        : AppColors.backgroundLight;
    final Color secondaryText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                previsto > 0
                    ? '${efetivado.toCurrency()} efet. + ${previsto.toCurrency()} prev.'
                    : total.toCurrency(),
                textAlign: TextAlign.end,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: secondaryText),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: AppRadius.roundedFull,
          child: SizedBox(
            height: 14,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double w = constraints.maxWidth;
                return Stack(
                  children: [
                    Container(width: w, color: trackColor),
                    Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: w * solidFraction,
                          color: solidColor,
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: w * pendingFraction,
                          color: solidColor.withValues(alpha: 0.35),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Gráfico #2: Curva de Saldo Diário e Projeção até o fim do mês.
class DailyBalanceCurveCard extends StatelessWidget {
  const DailyBalanceCurveCard({
    super.key,
    required this.data,
    this.accumulatePreviousMonths = true,
    this.onAccumulateChanged,
  });

  final DailyBalanceCurveData data;
  final bool accumulatePreviousMonths;
  final ValueChanged<bool>? onAccumulateChanged;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool hasAnyTx = data.points.any((p) => p.hasTransactions);
    final Color solidColor = isDark
        ? AppColors.primaryDark
        : AppColors.primaryLight;
    final Color projectedColor = isDark
        ? AppColors.secondaryDark
        : AppColors.secondaryLight;
    final Color mutedText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

    final String? insightText = _buildInsight();

    final String subtitleText;
    if (data.isCardOnlyFlow) {
      subtitleText = 'Fluxo líquido acumulado nos cartões selecionados';
    } else if (data.isShareOnlyFlow) {
      subtitleText = 'Fluxo líquido acumulado na sua cota';
    } else if (!data.accumulatePreviousMonths) {
      subtitleText = 'Sem acúmulo anterior (parte de R\$ 0,00 no mês)';
    } else {
      subtitleText = 'Contínuo = realizado • Tracejado = projetado';
    }

    final InsightSeverity insightSeverity;
    if (!data.hasNegativeRisk) {
      insightSeverity = InsightSeverity.info;
    } else if (!data.accumulatePreviousMonths && !data.isShareOnlyFlow) {
      insightSeverity = InsightSeverity.warning;
    } else {
      insightSeverity = InsightSeverity.error;
    }

    return DashboardCardShell(
      title: 'Curva de Saldo Diário',
      subtitle: subtitleText,
      helpTooltip:
          'Mostra a evolução diária do saldo ao longo do mês, destacando o menor ponto (risco de vale no caixa) e a projeção final. Alterne entre Acumulado e Mês para iniciar de R\$ 0,00.',
      trailing: (!data.isShareOnlyFlow && onAccumulateChanged != null)
          ? DashboardSegmentedChip<bool>(
              options: const [true, false],
              selected: accumulatePreviousMonths,
              labelBuilder: (acc) => acc ? 'Acumulado' : 'Mês',
              tooltip:
                  'Alternar entre saldo acumulado com meses anteriores ou fluxo líquido apenas do mês selecionado',
              onSelected: onAccumulateChanged!,
            )
          : null,
      insightText: insightText,
      insightSeverity: insightSeverity,
      insightIcon: data.hasNegativeRisk
          ? 'warning_amber_rounded'
          : 'trending_up_rounded',
      child: data.points.isEmpty || (!hasAnyTx && data.saldoInicialMes == 0)
          ? const DashboardEmptyState(
              message: 'Sem movimentações suficientes para traçar a curva diária.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _LegendItem(color: solidColor, label: 'Realizado'),
                    _LegendItem(
                      color: projectedColor,
                      label: 'Projetado',
                      isDashed: true,
                    ),
                    Text(
                      'Final: ${data.endingBalance.toCurrency()}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: data.endingBalance >= 0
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
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 210,
                  child: _DailyLineChart(
                    data: data,
                    solidColor: solidColor,
                    projectedColor: projectedColor,
                    mutedText: mutedText,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
    );
  }

  String? _buildInsight() {
    if (data.points.isEmpty) return null;
    if (!data.accumulatePreviousMonths && !data.isShareOnlyFlow) {
      if (data.hasNegativeRisk && data.minPoint != null) {
        final minPt = data.minPoint!;
        final dateStr = DateFormat('dd/MM', 'pt_BR').format(minPt.date);
        return 'Fluxo do mês fica negativo em $dateStr (${minPt.saldo.toCurrency()}) e encerra em ${data.endingBalance.toCurrency()}.';
      }
      if (data.minPoint != null && data.maxPoint != null) {
        final minStr = DateFormat('dd/MM', 'pt_BR').format(data.minPoint!.date);
        return 'Fluxo líquido do mês se mantém positivo (mínimo de ${data.minPoint!.saldo.toCurrency()} em $minStr e fechamento em ${data.endingBalance.toCurrency()}).';
      }
      return null;
    }
    if (data.hasNegativeRisk && data.minPoint != null) {
      final minPt = data.minPoint!;
      final dateStr = DateFormat('dd/MM', 'pt_BR').format(minPt.date);
      return 'Alerta de vale de caixa: menor saldo projetado em $dateStr (${minPt.saldo.toCurrency()}).';
    }
    if (data.minPoint != null && data.maxPoint != null) {
      final minStr = DateFormat('dd/MM', 'pt_BR').format(data.minPoint!.date);
      return 'Saldo se mantém positivo no mês (mínimo de ${data.minPoint!.saldo.toCurrency()} em $minStr e fechamento em ${data.endingBalance.toCurrency()}).';
    }
    return null;
  }
}

class _DailyLineChart extends StatelessWidget {
  const _DailyLineChart({
    required this.data,
    required this.solidColor,
    required this.projectedColor,
    required this.mutedText,
    required this.isDark,
  });

  final DailyBalanceCurveData data;
  final Color solidColor;
  final Color projectedColor;
  final Color mutedText;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final List<FlSpot> realizedSpots = [];
    final List<FlSpot> projectedSpots = [];

    for (final pt in data.points) {
      final spot = FlSpot(pt.day.toDouble(), pt.saldo);
      if (!pt.isProjected) {
        realizedSpots.add(spot);
      } else {
        // Conecta o último ponto realizado ao primeiro projetado sem lacuna
        if (projectedSpots.isEmpty && realizedSpots.isNotEmpty) {
          projectedSpots.add(realizedSpots.last);
        }
        projectedSpots.add(spot);
      }
    }

    final double rawMin = data.minPoint?.saldo ?? 0.0;
    final double rawMax = data.maxPoint?.saldo ?? 0.0;
    final double spread = (rawMax - rawMin).abs();
    final double pad = spread > 0 ? spread * 0.15 : 100.0;
    final double minY = rawMin - pad;
    final double maxY = rawMax + pad;
    final bool crossesZero = minY < 0 && maxY > 0;

    return LineChart(
      LineChartData(
        minX: 1,
        maxX: data.points.last.day.toDouble(),
        minY: minY,
        maxY: maxY,
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            if (crossesZero)
              HorizontalLine(
                y: 0,
                color: AppColors.pastelError.withValues(alpha: 0.7),
                strokeWidth: 1.2,
                dashArray: [4, 4],
              ),
          ],
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 5,
              reservedSize: 26,
              getTitlesWidget: (value, meta) {
                final int d = value.toInt();
                if (d == 1 || d % 5 == 0 || d == data.points.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      '$d',
                      style: TextStyle(fontSize: 10, color: mutedText),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 58,
              getTitlesWidget: (value, meta) {
                if (value == meta.min || value == meta.max) {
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
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) =>
                isDark ? AppColors.surfaceDark : AppColors.textPrimaryLight,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final int day = spot.x.toInt();
                return LineTooltipItem(
                  'Dia $day\n${spot.y.toCurrency()}',
                  const TextStyle(
                    color: AppColors.surfaceLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          if (realizedSpots.isNotEmpty)
            LineChartBarData(
              spots: realizedSpots,
              isCurved: true,
              preventCurveOverShooting: true,
              color: solidColor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                checkToShowDot: (spot, _) {
                  return data.hasNegativeRisk &&
                      data.minPoint != null &&
                      spot.x.toInt() == data.minPoint!.day &&
                      !data.minPoint!.isProjected;
                },
                getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                  radius: 4.5,
                  color: AppColors.pastelError,
                  strokeWidth: 2,
                  strokeColor: AppColors.surfaceLight,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: solidColor.withValues(alpha: 0.14),
              ),
            ),
          if (projectedSpots.isNotEmpty)
            LineChartBarData(
              spots: projectedSpots,
              isCurved: true,
              preventCurveOverShooting: true,
              color: projectedColor,
              barWidth: 2.5,
              dashArray: [6, 4],
              isStrokeCapRound: true,
              dotData: FlDotData(
                checkToShowDot: (spot, _) {
                  return data.hasNegativeRisk &&
                      data.minPoint != null &&
                      spot.x.toInt() == data.minPoint!.day &&
                      data.minPoint!.isProjected;
                },
                getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                  radius: 4.5,
                  color: AppColors.pastelError,
                  strokeWidth: 2,
                  strokeColor: AppColors.surfaceLight,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: projectedColor.withValues(alpha: 0.08),
              ),
            ),
        ],
      ),
    );
  }

  String _compactCurrency(double value) {
    final absVal = value.abs();
    final sign = value < 0 ? '-' : '';
    if (absVal >= 1000) {
      return '${sign}R\$${(absVal / 1000).toStringAsFixed(1)}k';
    }
    return '${sign}R\$${absVal.toStringAsFixed(0)}';
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.isDashed = false,
  });

  final Color color;
  final String label;
  final bool isDashed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: AppRadius.roundedFull,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          isDashed ? '$label (tracejado)' : label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}
