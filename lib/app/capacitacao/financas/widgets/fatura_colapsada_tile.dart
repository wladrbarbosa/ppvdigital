import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/cartao_fatura_service.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/util.dart';

class FaturaColapsadaTile extends StatelessWidget {
  const FaturaColapsadaTile({
    super.key,
    required this.grupo,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onPagarFatura,
    required this.onAbrirModalFatura,
    required this.itemBuilder,
  });

  final FaturaGrupoVisual grupo;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final VoidCallback onPagarFatura;
  final VoidCallback onAbrirModalFatura;
  final Widget Function(TransacaoModel tx) itemBuilder;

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

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final fatura = grupo.fatura;
    final cartao = grupo.cartao;
    final String cartaoNome = cartao?.nome ?? 'Cartão';
    final Color cardAccent = cartao?.cor ?? AppColors.primaryLight;
    final badgeColors = _statusBadgeColors(fatura.statusEnum, isDark);
    final int count = grupo.transacoes.length;
    final String countLabel = count == 1 ? '1 lançamento' : '$count lançamentos';

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.mdSm,
        vertical: AppSpacing.xs,
      ),
      decoration: AppDecorations.card(
        isDark: isDark,
        borderRadius: AppRadius.roundedLg,
        shadows: AppShadows.soft,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: AppRadius.roundedLg,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              key: Key('fatura_colapsada_header_${fatura.id}'),
              borderRadius: AppRadius.roundedLg,
              onTap: onToggleExpand,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.mdSm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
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
                            size: 20,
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
                                'Fatura $cartaoNome',
                                style: textTheme.titleMedium,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                '$countLabel • Pago ${fatura.valorPago.toCurrency()} / ${fatura.valorTotal.toCurrency()}',
                                style: textTheme.bodySmall,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              grupo.totalExibido.toCurrency(),
                              style: textTheme.titleMedium?.copyWith(
                                color: isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: AppSpacing.xxs,
                                  ),
                                  decoration: AppDecorations.badge(
                                    backgroundColor: badgeColors.bg,
                                    borderColor: badgeColors.border,
                                  ),
                                  child: Text(
                                    fatura.statusEnum.label,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: badgeColors.fg,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Icon(
                                  isExpanded
                                      ? Icons.expand_less_rounded
                                      : Icons.expand_more_rounded,
                                  size: 20,
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: AppSpacing.xs,
                      children: [
                        TextButton.icon(
                          onPressed: onPagarFatura,
                          icon: const Icon(Icons.payments_outlined, size: 16),
                          label: const Text('Pagar fatura'),
                        ),
                        TextButton.icon(
                          onPressed: onAbrirModalFatura,
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: const Text('Detalhes'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (isExpanded) ...[
              Divider(
                height: 1,
                color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
              ),
              ...grupo.transacoes.map(itemBuilder),
            ],
          ],
        ),
      ),
    );
  }
}
