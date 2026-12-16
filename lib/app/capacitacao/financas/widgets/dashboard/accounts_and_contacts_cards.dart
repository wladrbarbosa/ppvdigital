import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/financas_dashboard_logic.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/dashboard/dashboard_card_shell.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/util.dart';

/// Gráfico #8: Saldo Atual vs Saldo Projetado por Conta no mês.
class AccountProjectionCard extends StatelessWidget {
  const AccountProjectionCard({
    super.key,
    required this.data,
  });

  final AccountProjectionData data;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color mutedText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final bool hasAccounts = data.items.isNotEmpty;

    double maxAbs = 1.0;
    for (final item in data.items) {
      maxAbs = math.max(maxAbs, item.saldoAtual.abs());
      maxAbs = math.max(maxAbs, item.saldoProjetado.abs());
    }

    final String? insightText = _buildInsight();

    return DashboardCardShell(
      title: 'Saldo Atual vs. Projetado por Conta',
      subtitle:
          'Impacto das transações previstas, transferências e faturas do mês',
      helpTooltip:
          'Compara o saldo atual de cada conta com o saldo após efetivar receitas, despesas, transferências e faturas de cartão em aberto vinculadas à conta no mês.',
      insightText: insightText,
      insightSeverity: data.contasEmRisco.isNotEmpty
          ? InsightSeverity.error
          : InsightSeverity.success,
      insightIcon: data.contasEmRisco.isNotEmpty
          ? 'account_balance_wallet_outlined'
          : 'savings_outlined',
      child: !hasAccounts
          ? const DashboardEmptyState(
              message: 'Nenhuma conta cadastrada para projetar saldos.',
              icon: Icons.account_balance_wallet_outlined,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text(
                      'Patrimônio atual: ${data.patrimonioAtual.toCurrency()}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: mutedText,
                      ),
                    ),
                    Text(
                      'Projetado: ${data.patrimonioProjetado.toCurrency()}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: data.patrimonioProjetado >= 0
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
                ...data.items.map((item) {
                  final double currentRatio = (item.saldoAtual.abs() / maxAbs)
                      .clamp(0.0, 1.0);
                  final double projRatio = (item.saldoProjetado.abs() / maxAbs)
                      .clamp(0.0, 1.0);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.mdSm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.conta.name,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item.emRisco)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xxs,
                                ),
                                decoration: AppDecorations.badge(
                                  backgroundColor:
                                      AppColors.pastelErrorContainer,
                                  borderColor: AppColors.pastelError,
                                ),
                                child: Text(
                                  'Déficit ${item.deficitProjetado.toCurrency()}',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color:
                                            AppColors.onPastelErrorContainer,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        _HorizontalBarMetric(
                          label: 'Atual',
                          valueText: item.saldoAtual.toCurrency(),
                          ratio: currentRatio,
                          barColor: isDark
                              ? AppColors.primaryDark
                              : AppColors.primaryLight,
                          isDark: isDark,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        _HorizontalBarMetric(
                          label: 'Projetado',
                          valueText: item.saldoProjetado.toCurrency(),
                          ratio: projRatio,
                          barColor: item.emRisco
                              ? AppColors.pastelError
                              : AppColors.pastelInfo,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  );
                }),
                if (data.faturasSemContaPagadora > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.mdSm,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.pastelWarningContainer,
                      borderRadius: AppRadius.roundedMd,
                      border: Border.all(
                        color: AppColors.pastelWarning.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.credit_card_outlined,
                          size: 16,
                          color: AppColors.onPastelWarningContainer,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Faturas sem conta pagadora: -${data.faturasSemContaPagadora.toCurrency()} (abatido do patrimônio projetado)',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.onPastelWarningContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  String? _buildInsight() {
    if (data.items.isEmpty) return null;
    if (data.contasEmRisco.isNotEmpty) {
      final risk = data.contasEmRisco.first;
      return 'A conta ${risk.conta.name} tem ${risk.saldoAtual.toCurrency()}, mas há previstas líquidas de ${risk.impactoPrevistoMes.toCurrency()} (reforço necessário de ${risk.deficitProjetado.toCurrency()}).';
    }
    return 'Todas as contas permanecem com saldo positivo após as transações previstas do mês.';
  }
}

class _HorizontalBarMetric extends StatelessWidget {
  const _HorizontalBarMetric({
    required this.label,
    required this.valueText,
    required this.ratio,
    required this.barColor,
    required this.isDark,
  });

  final String label;
  final String valueText;
  final double ratio;
  final Color barColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color trackColor = isDark
        ? AppColors.backgroundDark
        : AppColors.backgroundLight;
    final Color mutedText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

    return Row(
      children: [
        SizedBox(
          width: 64,
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: mutedText),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: AppRadius.roundedFull,
            child: SizedBox(
              height: 8,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      Container(color: trackColor),
                      Container(
                        width: constraints.maxWidth * ratio,
                        color: barColor,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: 112,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              valueText,
              textAlign: TextAlign.end,
              maxLines: 1,
              softWrap: false,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

/// Gráfico #9: Balanço com Contatos (A Receber vs A Pagar em aberto — barras divergentes).
class ContactsBalanceCard extends StatelessWidget {
  const ContactsBalanceCard({
    super.key,
    required this.data,
    required this.allOpenMode,
    required this.onModeChanged,
  });

  final ContactsBalanceData data;
  final bool allOpenMode;
  final ValueChanged<bool> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool hasItems = data.items.isNotEmpty;

    double maxAmount = 1.0;
    for (final item in data.items) {
      maxAmount = math.max(maxAmount, item.aReceber);
      maxAmount = math.max(maxAmount, item.aPagar);
    }

    return DashboardCardShell(
      title: 'Balanço com Contatos',
      subtitle: 'Reembolsos e partilhas pendentes com terceiros',
      helpTooltip:
          'Mostra quanto cada contato deve a você (A Receber) e quanto você deve a ele (A Pagar) em lançamentos pendentes.',
      trailing: DashboardSegmentedChip<bool>(
        options: const [true, false],
        selected: allOpenMode,
        labelBuilder: (all) => all ? 'Todos' : 'Mês',
        tooltip:
            'Alternar entre todos os acertos em aberto ou apenas os do mês selecionado',
        onSelected: onModeChanged,
      ),
      insightText: hasItems ? _buildInsight() : null,
      insightSeverity: data.dependenciaReembolsoPct >= 30.0
          ? InsightSeverity.warning
          : InsightSeverity.info,
      insightIcon: 'people_outline_rounded',
      child: !hasItems
          ? const DashboardEmptyState(
              message:
                  'Nenhum reembolso ou acerto em aberto com contatos neste recorte.',
              icon: Icons.people_outline,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _SummaryPill(
                      label: 'A Receber',
                      value: data.totalAReceber.toCurrency(),
                      bg: AppColors.pastelSuccessContainer,
                      fg: AppColors.onPastelSuccessContainer,
                    ),
                    _SummaryPill(
                      label: 'A Pagar',
                      value: data.totalAPagar.toCurrency(),
                      bg: AppColors.pastelErrorContainer,
                      fg: AppColors.onPastelErrorContainer,
                    ),
                    _SummaryPill(
                      label: 'Líquido',
                      value: data.saldoLiquidoTotal.toCurrency(),
                      bg: AppColors.pastelInfoContainer,
                      fg: AppColors.onPastelInfoContainer,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ...data.items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.mdSm),
                    child: _DivergingContactRow(
                      item: item,
                      maxAmount: maxAmount,
                      isDark: isDark,
                    ),
                  );
                }),
              ],
            ),
    );
  }

  String _buildInsight() {
    final base =
        'Você tem ${data.totalAReceber.toCurrency()} a receber e ${data.totalAPagar.toCurrency()} a pagar (${data.items.length} contato(s), saldo líquido de ${data.saldoLiquidoTotal.toCurrency()}).';
    if (data.dependenciaReembolsoPct >= 30.0) {
      return '$base ${data.dependenciaReembolsoPct.toStringAsFixed(0)}% da sua sobra projetada no mês depende de reembolsos ainda não efetivados.';
    }
    return base;
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.label,
    required this.value,
    required this.bg,
    required this.fg,
  });

  final String label;
  final String value;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.mdSm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.roundedMd,
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DivergingContactRow extends StatelessWidget {
  const _DivergingContactRow({
    required this.item,
    required this.maxAmount,
    required this.isDark,
  });

  final ContactBalanceItem item;
  final double maxAmount;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color trackBg = isDark
        ? AppColors.backgroundDark
        : AppColors.backgroundLight;
    final Color centerLine = isDark
        ? AppColors.borderDark
        : AppColors.borderLight;

    final double payRatio = (item.aPagar / maxAmount).clamp(0.0, 1.0);
    final double recRatio = (item.aReceber / maxAmount).clamp(0.0, 1.0);
    final Color negativeTextColor = isDark
        ? AppColors.pastelError
        : AppColors.onPastelErrorContainer;
    final Color positiveTextColor = isDark
        ? AppColors.pastelSuccess
        : AppColors.onPastelSuccessContainer;
    final Color neutralMutedColor = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                '${item.contato.nome} (${item.pendingCount})',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Líq. ${item.saldoLiquido.toCurrency()}',
              maxLines: 1,
              softWrap: false,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: item.saldoLiquido >= 0
                    ? positiveTextColor
                    : negativeTextColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LayoutBuilder(
          builder: (context, constraints) {
            final double valueWidth = constraints.maxWidth >= 420 ? 116.0 : 102.0;
            return Row(
              children: [
                SizedBox(
                  width: valueWidth,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      item.aPagar > 0
                          ? '-${item.aPagar.toCurrency()}'
                          : 'R\$ 0,00',
                      maxLines: 1,
                      softWrap: false,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: item.aPagar > 0
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: item.aPagar > 0
                            ? negativeTextColor
                            : neutralMutedColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: trackBg,
                      borderRadius: AppRadius.roundedFull,
                    ),
                    child: LayoutBuilder(
                      builder: (context, barConstraints) {
                        final double half = barConstraints.maxWidth / 2;
                        return Row(
                          children: [
                            SizedBox(
                              width: half - 0.5,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  width: (half - 0.5) * payRatio,
                                  decoration: const BoxDecoration(
                                    color: AppColors.pastelError,
                                    borderRadius: BorderRadius.horizontal(
                                      left: Radius.circular(AppRadius.full),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Container(width: 1, color: centerLine),
                            SizedBox(
                              width: half - 0.5,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  width: (half - 0.5) * recRatio,
                                  decoration: const BoxDecoration(
                                    color: AppColors.pastelSuccess,
                                    borderRadius: BorderRadius.horizontal(
                                      right: Radius.circular(AppRadius.full),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  width: valueWidth,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      item.aReceber > 0
                          ? '+${item.aReceber.toCurrency()}'
                          : 'R\$ 0,00',
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      softWrap: false,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: item.aReceber > 0
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: item.aReceber > 0
                            ? positiveTextColor
                            : neutralMutedColor,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
