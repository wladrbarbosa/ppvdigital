import 'package:appwrite/models.dart' as models;
import 'package:drift/native.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/lista_habitos_tarefas_widget.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/tarefas_habitos_controller.dart';
import 'package:ppvdigital/app/login/login_controller.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/categorias_tarefas_habitos_model.dart';
import 'package:ppvdigital/models/historico_item_model.dart';
import 'package:ppvdigital/models/local/app_database.dart';
import 'package:ppvdigital/models/tarefas_habitos_model.dart';
import 'package:ppvdigital/models/tarefas_habitos_qtd_model.dart';
import 'package:ppvdigital/repositories/tarefa_habito_repository.dart';
import 'package:ppvdigital/theme.dart';

class _DummyRepo implements TarefaHabitoRepository {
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
    r'$id': 'u1',
    r'$createdAt': '2026-01-01',
    r'$updatedAt': '2026-01-01',
    'name': 'User',
    'registration': '2026-01-01',
    'status': true,
    'passwordUpdate': '2026-01-01',
    'email': 'u@test.com',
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

class _FakeTarefasHabitosController extends TarefasHabitosController {
  _FakeTarefasHabitosController(this.items) : super(_DummyRepo());

  final List<TarefaHabitoModel> items;

  @override
  List<TarefaHabitoModel> get tarefasHabitosList => items;

  @override
  Future<List<TarefaHabitoModel>> loadDocuments({bool forceSync = false}) async {
    return items;
  }
}

TarefaHabitoModel _makeTask({
  required String id,
  required String nome,
  DateTime? agendamento,
  CategoriasTarefasHabitosModel? categoria,
}) {
  return TarefaHabitoModel(
    id: id,
    nome: nome,
    tipo: 'tarefa',
    usuario: 'u1',
    concluida: false,
    agendamento: agendamento,
    duration: 30,
    tarefasHabitosQtd: [
      TarefaHabitoQtdModel(
        id: 'q_$id',
        metaVezes: 1,
        usuario: 'u1',
        categoriasTarefasHabitos: categoria,
        valor: 5,
        reiniciaEmQtd: 1,
        reiniciaEmTipo: 'dias',
        vezesPraticado: 0,
        createdAt: DateTime(2026),
      ),
    ],
  );
}

void main() {
  late AppDatabase db;

  setUp(() async {
    await GetIt.instance.reset();
    db = AppDatabase(NativeDatabase.memory());
    GetIt.instance.registerSingleton<AppDatabase>(db);
    GetIt.instance.registerSingleton<TarefaHabitoRepository>(_DummyRepo());
    GetIt.instance.registerSingleton<LoginController>(_FakeLoginController());
  });

  tearDown(() async {
    await db.close();
    await GetIt.instance.reset();
  });

  testWidgets(
    'sorts agendamento with null dates always last in both ascending and descending modes',
    (tester) async {
      final now = DateTime.now();
      final items = [
        _makeTask(id: 't_null', nome: 'Alfa Sem Data'),
        _makeTask(
          id: 't_late',
          nome: 'Beta Distante',
          agendamento: now.add(const Duration(days: 10)),
        ),
        _makeTask(
          id: 't_soon',
          nome: 'Gama Próxima',
          agendamento: now.add(const Duration(days: 8)),
        ),
      ];

      GetIt.instance.registerSingleton<TarefasHabitosController>(
        _FakeTarefasHabitosController(items),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme(TextTheme()).light(),
          home: const Scaffold(
            body: ListaHabitosTarefasWidget(onlyTipo: 'tarefa'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch sort field to Data de Agendamento
      await tester.tap(find.byTooltip('Escolher campo de ordenação'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Data de Agendamento').last);
      await tester.pumpAndSettle();

      // Ascending: t_soon -> t_late -> t_null
      final double ySoon = tester.getTopLeft(find.text('Gama Próxima')).dy;
      final double yLate = tester.getTopLeft(find.text('Beta Distante')).dy;
      final double yNull = tester.getTopLeft(find.text('Alfa Sem Data')).dy;
      expect(ySoon, lessThanOrEqualTo(yLate));
      expect(yLate, lessThanOrEqualTo(yNull));
      // Use X coordinate as well because GridView arranges cards in rows on wide 800px surface
      Offset pSoon = tester.getTopLeft(find.text('Gama Próxima'));
      Offset pLate = tester.getTopLeft(find.text('Beta Distante'));
      Offset pNull = tester.getTopLeft(find.text('Alfa Sem Data'));
      expect(pSoon.dx, lessThan(pLate.dx));
      expect(pLate.dx, lessThan(pNull.dx));

      // Toggle to Descending: t_late -> t_soon -> t_null (null STILL last!)
      await tester.tap(find.byTooltip('Ordem Crescente'));
      await tester.pumpAndSettle();

      pSoon = tester.getTopLeft(find.text('Gama Próxima'));
      pLate = tester.getTopLeft(find.text('Beta Distante'));
      pNull = tester.getTopLeft(find.text('Alfa Sem Data'));
      expect(pLate.dx, lessThan(pSoon.dx));
      expect(pSoon.dx, lessThan(pNull.dx));
    },
  );

  testWidgets(
    'applies cool-to-warm schedule badge colors and fade pulse animation only for near/overdue tasks',
    (tester) async {
      final now = DateTime.now();
      final cat = CategoriasTarefasHabitosModel(
        id: 'c1',
        nome: 'Casa',
        cor: AppColors.primaryLight,
        usuario: 'u1',
      );
      final items = [
        _makeTask(
          id: 't_far',
          nome: 'Tarefa Fria',
          agendamento: now.add(const Duration(days: 10)),
          categoria: cat,
        ),
        _makeTask(
          id: 't_overdue',
          nome: 'Tarefa Atrasada',
          agendamento: now.subtract(const Duration(hours: 2)),
          categoria: cat,
        ),
        _makeTask(id: 't_none', nome: 'Tarefa Sem Data'),
      ];

      GetIt.instance.registerSingleton<TarefasHabitosController>(
        _FakeTarefasHabitosController(items),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme(TextTheme()).light(),
          home: const Scaffold(
            body: ListaHabitosTarefasWidget(onlyTipo: 'tarefa'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(tester.takeException(), isNull);

      // Far task badge uses cold pastelInfoContainer
      final farBadge = tester.widget<Container>(
        find.byKey(const ValueKey('task_agendamento_badge_t_far')),
      );
      final farDeco = farBadge.decoration! as BoxDecoration;
      expect(farDeco.color, AppColors.pastelInfoContainer);

      // Overdue task badge uses hot pastelErrorContainer and overdue icon
      final overdueBadge = tester.widget<Container>(
        find.byKey(const ValueKey('task_agendamento_badge_t_overdue')),
      );
      final overdueDeco = overdueBadge.decoration! as BoxDecoration;
      expect(overdueDeco.color, AppColors.pastelErrorContainer);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('task_agendamento_badge_t_overdue')),
          matching: find.byIcon(Icons.event_busy_rounded),
        ),
        findsOneWidget,
      );

      // Exactly 1 repeating fade Animate widget (for overdue task; far & none do not animate)
      expect(find.byType(Animate), findsOneWidget);

      // Also verify Dark Theme renders cleanly
      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme(TextTheme()).dark(),
          home: const Scaffold(
            body: ListaHabitosTarefasWidget(onlyTipo: 'tarefa'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    },
  );
}
