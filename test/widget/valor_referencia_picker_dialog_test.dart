import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/valor_referencia_picker_dialog.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/categorias_tarefas_habitos_model.dart';
import 'package:ppvdigital/models/tarefas_habitos_model.dart';
import 'package:ppvdigital/models/tarefas_habitos_qtd_model.dart';
import 'package:ppvdigital/theme.dart';

TarefaHabitoQtdModel _makeQtd({
  required String id,
  required num valor,
  CategoriasTarefasHabitosModel? categoria,
}) {
  return TarefaHabitoQtdModel(
    id: id,
    metaVezes: 1,
    usuario: 'user1',
    categoriasTarefasHabitos: categoria,
    valor: valor,
    reiniciaEmQtd: 1,
    reiniciaEmTipo: 'dias',
    vezesPraticado: 0,
    createdAt: DateTime(2026),
  );
}

TarefaHabitoModel _makeItem({
  required String id,
  required String nome,
  required String tipo,
  bool concluida = false,
  bool arquivado = false,
  required List<TarefaHabitoQtdModel> metas,
}) {
  return TarefaHabitoModel(
    id: id,
    nome: nome,
    tipo: tipo,
    usuario: 'user1',
    concluida: concluida,
    arquivado: arquivado,
    agendamento: null,
    tarefasHabitosQtd: metas,
  );
}

