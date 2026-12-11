import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/design_system/design_system.dart';

void main() {
  Widget buildHost({
    required String? initialIcon,
    bool allowClear = false,
    required ValueChanged<String?> onSelected,
  }) {
    String? current = initialIcon;
    return MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: CategoryIconSelector(
                selectedIcon: current,
                accentColor: AppColors.primaryLight,
                featuredIcons: AppIcons.featuredFinanceIcons,
                allowClear: allowClear,
                onIconSelected: (value) {
                  setState(() => current = value);
                  onSelected(value);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  testWidgets('CategoryIconSelector supports quick pick, custom icon display, and clear', (
    tester,
  ) async {
    String? selected = 'rocket_launch_rounded';
    await tester.pumpWidget(
      buildHost(
        initialIcon: selected,
        allowClear: true,
        onSelected: (val) => selected = val,
      ),
    );

    // Non-featured selected icon is displayed in header and quick-picks
    expect(find.text('rocket launch (arredondado)'), findsOneWidget);
    expect(find.byIcon(Icons.rocket_launch_rounded), findsNWidgets(2));

    // Tap a featured quick-pick icon
    await tester.tap(find.byIcon(Icons.shopping_cart));
    await tester.pumpAndSettle();
    expect(selected, equals('shopping_cart'));

    // Clear selection when allowClear is true
    await tester.tap(find.byTooltip('Remover ícone'));
    await tester.pumpAndSettle();
    expect(selected, isNull);
    expect(find.text('Ícone padrão (category)'), findsOneWidget);
  });

  testWidgets('AppIconPickerDialog searches, filters by style, clears, and selects icon', (
    tester,
  ) async {
    String? selected = 'home';
    await tester.pumpWidget(
      buildHost(
        initialIcon: selected,
        onSelected: (val) => selected = val,
      ),
    );

    await tester.tap(find.text('Ver todos os ${AppIcons.totalCount} ícones'));
    await tester.pumpAndSettle();

    expect(find.text('Escolher Ícone'), findsOneWidget);
    expect(find.text('${AppIcons.totalCount} ícones'), findsOneWidget);

    // Filter by Contorno (outlined)
    await tester.tap(find.text('Contorno'));
    await tester.pumpAndSettle();
    expect(
      find.text('${AppIcons.entriesForStyle(AppIconStyle.outlined).length} ícones'),
      findsOneWidget,
    );

    // Search with PT-BR synonym
    await tester.enterText(find.byType(TextField), 'cartão');
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.credit_card_outlined), findsOneWidget);

    // Clear search
    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pumpAndSettle();

    // Search empty state
    await tester.enterText(find.byType(TextField), 'zzzz_not_found_123');
    await tester.pumpAndSettle();
    expect(find.text('Nenhum ícone encontrado para essa busca.'), findsOneWidget);

    // Filter by Arredondado and search specific icon
    await tester.tap(find.text('Arredondado'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'rocket_launch');
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.rocket_launch_rounded));
    await tester.pumpAndSettle();

    expect(selected, equals('rocket_launch_rounded'));
    expect(find.text('rocket launch (arredondado)'), findsOneWidget);
  });
}
