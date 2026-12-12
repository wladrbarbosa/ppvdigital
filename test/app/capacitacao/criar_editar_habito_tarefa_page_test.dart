import 'package:appwrite/models.dart' as models;
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart' as mobx;
import 'package:ppvdigital/app/capacitacao/criar_editar_habito_tarefa_page.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/categorias_controller.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/tarefas_habitos_controller.dart';
import 'package:ppvdigital/app/login/login_controller.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/categorias_tarefas_habitos_model.dart';
import 'package:ppvdigital/models/historico_item_model.dart';
import 'package:ppvdigital/models/tarefas_habitos_model.dart';
import 'package:ppvdigital/models/tarefas_habitos_qtd_model.dart';
import 'package:ppvdigital/repositories/tarefa_habito_repository.dart';
import 'package:ppvdigital/theme.dart';

class _DummyTarefaHabitoRepo implements TarefaHabitoRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<List<TarefaHabitoModel>> getTarefasEHabitos({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => [];

  @override
  Future<List<HistoricoItemModel>> getHistorico({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => [];
}

class _FakeLoginController extends LoginController {
  @override
  void init() {}

  @override
  Future<void> loadUser() async {}

  @override
  models.User? get currentUser => models.User.fromMap({
    r'$id': 'user_test',
    r'$createdAt': '2026-01-01',
    r'$updatedAt': '2026-01-01',
    'name': 'Teste',
    'registration': '2026-01-01',
    'status': true,
    'passwordUpdate': '2026-01-01',
    'email': 'teste@test.com',
    'phone': '',
    'emailVerification': true,
    'phoneVerification': false,
    'mfa': false,
    'accessedAt': '2026-01-01',
    'labels': <dynamic>[],
    'prefs': <String, dynamic>{},
    'targets': <dynamic>[],
  });
}

class _FakeCategoriasController extends CategoriasController {
  final mobx.ObservableList<CategoriasTarefasHabitosModel> _items =
      mobx.ObservableList<CategoriasTarefasHabitosModel>();

  @override
  void init() {}

  @override
  List<CategoriasTarefasHabitosModel> get categoriasList => _items;

  @override
  Future<bool> loadDocuments() async => true;
}

class _FakeTarefasHabitosController extends TarefasHabitosController {
  _FakeTarefasHabitosController(this.items) : super(_DummyTarefaHabitoRepo());

  final List<TarefaHabitoModel> items;
  List<Map<String, dynamic>>? lastUpdatedMetas;
  List<Map<String, dynamic>>? lastCreatedMetas;
  String? lastUpdatedId;

  int loadDocumentsCallCount = 0;

  @override
  List<TarefaHabitoModel> get tarefasHabitosList => items;

  @override
  Future<List<TarefaHabitoModel>> loadDocuments({bool forceSync = false}) async {
    loadDocumentsCallCount++;
    return items;
  }

  @override
  Future<bool> createTarefaHabito({
    required String nome,
    required String tipo,
    required List<Map<String, dynamic>> metas,
    DateTime? agendamento,
    int? duration,
    bool arquivado = false,
  }) async {
    lastCreatedMetas = metas;
    return true;
  }

  @override
  Future<bool> updateTarefaHabito({
    required String id,
    required String nome,
    required String tipo,
    required List<Map<String, dynamic>> metas,
    required List<String> allExistingQtdRowIds,
    DateTime? agendamento,
    int? duration,
    bool? arquivado,
  }) async {
    lastUpdatedId = id;
    lastUpdatedMetas = metas;
    return true;
  }
}

TarefaHabitoQtdModel _makeQtd({
  required String id,
  required num valor,
  CategoriasTarefasHabitosModel? categoria,
}) {
  return TarefaHabitoQtdModel(
    id: id,
    metaVezes: 1,
    usuario: 'user_test',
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
    usuario: 'user_test',
    concluida: concluida,
    arquivado: arquivado,
    agendamento: null,
    tarefasHabitosQtd: metas,
  );
}

void main() {
  late _FakeTarefasHabitosController thController;
  late List<TarefaHabitoModel> seedItems;

  setUp(() async {
    await GetIt.instance.reset();

    final catSaude = CategoriasTarefasHabitosModel(
      id: 'cat1',
      nome: 'Saúde',
      cor: AppColors.primaryLight,
      icone: 'fitness_center',
      usuario: 'user_test',
    );

    seedItems = [
      _makeItem(
        id: 'h_ref_1000',
        nome: 'Meta Grande',
        tipo: 'habito',
        metas: [_makeQtd(id: 'q_1000', valor: 1000, categoria: catSaude)],
      ),
      _makeItem(
        id: 'h_ref_1_5',
        nome: 'Leitura Moderada',
        tipo: 'habito',
        metas: [_makeQtd(id: 'q_1_5', valor: 1.5, categoria: catSaude)],
      ),
      _makeItem(
        id: 'h_edit',
        nome: 'Corrida',
        tipo: 'habito',
        metas: [_makeQtd(id: 'q_edit', valor: 1.5, categoria: catSaude)],
      ),
      _makeItem(
        id: 't_ref_25',
        nome: 'Pagar Impostos',
        tipo: 'tarefa',
        concluida: true,
        metas: [_makeQtd(id: 'q_25', valor: 25)],
      ),
      _makeItem(
        id: 'h_ref_10',
        nome: 'Meditação Profunda',
        tipo: 'habito',
        arquivado: true,
        metas: [_makeQtd(id: 'q_10', valor: 10)],
      ),
    ];

    thController = _FakeTarefasHabitosController(seedItems);
    GetIt.instance.registerSingleton<LoginController>(_FakeLoginController());
    GetIt.instance.registerSingleton<CategoriasController>(
      _FakeCategoriasController(),
    );
    GetIt.instance.registerSingleton<TarefasHabitosController>(thController);
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  Widget buildPage({TarefaHabitoModel? editingItem}) {
    return MaterialApp(
      theme: const MaterialTheme(TextTheme()).light(),
      home: Scaffold(
        body: Dialog(
          child: CriarHabitoTarefaPage(editingItem: editingItem),
        ),
      ),
    );
  }

  testWidgets(
    'creates habit (positive & negative) and task using reference value picker cleanly on 360px viewport',
    (tester) async {
      tester.view.physicalSize = const Size(360, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      // Open reference picker for positive habit
      await tester.tap(find.byTooltip('Usar valor de referência'));
      await tester.pumpAndSettle();
      expect(find.text('Valor de Referência'), findsOneWidget);

      // Ascending order: 1,5 before 10 before 25
      final y1_5 = tester
          .getTopLeft(find.byKey(const ValueKey('valor_ref_item_h_edit_q_edit')))
          .dy;
      final y10 = tester
          .getTopLeft(find.byKey(const ValueKey('valor_ref_item_h_ref_10_q_10')))
          .dy;
      expect(y1_5, lessThan(y10));

      // Pick 'Meditação Profunda' (10)
      await tester.tap(find.byKey(const ValueKey('valor_ref_item_h_ref_10_q_10')));
      await tester.pumpAndSettle();

      // Field updated to '10' and remains editable
      final valorFieldFinder = find.widgetWithText(TextFormField, 'Valor por Vez');
      expect(
        tester.widget<TextFormField>(valorFieldFinder).controller?.text,
        '10',
      );
      await tester.enterText(valorFieldFinder, '12');
      expect(
        tester.widget<TextFormField>(valorFieldFinder).controller?.text,
        '12',
      );

      // Switch to Negativo (Parar) and pick reference value 25
      await tester.tap(find.text('Negativo (Parar)'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Usar valor de referência'));
      await tester.pumpAndSettle();
      final listScrollableNeg = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('valor_ref_item_t_ref_25_q_25')),
        120,
        scrollable: listScrollableNeg,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('valor_ref_item_t_ref_25_q_25')));
      await tester.pumpAndSettle();
      final negValorFinder = find.widgetWithText(
        TextFormField,
        'Impacto Negativo (Valor)',
      );
      expect(
        tester.widget<TextFormField>(negValorFinder).controller?.text,
        '25',
      );

      // Switch to Tarefa and pick reference value 1,5
      await tester.tap(find.text('Tarefa'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Usar valor de referência'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('valor_ref_item_h_ref_1_5_q_1_5')),
      );
      await tester.pumpAndSettle();
      final taskValorFinder = find.widgetWithText(TextFormField, 'Valor');
      expect(
        tester.widget<TextFormField>(taskValorFinder).controller?.text,
        '1,5',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'edits item with decimal & large integer values, highlights matching values and saves updated value',
    (tester) async {
      final editingItem = seedItems.firstWhere((e) => e.id == 'h_edit');

      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme(TextTheme()).light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Dialog(
                        child: CriarHabitoTarefaPage(editingItem: editingItem),
                      ),
                    ),
                  );
                },
                child: const Text('Editar'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();

      // Decimal 1.5 loads as '1,5'
      final valorField = find.widgetWithText(TextFormField, 'Valor por Vez');
      expect(tester.widget<TextFormField>(valorField).controller?.text, '1,5');

      // Open reference picker: both h_edit and h_ref_1_5 have 'Mesmo valor', only h_edit has 'Em edição'
      await tester.tap(find.byTooltip('Usar valor de referência'));
      await tester.pumpAndSettle();
      expect(find.text('Valor atual: 1,5'), findsOneWidget);
      expect(find.text('2 com mesmo valor'), findsOneWidget);
      expect(find.text('Mesmo valor'), findsNWidgets(2));
      expect(find.text('Em edição'), findsOneWidget);

      // Scroll to Meta Grande (1000) and select it
      final listScrollable = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('valor_ref_item_h_ref_1000_q_1000')),
        150,
        scrollable: listScrollable,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('valor_ref_item_h_ref_1000_q_1000')),
      );
      await tester.pumpAndSettle();

      // Field holds '1000' without dot separator so it validates & saves as 1000.0!
      expect(tester.widget<TextFormField>(valorField).controller?.text, '1000');

      // Save and verify persisted payload
      await tester.ensureVisible(find.text('Salvar'));
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect(thController.lastUpdatedId, 'h_edit');
      expect(thController.lastUpdatedMetas, isNotNull);
      expect(thController.lastUpdatedMetas!.first['valor'], 1000.0);
    },
  );

  testWidgets(
    'supports picking reference value independently for a second meta',
    (tester) async {
      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Adicionar Outra Meta'));
      await tester.tap(find.text('Adicionar Outra Meta'));
      await tester.pumpAndSettle();

      final valorFields = find.widgetWithText(TextFormField, 'Valor por Vez');
      expect(valorFields, findsNWidgets(2));

      // Pick reference value only for Meta 2 (second icon button)
      final refButtons = find.byTooltip('Usar valor de referência');
      expect(refButtons, findsNWidgets(2));

      await tester.ensureVisible(refButtons.at(1));
      await tester.tap(refButtons.at(1));
      await tester.pumpAndSettle();

      final listScrollableMeta2 = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('valor_ref_item_t_ref_25_q_25')),
        120,
        scrollable: listScrollableMeta2,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('valor_ref_item_t_ref_25_q_25')));
      await tester.pumpAndSettle();

      // Meta 1 stays '1', Meta 2 becomes '25'
      expect(tester.widget<TextFormField>(valorFields.at(0)).controller?.text, '1');
      expect(
        tester.widget<TextFormField>(valorFields.at(1)).controller?.text,
        '25',
      );
    },
  );

  testWidgets(
    'validates empty and invalid valor field and triggers loadDocuments when list starts empty',
    (tester) async {
      final emptyController = _FakeTarefasHabitosController([]);
      GetIt.instance.unregister<TarefasHabitosController>();
      GetIt.instance.registerSingleton<TarefasHabitosController>(emptyController);

      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      expect(emptyController.loadDocumentsCallCount, 1);

      await tester.enterText(find.widgetWithText(TextFormField, 'Nome'), 'Teste');
      final valorField = find.widgetWithText(TextFormField, 'Valor por Vez');

      // Empty value -> Obrigatório
      await tester.enterText(valorField, '');
      await tester.ensureVisible(find.text('Salvar'));
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();
      expect(find.text('Obrigatório'), findsOneWidget);

      // Invalid value -> Inválido
      await tester.enterText(valorField, 'abc');
      await tester.ensureVisible(find.text('Salvar'));
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();
      expect(find.text('Inválido'), findsOneWidget);
    },
  );
}
