import 'package:appwrite/models.dart' as models;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/criar_editar_categoria_page.dart';
import 'package:ppvdigital/app/capacitacao/criar_editar_categoria_transacao_page.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/categorias_controller.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/categorias_page.dart';
import 'package:ppvdigital/app/login/login_controller.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/categoria_transacao_model.dart';
import 'package:ppvdigital/models/categorias_tarefas_habitos_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/contato_model.dart';
import 'package:ppvdigital/models/divisao_transacao_model.dart';
import 'package:ppvdigital/models/local/app_database.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/repositories/financas_repository.dart';
import 'package:ppvdigital/routes.g.dart';
import 'package:routefly/routefly.dart';

class _MockLoginController extends LoginController {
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

class _FakeFinancasRepo implements FinancasRepository {
  String? lastCreatedIcon;
  String? lastUpdatedIcon;
  final List<CategoriaTransacaoModel> categorias = <CategoriaTransacaoModel>[];

  @override
  Future<bool> createCategoria({
    required String name,
    String? icone,
    required String hexColor,
    required String usuarioId,
  }) async {
    lastCreatedIcon = icone;
    return true;
  }

  @override
  Future<bool> updateCategoria({
    required String id,
    required String name,
    String? icone,
    required String hexColor,
  }) async {
    lastUpdatedIcon = icone;
    return true;
  }

  @override
  Future<bool> deleteCategoria({required String id}) async => true;

