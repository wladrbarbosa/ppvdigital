import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/design_system/design_system.dart';

class SeletorMesWidget extends StatelessWidget {
  const SeletorMesWidget({
    super.key,
    required this.selectedMonth,
    required this.onMonthChanged,
    this.onExportPressed,
  });
  final DateTime selectedMonth;
  final ValueChanged<DateTime> onMonthChanged;
  final VoidCallback? onExportPressed;

  @override
  Widget build(BuildContext context) {
    final monthName = DateFormat('MMMM yyyy', 'pt_BR').format(selectedMonth);
    final capitalized = monthName[0].toUpperCase() + monthName.substring(1);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.xs,
          horizontal: AppSpacing.sm,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Mês anterior',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    onMonthChanged(
                      DateTime(selectedMonth.year, selectedMonth.month - 1),
                    );
                  },
                ),
                IconButton(
                  tooltip: 'Mês atual',
                  icon: Icon(
                    Icons.today,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  onPressed: () {
                    onMonthChanged(DateTime.now());
                  },
                ),
              ],
            ),
            Flexible(
              child: InkWell(
                onTap: () => _mostrarSeletorMesAno(context),
                borderRadius: AppRadius.roundedSm,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8.0,
                    vertical: 6.0,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          capitalized,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_drop_down, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Próximo mês',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    onMonthChanged(
                      DateTime(selectedMonth.year, selectedMonth.month + 1),
                    );
                  },
                ),
                if (onExportPressed != null)
                  IconButton(
                    tooltip: 'Exportar transações',
                    icon: const Icon(Icons.share_outlined, size: 20),
                    onPressed: onExportPressed,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarSeletorMesAno(BuildContext context) {
    int tempYear = selectedMonth.year;
    final List<String> meses = [
      'Jan',
      'Fev',
      'Mar',
      'Abr',
      'Mai',
      'Jun',
      'Jul',
      'Ago',
      'Set',
      'Out',
      'Nov',
      'Dez',
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () {
                      setDialogState(() {
                        tempYear--;
                      });
                    },
                  ),
                  Text(
                    tempYear.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () {
                      setDialogState(() {
                        tempYear++;
                      });
                    },
                  ),
                ],
              ),
              content: SizedBox(
                width: 300,
                height: 200,
                child: GridView.builder(
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.5,
                  ),
                  itemCount: 12,
                  itemBuilder: (context, index) {
                    final monthIndex = index + 1;
                    final isSelected =
                        selectedMonth.year == tempYear &&
                        selectedMonth.month == monthIndex;
                    return InkWell(
                      onTap: () {
                        onMonthChanged(DateTime(tempYear, monthIndex));
                        Navigator.of(context).pop();
                      },
                      borderRadius: AppRadius.roundedMd,
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Colors.transparent,
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : AppColors.borderLight,
                          ),
                          borderRadius: AppRadius.roundedMd,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          meses[index],
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? Theme.of(context).colorScheme.onPrimaryContainer
                                : null,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}
