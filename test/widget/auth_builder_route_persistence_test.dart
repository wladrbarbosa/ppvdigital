import 'dart:async';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/app/login/login_controller.dart';
import 'package:ppvdigital/app/login/login_page.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/models/categoria_transacao_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/contato_model.dart';
import 'package:ppvdigital/models/divisao_transacao_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/repositories/financas_repository.dart';
import 'package:ppvdigital/root_app_widget.dart';
import 'package:ppvdigital/routes.g.dart';
import 'package:routefly/routefly.dart';

class _ControlledAccount implements Account {
  _ControlledAccount(this.completer);

  Completer<models.User> completer;

  @override
  Future<models.User> get() => completer.future;

  @override
  Future deleteSession({required String sessionId}) async => {};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubFinancasRepo implements FinancasRepository {
  @override
  Future<String?> getSetting(String key) async => null;
  @override
  Future<void> saveSetting(String key, String value) async {}
  @override
  Future<List<ContaModel>> getContas({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => [];
  @override
  Future<List<CategoriaTransacaoModel>> getCategorias({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => [];
  @override
  Future<List<ContatoModel>> getContatos({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => [];
  @override
  Future<List<TransacaoModel>> getTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => [];
  @override
  Future<Set<String>> getActiveTransacaoIdsInMonth({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
  }) async => {};
  @override
  Future<List<DivisaoTransacaoModel>> getDivisoes({
    required List<String> contatoResponsavelIds,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => [];
  @override
  Stream<List<ContaModel>> watchContas({required String usuarioId}) =>
      Stream.value([]);
  @override
  Stream<List<CategoriaTransacaoModel>> watchCategorias({
    required String usuarioId,
  }) => Stream.value([]);
  @override
  Stream<List<ContatoModel>> watchContatos({required String usuarioId}) =>
      Stream.value([]);
  @override
  Stream<List<TransacaoModel>> watchTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
  }) => Stream.value([]);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

models.User _fakeUser() => models.User(
  $id: 'user_widget_1',
  $createdAt: '2026-01-01T00:00:00Z',
  $updatedAt: '2026-01-01T00:00:00Z',
  name: 'Usuário Teste',
  registration: '2026-01-01T00:00:00Z',
  status: true,
  labels: const [],
  passwordUpdate: '2026-01-01T00:00:00Z',
  email: 'teste@seapruma.app',
  phone: '',
  emailVerification: true,
  phoneVerification: false,
  mfa: false,
  prefs: models.Preferences(data: const {}),
  targets: const [],
  accessedAt: '2026-01-01T00:00:00Z',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall methodCall) async => '.',
    );
  });

  testWidgets(
    'RootAppWidget + AuthBuilder preserva rota profunda após autenticação e redireciona desautenticado com pendingRedirectRoute',
    (WidgetTester tester) async {
      await Core.getIt.reset();
      addTearDown(() => Core.getIt.reset());

      final authCompleter = Completer<models.User>();
      final controlledAccount = _ControlledAccount(authCompleter);
      final loginController = LoginController(customAccount: controlledAccount);

      Core.getIt.registerSingleton<LoginController>(loginController);
      Core.getIt.registerSingleton<FinancasController>(
        FinancasController(_StubFinancasRepo()),
      );

      await tester.pumpWidget(
        RootAppWidget(initialPath: routePaths.capacitacao.financas),
      );
      await tester.pump();

      // Enquanto uninitialized, AuthBuilder exibe overlay de carregamento
      expect(find.byType(CircularProgressIndicator), findsAtLeastNWidgets(1));
      expect(Routefly.currentUri.path, routePaths.capacitacao.financas);

      // Conclui autenticação com sucesso -> permanece em /capacitacao/financas
      authCompleter.complete(_fakeUser());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(Routefly.currentUri.path, routePaths.capacitacao.financas);
      expect(find.text('Finanças'), findsOneWidget);

      // Faz logout -> redireciona para /login e revela LoginPage sem overlay preso
      await loginController.signOut();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(Routefly.currentUri.path, routePaths.login);
      expect(find.byType(LoginPage), findsOneWidget);

      // Se tentar navegar para rota protegida sem autenticação, guarda rota pendente e vai para /login
      await Routefly.navigate(routePaths.home);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(Routefly.currentUri.path, routePaths.login);
      expect(loginController.pendingRedirectRoute, routePaths.home);

      // Ao autenticar novamente, retorna automaticamente para /home
      controlledAccount.completer = Completer<models.User>()
        ..complete(_fakeUser());
      await loginController.loadUser();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(Routefly.currentUri.path, routePaths.home);
      expect(find.text('Início'), findsOneWidget);
      expect(loginController.pendingRedirectRoute, isNull);
    },
  );
}