void main() {
  final catSaude = CategoriasTarefasHabitosModel(
    id: 'cat_saude',
    nome: 'Saúde Física',
    cor: AppColors.primaryLight,
    icone: 'fitness_center',
    usuario: 'user1',
  );
  final catTrabalho = CategoriasTarefasHabitosModel(
    id: 'cat_trabalho',
    nome: 'Trabalho',
    cor: AppColors.secondaryLight,
    icone: 'work',
    usuario: 'user1',
  );

  List<TarefaHabitoModel> buildSampleItems() => [
        _makeItem(
          id: 'h_10',
          nome: 'Academia Completa',
          tipo: 'habito',
          metas: [
            _makeQtd(id: 'q_10', valor: 10, categoria: catSaude),
            _makeQtd(id: 'q_2', valor: 2, categoria: catTrabalho),
          ],
        ),
        _makeItem(
          id: 'h_5_pos',
          nome: 'Leitura Diária',
          tipo: 'habito',
          metas: [_makeQtd(id: 'q_5_pos', valor: 5, categoria: catSaude)],
        ),
        _makeItem(
          id: 'h_5_neg',
          nome: 'Evitar Refrigerante',
          tipo: 'habito',
          metas: [_makeQtd(id: 'q_5_neg', valor: -5)],
        ),
        _makeItem(
          id: 't_5_done',
          nome: 'Enviar Relatório',
          tipo: 'tarefa',
          concluida: true,
          metas: [_makeQtd(id: 'q_5_done', valor: 5, categoria: catTrabalho)],
        ),
        _makeItem(
          id: 't_1_5_arch',
          nome: 'Revisar Contrato Antigo',
          tipo: 'tarefa',
          arquivado: true,
          metas: [_makeQtd(id: 'q_1_5', valor: 1.5)],
        ),
      ];

  testWidgets(
    'orders ascending, highlights all same-value items, marks editing item and differentiates statuses',
    (tester) async {
      double? selectedValue;
      final items = buildSampleItems();

      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme(TextTheme()).light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  selectedValue = await showValorReferenciaPicker(
                    context,
                    currentValue: 5.0,
                    editingItemId: 'h_5_pos',
                    editingMetaId: 'q_5_pos',
                    items: items,
                  );
                },
                child: const Text('Abrir seletor'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir seletor'));
      await tester.pumpAndSettle();

      expect(find.text('Valor de Referência'), findsOneWidget);
      expect(find.text('Valor atual: 5'), findsOneWidget);
      expect(find.text('3 com mesmo valor'), findsOneWidget);

      // Verify ascending order on initially visible entries (1,5 -> 2 -> 5 -> ...)
      final y1_5 = tester
          .getTopLeft(find.byKey(const ValueKey('valor_ref_item_t_1_5_arch_q_1_5')))
          .dy;
      final y2 = tester
          .getTopLeft(find.byKey(const ValueKey('valor_ref_item_h_10_q_2')))
          .dy;
      final y5Done = tester
          .getTopLeft(find.byKey(const ValueKey('valor_ref_item_t_5_done_q_5_done')))
          .dy;

      expect(y1_5, lessThan(y2));
      expect(y2, lessThan(y5Done));

      // Status badges on visible items
      expect(find.text('Arquivado'), findsOneWidget);
      expect(find.text('Concluída'), findsOneWidget);
      expect(find.text('Ativo'), findsWidgets);

      // Highlighted card uses Pastel & Leveza primaryContainerLight
      final highlightedTile = find.descendant(
        of: find.byKey(const ValueKey('valor_ref_item_t_5_done_q_5_done')),
        matching: find.byType(Material),
      );
      final Material highlightedMat = tester.widget<Material>(highlightedTile.first);
      expect(highlightedMat.color, AppColors.primaryContainerLight);

      // Non-highlighted archived card uses backgroundLight
      final archivedTile = find.descendant(
        of: find.byKey(const ValueKey('valor_ref_item_t_1_5_arch_q_1_5')),
        matching: find.byType(Material),
      );
      final Material archivedMat = tester.widget<Material>(archivedTile.first);
      expect(archivedMat.color, AppColors.backgroundLight);

      // Multiple metas metadata shown on Meta 2/2
      expect(find.textContaining('Meta 2/2'), findsOneWidget);

      // Scroll down to inspect remaining same-value items (Evitar Refrigerante, Leitura Diária) and value 10
      final listScrollable = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('valor_ref_item_h_5_neg_q_5_neg')),
        120,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      expect(find.text('Negativo'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('valor_ref_item_h_5_pos_q_5_pos')),
        120,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      expect(find.text('Em edição'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('valor_ref_item_h_10_q_10')),
        120,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();

      final y5PosAfterScroll = tester
          .getTopLeft(find.byKey(const ValueKey('valor_ref_item_h_5_pos_q_5_pos')))
          .dy;
      final y10AfterScroll = tester
          .getTopLeft(find.byKey(const ValueKey('valor_ref_item_h_10_q_10')))
          .dy;
      expect(y5PosAfterScroll, lessThan(y10AfterScroll));

      // Tap a reference item (scroll back slightly to tap negative habit with value -5 -> returns abs 5.0)
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('valor_ref_item_h_5_neg_q_5_neg')),
        -120,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      expect(find.text('Mesmo valor'), findsWidgets);

      await tester.tap(find.byKey(const ValueKey('valor_ref_item_h_5_neg_q_5_neg')));
      await tester.pumpAndSettle();
      expect(selectedValue, 5.0);
    },
  );

  testWidgets('supports type filters, accent-insensitive search, clear button and empty state', (
    tester,
  ) async {
    final items = buildSampleItems();

    await tester.pumpWidget(
      MaterialApp(
        theme: const MaterialTheme(TextTheme()).light(),
        home: Scaffold(
          body: ValorReferenciaPickerDialog(items: items),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Filter to Tarefas
    await tester.tap(find.text('Tarefas'));
    await tester.pumpAndSettle();
    expect(find.text('Enviar Relatório'), findsOneWidget);
    expect(find.text('Revisar Contrato Antigo'), findsOneWidget);
    expect(find.text('Leitura Diária'), findsNothing);

    // Filter to Hábitos
    await tester.tap(find.text('Hábitos'));
    await tester.pumpAndSettle();
    expect(find.text('Leitura Diária'), findsOneWidget);
    expect(find.text('Enviar Relatório'), findsNothing);

    // Back to Todos and search without accents
    await tester.tap(find.text('Todos'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'saude diaria');
    await tester.pumpAndSettle();
    expect(find.text('Leitura Diária'), findsOneWidget);
    expect(find.text('Academia Completa'), findsNothing);

    // Clear search
    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pumpAndSettle();
    expect(find.text('Academia Completa'), findsWidgets);

    // Empty search state
    await tester.enterText(find.byType(TextField), 'inexistente_xyz');
    await tester.pumpAndSettle();
    expect(find.text('Nenhum item encontrado para essa busca.'), findsOneWidget);

    // Clear search and toggle Ativos filter chip
    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Ativos'));
    await tester.pumpAndSettle();

    // Only active items remain visible (completed & archived hidden)
    expect(find.text('Academia Completa'), findsWidgets);
    expect(find.text('Enviar Relatório'), findsNothing);
    expect(find.text('Revisar Contrato Antigo'), findsNothing);

    // Composing Tarefas + Ativos shows empty filter state since sample tasks are completed/archived
    await tester.tap(find.text('Tarefas'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum item encontrado para essa busca.'), findsOneWidget);

    // Untoggle Ativos restores the completed/archived tasks
    await tester.tap(find.widgetWithText(FilterChip, 'Ativos'));
    await tester.pumpAndSettle();
    expect(find.text('Enviar Relatório'), findsOneWidget);
    expect(find.text('Revisar Contrato Antigo'), findsOneWidget);
  });

  testWidgets('handles syncing indicators and renders cleanly in dark mode on narrow viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Empty + syncing shows CircularProgressIndicator without empty-state flicker
    await tester.pumpWidget(
      MaterialApp(
        theme: const MaterialTheme(TextTheme()).dark(),
        home: const Scaffold(
          body: ValorReferenciaPickerDialog(
            items: [],
            isSyncing: true,
          ),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Nenhum hábito ou tarefa cadastrado.'), findsNothing);

    // Non-empty + syncing shows LinearProgressIndicator and dark theme highlight
    await tester.pumpWidget(
      MaterialApp(
        theme: const MaterialTheme(TextTheme()).dark(),
        home: Scaffold(
          body: ValorReferenciaPickerDialog(
            items: buildSampleItems(),
            currentValue: 5.0,
            isSyncing: true,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('closes dialog on close button and handles empty fallback when Core controller is absent', (
    tester,
  ) async {
    double? returnedValue = -1;

    await tester.pumpWidget(
      MaterialApp(
        theme: const MaterialTheme(TextTheme()).light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                returnedValue = await showValorReferenciaPicker(context);
              },
              child: const Text('Abrir sem controller'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir sem controller'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhum hábito ou tarefa cadastrado.'), findsOneWidget);
    await tester.tap(find.byTooltip('Fechar'));
    await tester.pumpAndSettle();
    expect(returnedValue, isNull);
  });
}