  @override
  Future<List<CategoriaTransacaoModel>> getCategorias({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => categorias;

  @override
  Stream<List<CategoriaTransacaoModel>> watchCategorias({
    required String usuarioId,
    bool forceLocal = false,
  }) => Stream.value(categorias);

  @override
  Future<String?> getSetting(String key) async => null;
  @override
  Future<void> saveSetting(String key, String value) async {}
  @override
  Future<List<ContaModel>> getContas({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => <ContaModel>[];
  @override
  Future<List<ContatoModel>> getContatos({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => <ContatoModel>[];
  @override
  Future<List<TransacaoModel>> getTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => <TransacaoModel>[];
  @override
  Future<List<DivisaoTransacaoModel>> getDivisoes({
    required List<String> contatoResponsavelIds,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => <DivisaoTransacaoModel>[];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCategoriasController extends CategoriasController {
  String? lastCreatedIcon;
  String? lastUpdatedIcon;

  @override
  void init() {}

  @override
  Future<bool> loadDocuments() async => true;

  @override
  Future<bool> createCategory({
    required String nome,
    required Color cor,
    String? pai,
    String? icone,
  }) async {
    lastCreatedIcon = icone;
    return true;
  }

  @override
  Future<bool> updateCategory({
    required String id,
    required String nome,
    required Color cor,
    String? pai,
    String? icone,
  }) async {
    lastUpdatedIcon = icone;
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (MethodCall methodCall) async => '.',
  );

  late AppDatabase db;
  late _FakeFinancasRepo fakeFinancasRepo;
  late _FakeCategoriasController fakeCategoriasController;

  setUp(() async {
    await Core.getIt.reset();
    db = AppDatabase(NativeDatabase.memory());
    fakeFinancasRepo = _FakeFinancasRepo();
    fakeCategoriasController = _FakeCategoriasController();

    Core.getIt.registerSingleton<AppDatabase>(db);
    Core.getIt.registerSingleton<LoginController>(_MockLoginController());
    Core.getIt.registerSingleton<FinancasRepository>(fakeFinancasRepo);
    Core.getIt.registerSingleton<FinancasController>(
      FinancasController(fakeFinancasRepo),
    );
    Core.getIt.registerSingleton<CategoriasController>(fakeCategoriasController);
  });

  tearDown(() async {
    await db.close();
    await Core.getIt.reset();
  });

  testWidgets('CriarEditarCategoriaTransacaoPage picks non-legacy icon from full catalog and saves it', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CriarEditarCategoriaTransacaoPage(),
        ),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome da Categoria'),
      'Foguete',
    );

    final openPickerBtn = find.text('Ver todos os ${AppIcons.totalCount} ícones');
    await tester.ensureVisible(openPickerBtn);
    await tester.pumpAndSettle();
    await tester.tap(openPickerBtn);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byWidgetPredicate(
        (w) => w is TextField && (w.decoration?.hintText?.contains('Buscar ícone') ?? false),
      ),
      'rocket_launch_rounded',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.rocket_launch_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(fakeFinancasRepo.lastCreatedIcon, equals('rocket_launch_rounded'));
  });

  testWidgets('CriarEditarCategoriaTransacaoPage displays non-legacy icon when editing', (
    tester,
  ) async {
    final existing = CategoriaTransacaoModel(
      id: 'cat_fin_1',
      userId: 'user_test',
      name: 'Viagens',
      icone: 'rocket_launch_rounded',
      cor: AppColors.primaryLight,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CriarEditarCategoriaTransacaoPage(editingItem: existing),
        ),
      ),
    );

    expect(find.text('rocket launch (arredondado)'), findsOneWidget);

    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(fakeFinancasRepo.lastUpdatedIcon, equals('rocket_launch_rounded'));
  });

  testWidgets('CriarEditarCategoriaPage picks non-legacy icon and saves without losing state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: Routefly.routerConfig(
          initialPath: routePaths.capacitacao.criarEditarCategoria,
          routes: <RouteEntity>[
            RouteEntity(
              key: routePaths.capacitacao.criarEditarCategoria,
              uri: Uri.parse(routePaths.capacitacao.criarEditarCategoria),
              routeBuilder: (ctx, settings) => Routefly.defaultRouteBuilder(
                ctx,
                settings,
                const CriarEditarCategoriaPage(),
              ),
            ),
            RouteEntity(
              key: routePaths.capacitacao.tarefasHabitos.categorias,
              uri: Uri.parse(routePaths.capacitacao.tarefasHabitos.categorias),
              routeBuilder: (ctx, settings) => Routefly.defaultRouteBuilder(
                ctx,
                settings,
                const Scaffold(body: Text('Categorias')),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome da Categoria'),
      'Academia',
    );

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();

    final openPickerBtn = find.text('Ver todos os ${AppIcons.totalCount} ícones');
    await tester.ensureVisible(openPickerBtn);
    await tester.pumpAndSettle();
    await tester.tap(openPickerBtn);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byWidgetPredicate(
        (w) => w is TextField && (w.decoration?.hintText?.contains('Buscar ícone') ?? false),
      ),
      'fitness_center_outlined',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.fitness_center_outlined));
    await tester.pumpAndSettle();

    expect(find.text('fitness center (contorno)'), findsOneWidget);

    final saveBtn = find.text('Salvar Categoria');
    await tester.scrollUntilVisible(
      saveBtn,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(
      fakeCategoriasController.lastCreatedIcon,
      equals('fitness_center_outlined'),
    );
  });

  testWidgets('CategoriasPage renders saved category icon and fallback icon', (
    tester,
  ) async {
    fakeCategoriasController.categoriasList.addAll(<CategoriasTarefasHabitosModel>[
      CategoriasTarefasHabitosModel(
        id: 'c1',
        nome: 'Academia',
        cor: AppColors.primaryLight,
        icone: 'fitness_center_outlined',
        usuario: 'user_test',
      ),
      CategoriasTarefasHabitosModel(
        id: 'c2',
        nome: 'Geral',
        cor: AppColors.secondaryLight,
        usuario: 'user_test',
      ),
    ]);

    await tester.pumpWidget(
      const MaterialApp(
        home: CategoriasPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.fitness_center_outlined), findsOneWidget);
    expect(find.byIcon(Icons.category), findsOneWidget);
  });
}
