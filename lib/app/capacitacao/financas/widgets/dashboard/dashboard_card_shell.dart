import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/financas_dashboard_logic.dart';
import 'package:ppvdigital/design_system/design_system.dart';

/// Moldura padronizada de cartão para os gráficos do Dashboard Financeiro,
/// seguindo estritamente os tokens Pastel & Leveza.
class DashboardCardShell extends StatelessWidget {
  const DashboardCardShell({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.child,
    this.insightText,
    this.insightSeverity = InsightSeverity.info,
    this.insightIcon = 'lightbulb_outline',
    this.helpTooltip,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final String? insightText;
  final InsightSeverity insightSeverity;
  final String insightIcon;
  final String? helpTooltip;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color titleColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;
    final Color subtitleColor = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final String? helpTip = helpTooltip;

    return Container(
      decoration: AppDecorations.card(isDark: isDark),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                        ),
                        if (helpTip != null && helpTip.trim().isNotEmpty) ...[
                          const SizedBox(width: AppSpacing.xs),
                          Tooltip(
                            message: helpTip,
                            triggerMode: TooltipTriggerMode.tap,
                            child: Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: subtitleColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle!,
                        style: textTheme.bodySmall?.copyWith(
                          color: subtitleColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.sm),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
          if (insightText != null && insightText!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _InlineInsightBanner(
              text: insightText!,
              severity: insightSeverity,
              iconName: insightIcon,
            ),
          ],
        ],
      ),
    );
  }
}

class _InlineInsightBanner extends StatelessWidget {
  const _InlineInsightBanner({
    required this.text,
    required this.severity,
    required this.iconName,
  });

  final String text;
  final InsightSeverity severity;
  final String iconName;

  @override
  Widget build(BuildContext context) {
    final palette = DashboardSeverityPalette.of(severity);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.mdSm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: palette.container,
        borderRadius: AppRadius.roundedMd,
        border: Border.all(color: palette.accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            AppIcons.resolve(iconName, fallback: Icons.lightbulb_outline),
            size: 16,
            color: palette.onContainer,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: palette.onContainer,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Estado vazio suave reutilizável dentro dos cards quando não há dados no recorte.
class DashboardEmptyState extends StatelessWidget {
  const DashboardEmptyState({
    super.key,
    required this.message,
    this.icon = Icons.insights_outlined,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color mutedColor = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final Color bg = isDark
        ? AppColors.backgroundDark
        : AppColors.backgroundLight;

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.lg,
        horizontal: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.roundedMd,
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: mutedColor),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: mutedColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Grupo compacto de opções em estilo pílula pastel para alternância nos cards.
class DashboardSegmentedChip<T> extends StatelessWidget {
  const DashboardSegmentedChip({
    super.key,
    required this.options,
    required this.selected,
    required this.labelBuilder,
    required this.onSelected,
    this.tooltip,
  });

  final List<T> options;
  final T selected;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onSelected;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor = isDark
        ? AppColors.borderDark
        : AppColors.borderLight;
    final Color containerBg = isDark
        ? AppColors.backgroundDark
        : AppColors.backgroundLight;
    final Color activeBg = isDark
        ? AppColors.primaryContainerDark
        : AppColors.primaryContainerLight;
    final Color activeFg = isDark
        ? AppColors.onPrimaryContainerDark
        : AppColors.onPrimaryContainerLight;
    final Color inactiveFg = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

    final chipBar = Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: containerBg,
        borderRadius: AppRadius.roundedFull,
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.map((opt) {
          final bool isSelected = opt == selected;
          return InkWell(
            borderRadius: AppRadius.roundedFull,
            onTap: () => onSelected(opt),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: isSelected ? activeBg : null,
                borderRadius: AppRadius.roundedFull,
              ),
              child: Text(
                labelBuilder(opt),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isSelected ? activeFg : inactiveFg,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );

    final String? chipTooltip = tooltip;
    if (chipTooltip != null && chipTooltip.trim().isNotEmpty) {
      return Tooltip(message: chipTooltip, child: chipBar);
    }
    return chipBar;
  }
}

/// Mapeamento centralizado de severidades de insight para tokens pastéis semânticos.
class DashboardSeverityPalette {
  const DashboardSeverityPalette({
    required this.accent,
    required this.container,
    required this.onContainer,
  });

  factory DashboardSeverityPalette.of(InsightSeverity severity) {
    return switch (severity) {
      InsightSeverity.error => const DashboardSeverityPalette(
        accent: AppColors.pastelError,
        container: AppColors.pastelErrorContainer,
        onContainer: AppColors.onPastelErrorContainer,
      ),
      InsightSeverity.warning => const DashboardSeverityPalette(
        accent: AppColors.pastelWarning,
        container: AppColors.pastelWarningContainer,
        onContainer: AppColors.onPastelWarningContainer,
      ),
      InsightSeverity.success => const DashboardSeverityPalette(
        accent: AppColors.pastelSuccess,
        container: AppColors.pastelSuccessContainer,
        onContainer: AppColors.onPastelSuccessContainer,
      ),
      InsightSeverity.info => const DashboardSeverityPalette(
        accent: AppColors.pastelInfo,
        container: AppColors.pastelInfoContainer,
        onContainer: AppColors.onPastelInfoContainer,
      ),
    };
  }

  final Color accent;
  final Color container;
  final Color onContainer;
}
