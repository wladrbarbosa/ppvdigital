import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/valor_referencia_helper.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/tarefas_habitos_model.dart';

/// Abre o diálogo pesquisável para selecionar um hábito ou tarefa e usar
/// seu valor absoluto como referência no campo da meta.
Future<double?> showValorReferenciaPicker(
  BuildContext context, {
  double? currentValue,
  String? editingItemId,
  String? editingMetaId,
  List<TarefaHabitoModel>? items,
  bool? isSyncing,
}) {
  return showDialog<double>(
    context: context,
    builder: (context) => ValorReferenciaPickerDialog(
      currentValue: currentValue,
      editingItemId: editingItemId,
      editingMetaId: editingMetaId,
      items: items,
      isSyncing: isSyncing,
    ),
  );
}

/// Diálogo modal com busca, filtros por tipo, ordenação crescente por valor
/// e destaque visual pastel para todos os itens com o mesmo valor atual.
class ValorReferenciaPickerDialog extends StatefulWidget {
  const ValorReferenciaPickerDialog({
    super.key,
    this.currentValue,
    this.editingItemId,
    this.editingMetaId,
    this.items,
    this.isSyncing,
  });

  final double? currentValue;
  final String? editingItemId;
  final String? editingMetaId;
  final List<TarefaHabitoModel>? items;
  final bool? isSyncing;

  @override
  State<ValorReferenciaPickerDialog> createState() =>
      _ValorReferenciaPickerDialogState();
}

class _ValorReferenciaPickerDialogState
    extends State<ValorReferenciaPickerDialog> {
  final TextEditingController _searchController = TextEditingController();
  ValorReferenciaTipoFiltro _selectedTipo = ValorReferenciaTipoFiltro.todos;
  bool _onlyActive = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items != null) {
      return _buildDialog(
        context,
        items: widget.items!,
        isSyncing: widget.isSyncing ?? false,
      );
    }

    final controller = Core.maybeTarefasHabitosController;
    if (controller == null) {
      return _buildDialog(
        context,
        items: const <TarefaHabitoModel>[],
        isSyncing: widget.isSyncing ?? false,
      );
    }

    return Observer(
      warnWhenNoObservables: false,
      builder: (context) => _buildDialog(
        context,
        items: controller.tarefasHabitosList.toList(),
        isSyncing: widget.isSyncing ?? controller.isSyncing,
      ),
    );
  }

  Widget _buildDialog(
    BuildContext context, {
    required List<TarefaHabitoModel> items,
    required bool isSyncing,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color primaryContainer =
        isDark ? AppColors.primaryContainerDark : AppColors.primaryContainerLight;
    final Color onPrimaryContainer = isDark
        ? AppColors.onPrimaryContainerDark
        : AppColors.onPrimaryContainerLight;
    final Color secondaryText =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    final List<ValorReferenciaEntry> entries = ValorReferenciaHelper.buildEntries(
      items: items,
      referenceValue: widget.currentValue,
      query: _searchController.text,
      tipoFiltro: _selectedTipo,
      onlyActive: _onlyActive,
      editingItemId: widget.editingItemId,
      editingMetaId: widget.editingMetaId,
    );

    final int sameValueCount =
        entries.where((entry) => entry.isSameValue).length;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.roundedXl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 640),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Valor de Referência',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fechar',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              if (widget.currentValue != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: AppDecorations.badge(
                        backgroundColor: primaryContainer,
                        borderColor: primaryColor,
                      ),
                      child: Text(
                        'Valor atual: ${ValorReferenciaHelper.formatValorDisplay(widget.currentValue!)}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (sameValueCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: AppDecorations.badge(
                          backgroundColor: primaryColor.withValues(alpha: 0.16),
                          borderColor: primaryColor,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              size: 14,
                              color: primaryColor,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              '$sameValueCount com mesmo valor',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
              if (isSyncing && items.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: AppRadius.roundedFull,
                  child: const LinearProgressIndicator(minHeight: 3),
                ),
              ],
              const SizedBox(height: AppSpacing.mdSm),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Buscar hábito, tarefa ou categoria...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Limpar busca',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(borderRadius: AppRadius.roundedMd),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.mdSm,
                    vertical: AppSpacing.sm,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      ...ValorReferenciaTipoFiltro.values.map((filtro) {
                        final bool selected = _selectedTipo == filtro;
                        return ChoiceChip(
                          label: Text(filtro.label),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              _selectedTipo = filtro;
                            });
                          },
                        );
                      }),
                      FilterChip(
                        label: const Text('Ativos'),
                        tooltip: 'Apenas ativos e não concluídos',
                        selected: _onlyActive,
                        onSelected: (selected) {
                          setState(() {
                            _onlyActive = selected;
                          });
                        },
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: AppDecorations.badge(
                      backgroundColor: isDark
                          ? AppColors.backgroundDark
                          : AppColors.backgroundLight,
                      borderColor: borderColor,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_upward_rounded,
                          size: 14,
                          color: secondaryText,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'Menor → Maior',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: secondaryText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.mdSm),
              Expanded(
                child: _buildBody(
                  context,
                  entries: entries,
                  allItemsEmpty: items.isEmpty,
                  isSyncing: isSyncing,
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required List<ValorReferenciaEntry> entries,
    required bool allItemsEmpty,
    required bool isSyncing,
    required bool isDark,
  }) {
    final theme = Theme.of(context);
    final Color secondaryText =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    if (allItemsEmpty && isSyncing) {
      return const Center(child: CircularProgressIndicator());
    }

    if (entries.isEmpty) {
      final bool hasFilter =
          _searchController.text.trim().isNotEmpty ||
          _selectedTipo != ValorReferenciaTipoFiltro.todos ||
          _onlyActive;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 40,
                color: secondaryText,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                hasFilter
                    ? 'Nenhum item encontrado para essa busca.'
                    : 'Nenhum hábito ou tarefa cadastrado.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: secondaryText,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final entry = entries[index];
        return _ValorReferenciaTile(
          key: ValueKey('valor_ref_item_${entry.itemId}_${entry.metaId}'),
          entry: entry,
          isDark: isDark,
          onTap: () => Navigator.of(context).pop(entry.valorAbsoluto),
        );
      },
    );
  }
}

