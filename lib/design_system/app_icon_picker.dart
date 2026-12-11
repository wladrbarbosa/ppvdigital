import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/design_system/app_colors.dart';
import 'package:ppvdigital/design_system/app_icons.dart';
import 'package:ppvdigital/design_system/app_radius.dart';
import 'package:ppvdigital/design_system/app_spacing.dart';

/// Abre o diálogo pesquisável com todos os ícones Material disponíveis no catálogo.
Future<String?> showAppIconPicker(
  BuildContext context, {
  String? selectedIcon,
  Color? accentColor,
  AppIconStyle initialStyle = AppIconStyle.all,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => AppIconPickerDialog(
      selectedIcon: selectedIcon,
      accentColor: accentColor,
      initialStyle: initialStyle,
    ),
  );
}

/// Diálogo modal com busca, filtro de estilo e grade virtualizada para seleção
/// entre todos os ícones disponíveis em [AppIcons].
class AppIconPickerDialog extends StatefulWidget {
  const AppIconPickerDialog({
    super.key,
    this.selectedIcon,
    this.accentColor,
    this.initialStyle = AppIconStyle.all,
  });

  final String? selectedIcon;
  final Color? accentColor;
  final AppIconStyle initialStyle;

  @override
  State<AppIconPickerDialog> createState() => _AppIconPickerDialogState();
}

class _AppIconPickerDialogState extends State<AppIconPickerDialog> {
  final TextEditingController _searchController = TextEditingController();
  late AppIconStyle _selectedStyle;
  late List<MapEntry<String, IconData>> _filteredIcons;

  @override
  void initState() {
    super.initState();
    _selectedStyle = widget.initialStyle;
    _filteredIcons = AppIcons.search(style: _selectedStyle);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _updateFilter() {
    setState(() {
      _filteredIcons = AppIcons.search(
        query: _searchController.text,
        style: _selectedStyle,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final Color effectiveAccent =
        widget.accentColor ?? theme.colorScheme.primary;
    final Color borderColor = isDark
        ? AppColors.borderDark
        : AppColors.borderLight;
    final Color neutralTileBg = isDark
        ? AppColors.backgroundDark
        : AppColors.backgroundLight;
    final Color secondaryText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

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
                      'Escolher Ícone',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: effectiveAccent.withValues(alpha: 0.16),
                      borderRadius: AppRadius.roundedFull,
                      border: Border.all(
                        color: effectiveAccent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      '${_filteredIcons.length} ícones',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: effectiveAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  IconButton(
                    tooltip: 'Fechar',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _searchController,
                onChanged: (_) => _updateFilter(),
                decoration: InputDecoration(
                  hintText: 'Buscar ícone (ex: casa, mercado, star, wallet)...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Limpar busca',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _updateFilter();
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
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: AppIconStyle.values.map((style) {
                    final isSelected = _selectedStyle == style;
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ChoiceChip(
                        label: Text(style.label),
                        selected: isSelected,
                        onSelected: (_) {
                          _selectedStyle = style;
                          _updateFilter();
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.mdSm),
              Expanded(
                child: _filteredIcons.isEmpty
                    ? Center(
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
                              'Nenhum ícone encontrado para essa busca.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: secondaryText,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 64,
                              mainAxisSpacing: AppSpacing.sm,
                              crossAxisSpacing: AppSpacing.sm,
                            ),
                        itemCount: _filteredIcons.length,
                        itemBuilder: (context, index) {
                          final entry = _filteredIcons[index];
                          final isSelected = widget.selectedIcon == entry.key;

                          return Tooltip(
                            message: entry.key,
                            child: InkWell(
                              onTap: () => Navigator.of(context).pop(entry.key),
                              borderRadius: AppRadius.roundedMd,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? effectiveAccent.withValues(alpha: 0.2)
                                      : neutralTileBg,
                                  borderRadius: AppRadius.roundedMd,
                                  border: Border.all(
                                    color: isSelected
                                        ? effectiveAccent
                                        : borderColor,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: Icon(
                                  entry.value,
                                  color: isSelected
                                      ? effectiveAccent
                                      : theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Seletor inline reutilizável para formulários de categorias: exibe o ícone
/// atual, sugestões rápidas e um botão para explorar todo o catálogo.
class CategoryIconSelector extends StatelessWidget {
  const CategoryIconSelector({
    super.key,
    required this.selectedIcon,
    required this.onIconSelected,
    required this.featuredIcons,
    this.accentColor,
    this.allowClear = false,
    this.title = 'Escolha um Ícone',
  });

  final String? selectedIcon;
  final ValueChanged<String?> onIconSelected;
  final List<String> featuredIcons;
  final Color? accentColor;
  final bool allowClear;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final Color effectiveAccent = accentColor ?? theme.colorScheme.primary;
    final Color borderColor = isDark
        ? AppColors.borderDark
        : AppColors.borderLight;
    final Color neutralTileBg = isDark
        ? AppColors.backgroundDark
        : AppColors.backgroundLight;
    final Color secondaryText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

    final List<String> quickIcons = <String>[
      if (selectedIcon != null &&
          AppIcons.contains(selectedIcon) &&
          !featuredIcons.contains(selectedIcon))
        selectedIcon!,
      ...featuredIcons.where(AppIcons.contains),
    ];

    final bool hasSelectedIcon =
        selectedIcon != null && AppIcons.contains(selectedIcon);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.mdSm,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: neutralTileBg,
            borderRadius: AppRadius.roundedMd,
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: effectiveAccent.withValues(alpha: 0.18),
                child: Icon(
                  AppIcons.resolve(selectedIcon),
                  color: effectiveAccent,
                ),
              ),
              const SizedBox(width: AppSpacing.mdSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasSelectedIcon
                          ? AppIcons.formatLabel(selectedIcon!)
                          : 'Ícone padrão (category)',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      hasSelectedIcon
                          ? selectedIcon!
                          : 'Nenhum ícone específico selecionado',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: secondaryText,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (allowClear && selectedIcon != null)
                IconButton(
                  tooltip: 'Remover ícone',
                  icon: Icon(Icons.close, size: 18, color: secondaryText),
                  onPressed: () => onIconSelected(null),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: quickIcons.map((iconName) {
            final bool isSelected = selectedIcon == iconName;
            return Tooltip(
              message: iconName,
              child: InkWell(
                onTap: () => onIconSelected(iconName),
                borderRadius: AppRadius.roundedSm,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? effectiveAccent.withValues(alpha: 0.2)
                        : neutralTileBg,
                    borderRadius: AppRadius.roundedSm,
                    border: Border.all(
                      color: isSelected ? effectiveAccent : borderColor,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Icon(
                    AppIcons.resolve(iconName),
                    color: isSelected
                        ? effectiveAccent
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: () async {
            final picked = await showAppIconPicker(
              context,
              selectedIcon: selectedIcon,
              accentColor: effectiveAccent,
            );
            if (picked != null) {
              onIconSelected(picked);
            }
          },
          icon: const Icon(Icons.apps_rounded),
          label: Text('Ver todos os ${AppIcons.totalCount} ícones'),
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: AppRadius.roundedMd),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.mdSm,
            ),
          ),
        ),
      ],
    );
  }
}
