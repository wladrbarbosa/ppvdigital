import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/financas_dashboard_logic.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/dashboard/dashboard_card_shell.dart';
import 'package:ppvdigital/design_system/design_system.dart';

/// Faixa responsiva de insights automáticos exibida no topo do Dashboard Financeiro.
class DashboardInsightsStrip extends StatelessWidget {
  const DashboardInsightsStrip({
    super.key,
    required this.insights,
  });

  final List<DashboardInsight> insights;

  @override
  Widget build(BuildContext context) {
    if (insights.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth >= 780;
        if (isWide) {
          final double cardWidth =
              ((constraints.maxWidth - (AppSpacing.sm * 2)) / 3).clamp(
                240.0,
                380.0,
              );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeaderTitle(count: insights.length),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: insights
                    .map(
                      (insight) => SizedBox(
                        width: cardWidth,
                        child: _InsightCard(insight: insight),
                      ),
                    )
                    .toList(),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HeaderTitle(count: insights.length),
            const SizedBox(height: AppSpacing.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: insights.asMap().entries.map((entry) {
                  return Padding(
                    padding: EdgeInsets.only(
                      right: entry.key < insights.length - 1
                          ? AppSpacing.sm
                          : 0.0,
                    ),
                    child: SizedBox(
                      width: 280,
                      child: _InsightCard(insight: entry.value),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color subtitleColor = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    return Row(
      children: [
        Icon(
          Icons.auto_awesome_outlined,
          size: 16,
          color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          'Insights do Período ($count)',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Tooltip(
          message:
              'Alertas e destaques calculados automaticamente a partir das suas transações e projeções.',
          triggerMode: TooltipTriggerMode.tap,
          child: Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: subtitleColor,
          ),
        ),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.insight});

  final DashboardInsight insight;

  @override
  Widget build(BuildContext context) {
    final palette = DashboardSeverityPalette.of(insight.severity);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Tooltip(
      message: insight.tooltip,
      triggerMode: TooltipTriggerMode.tap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.mdSm),
        decoration: BoxDecoration(
          color: palette.container,
          borderRadius: AppRadius.roundedLg,
          border: Border.all(color: palette.accent.withValues(alpha: 0.45)),
          boxShadow: AppShadows.soft,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: palette.accent.withValues(alpha: 0.22),
                borderRadius: AppRadius.roundedMd,
              ),
              child: Icon(
                AppIcons.resolve(
                  insight.iconName,
                  fallback: Icons.insights_outlined,
                ),
                size: 18,
                color: palette.onContainer,
              ),
            ),
            const SizedBox(width: AppSpacing.mdSm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          insight.title,
                          style: textTheme.labelLarge?.copyWith(
                            color: palette.onContainer,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Icon(
                        Icons.info_outline_rounded,
                        size: 14,
                        color: palette.onContainer.withValues(alpha: 0.7),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    insight.description,
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.onContainer.withValues(alpha: 0.9),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