class _ValorReferenciaTile extends StatelessWidget {
  const _ValorReferenciaTile({
    super.key,
    required this.entry,
    required this.isDark,
    required this.onTap,
  });

  final ValorReferenciaEntry entry;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color onPrimaryColor =
        isDark ? AppColors.onPrimaryDark : AppColors.onPrimaryLight;
    final Color primaryContainer =
        isDark ? AppColors.primaryContainerDark : AppColors.primaryContainerLight;
    final Color onPrimaryContainer = isDark
        ? AppColors.onPrimaryContainerDark
        : AppColors.onPrimaryContainerLight;
    final Color secondaryContainer = isDark
        ? AppColors.secondaryContainerDark
        : AppColors.secondaryContainerLight;
    final Color onSecondaryContainer = isDark
        ? AppColors.onSecondaryContainerDark
        : AppColors.onSecondaryContainerLight;
    final Color secondaryColor =
        isDark ? AppColors.secondaryDark : AppColors.secondaryLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;
    final Color primaryText =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color secondaryText =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final bool isArchived = entry.status == ValorReferenciaStatus.arquivado;
    final Color cardBg = entry.isSameValue
        ? primaryContainer
        : (isArchived
            ? (isDark ? AppColors.backgroundDark : AppColors.backgroundLight)
            : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight));
    final Color cardBorder = entry.isSameValue ? primaryColor : borderColor;

    final Color? rawCatColor = entry.categoriaCor;
    final bool hasValidCatColor =
        rawCatColor != null && rawCatColor.a > 0 && rawCatColor.toARGB32() != 0;
    final Color avatarAccent = hasValidCatColor
        ? rawCatColor
        : (entry.isHabitoNegativo
            ? AppColors.pastelError
            : (entry.isHabito ? primaryColor : secondaryColor));

    final IconData leadingIcon = entry.categoriaIcone != null &&
            AppIcons.contains(entry.categoriaIcone)
        ? AppIcons.resolve(entry.categoriaIcone)
        : (entry.isHabitoNegativo
            ? Icons.remove_circle_outline_rounded
            : (entry.isHabito
                ? Icons.star_outline_rounded
                : Icons.task_alt_rounded));

    final String subtitlePrefix = <String>[
      if (entry.isHabito) 'Hábito' else 'Tarefa',
      if (entry.categoriaNome != null && entry.categoriaNome!.trim().isNotEmpty)
        entry.categoriaNome!.trim(),
      if (entry.hasMultipleMetas)
        'Meta ${entry.metaIndex + 1}/${entry.totalMetas}',
    ].join(' • ');

    return Material(
      color: cardBg,
      borderRadius: AppRadius.roundedLg,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.roundedLg,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.mdSm),
          decoration: BoxDecoration(
            borderRadius: AppRadius.roundedLg,
            border: Border.all(
              color: cardBorder,
              width: entry.isSameValue ? 1.5 : 1.0,
            ),
            boxShadow: entry.isSameValue ? AppShadows.soft : AppShadows.none,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: avatarAccent.withValues(
                  alpha: isArchived && !entry.isSameValue ? 0.12 : 0.2,
                ),
                child: Icon(
                  leadingIcon,
                  size: 18,
                  color: isArchived && !entry.isSameValue
                      ? avatarAccent.withValues(alpha: 0.7)
                      : avatarAccent,
                ),
              ),
              const SizedBox(width: AppSpacing.mdSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight:
                            entry.isSameValue ? FontWeight.w700 : FontWeight.w600,
                        color: entry.isSameValue
                            ? onPrimaryContainer
                            : (isArchived ? secondaryText : primaryText),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      subtitlePrefix,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: entry.isSameValue
                            ? onPrimaryContainer.withValues(alpha: 0.85)
                            : secondaryText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        _StatusBadge(status: entry.status, isDark: isDark),
                        if (entry.isHabitoNegativo)
                          _InfoPillBadge(
                            label: 'Negativo',
                            backgroundColor: isDark
                                ? AppColors.pastelError.withValues(alpha: 0.18)
                                : AppColors.pastelErrorContainer,
                            borderColor: AppColors.pastelError,
                            foregroundColor: isDark
                                ? AppColors.pastelError
                                : AppColors.onPastelErrorContainer,
                          ),
                        if (entry.isSameValue)
                          _InfoPillBadge(
                            label: 'Mesmo valor',
                            icon: Icons.check_circle_rounded,
                            backgroundColor:
                                primaryColor.withValues(alpha: isDark ? 0.24 : 0.18),
                            borderColor: primaryColor,
                            foregroundColor: onPrimaryContainer,
                          ),
                        if (entry.isEditingItem)
                          _InfoPillBadge(
                            label: 'Em edição',
                            backgroundColor: secondaryContainer,
                            borderColor: secondaryColor,
                            foregroundColor: onSecondaryContainer,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.mdSm,
                  vertical: AppSpacing.xs + AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: entry.isSameValue
                      ? primaryColor
                      : (isDark
                          ? AppColors.backgroundDark
                          : AppColors.backgroundLight),
                  borderRadius: AppRadius.roundedFull,
                  border: Border.all(
                    color: entry.isSameValue ? primaryColor : borderColor,
                  ),
                ),
                child: Text(
                  ValorReferenciaHelper.formatValorDisplay(entry.valorAbsoluto),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: entry.isSameValue
                        ? onPrimaryColor
                        : (isArchived ? secondaryText : primaryText),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, required this.isDark});

  final ValorReferenciaStatus status;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color baseColor;
    final Color lightBg;
    final Color lightFg;
    final IconData icon;

    switch (status) {
      case ValorReferenciaStatus.ativo:
        baseColor = AppColors.pastelInfo;
        lightBg = AppColors.pastelInfoContainer;
        lightFg = AppColors.onPastelInfoContainer;
        icon = Icons.radio_button_checked_rounded;
      case ValorReferenciaStatus.concluido:
        baseColor = AppColors.pastelSuccess;
        lightBg = AppColors.pastelSuccessContainer;
        lightFg = AppColors.onPastelSuccessContainer;
        icon = Icons.check_circle_outline_rounded;
      case ValorReferenciaStatus.arquivado:
        baseColor = AppColors.pastelWarning;
        lightBg = AppColors.pastelWarningContainer;
        lightFg = AppColors.onPastelWarningContainer;
        icon = Icons.archive_outlined;
    }

    return _InfoPillBadge(
      label: status.label,
      icon: icon,
      backgroundColor: isDark ? baseColor.withValues(alpha: 0.18) : lightBg,
      borderColor: baseColor,
      foregroundColor: isDark ? baseColor : lightFg,
    );
  }
}

class _InfoPillBadge extends StatelessWidget {
  const _InfoPillBadge({
    required this.label,
    required this.backgroundColor,
    required this.borderColor,
    required this.foregroundColor,
    this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color borderColor;
  final Color foregroundColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: AppDecorations.badge(
        backgroundColor: backgroundColor,
        borderColor: borderColor,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foregroundColor),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
