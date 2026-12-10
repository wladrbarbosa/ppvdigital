import 'dart:async';
import 'dart:convert';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ppvdigital/app/login/login_controller.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/models/local/app_database.dart';
import 'package:ppvdigital/routes.g.dart';

models.User _buildUser({
  String id = 'user_1',
  String name = 'Wladimir',
  String email = 'wlad@test.com',
}) {
  return models.User(
    $id: id,
    $createdAt: '2026-01-01T00:00:00Z',
    $updatedAt: '2026-01-01T00:00:00Z',
    name: name,
    registration: '2026-01-01T00:00:00Z',
    status: true,
    labels: const [],
    passwordUpdate: '2026-01-01T00:00:00Z',
    email: email,
    phone: '',
    emailVerification: true,
    phoneVerification: false,
    mfa: false,
    prefs: models.Preferences(data: const {}),
    targets: const [],
    accessedAt: '2026-01-01T00:00:00Z',
  );
}

class FakeAccount implements Account {
  FakeAccount({required this.onGet});

  Future<models.User> Function() onGet;
  int getCalls = 0;

  @override
  Future<models.User> get() {
    getCalls++;
    return onGet();
  }

  @override
  Future deleteSession({required String sessionId}) async => {};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class StubLoginController extends LoginController {
  StubLoginController();

  @override
  void init() {}

  @override
  Future<void> loadUser() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LoginController Route Persistence & Auth State', () {
    late AppDatabase db;

    setUp(() async {
      await Core.getIt.reset();
      db = AppDatabase(NativeDatabase.memory());
      Core.getIt.registerSingleton<AppDatabase>(db);
    });

    tearDown(() async {
      await Core.getIt.reset();
      await db.close();
    });

    test('checkAuthentication holds while uninitialized', () {
      final controller = StubLoginController();
      final navigated = <String>[];

      controller.checkAuthentication(
        '/capacitacao/financas',
        navigate: navigated.add,
      );

      expect(controller.status, AuthStatus.uninitialized);
      expect(navigated, isEmpty);
      expect(controller.pendingRedirectRoute, isNull);
    });

    test('checkAuthentication captures pending redirect and goes to /login when unauthenticated', () async {
      final fakeAccount = FakeAccount(
        onGet: () async => throw AppwriteException('unauthorized', 401),
      );
      final controller = LoginController(customAccount: fakeAccount);
      await controller.loadUser();

      final navigated = <String>[];
      controller.checkAuthentication(
        '/capacitacao/financas?_pwa_refresh=123',
        navigate: navigated.add,
      );

      expect(controller.status, AuthStatus.unauthenticated);
      expect(navigated, [routePaths.login]);
      expect(controller.pendingRedirectRoute, '/capacitacao/financas');

      // Does not navigate again if already on /login
      navigated.clear();
      controller.checkAuthentication(routePaths.login, navigate: navigated.add);
      expect(navigated, isEmpty);

      // Root '/' navigates to /login without setting pendingRedirectRoute
      controller.checkAuthentication('/', navigate: navigated.add);
      expect(navigated, [routePaths.login]);
      expect(controller.pendingRedirectRoute, '/capacitacao/financas');
    });

    test('checkAuthentication stays on protected routes when authenticated', () async {
      final fakeAccount = FakeAccount(onGet: () async => _buildUser());
      final controller = LoginController(customAccount: fakeAccount);
      await controller.loadUser();

      final navigated = <String>[];
      controller.checkAuthentication(
        routePaths.capacitacao.financas,
        navigate: navigated.add,
      );
      controller.checkAuthentication(
        routePaths.capacitacao.tarefasHabitos.calendario,
        navigate: navigated.add,
      );

      expect(controller.status, AuthStatus.authenticated);
      expect(navigated, isEmpty);
    });

    test('checkAuthentication redirects from / or /login to pendingRedirectRoute and then /home', () async {
      final fakeAccount = FakeAccount(
        onGet: () async => throw AppwriteException('unauthorized', 401),
      );
      final controller = LoginController(customAccount: fakeAccount);
      await controller.loadUser();

      final navigated = <String>[];
      controller.checkAuthentication(
        '/capacitacao/tarefas_habitos/calendario?view=month',
        navigate: navigated.add,
      );
      expect(navigated, [routePaths.login]);
      expect(
        controller.pendingRedirectRoute,
        '/capacitacao/tarefas_habitos/calendario?view=month',
      );

      // Simulate user becoming authenticated
      fakeAccount.onGet = () async => _buildUser();
      await controller.loadUser();

      navigated.clear();
      controller.checkAuthentication(routePaths.login, navigate: navigated.add);
      expect(navigated, ['/capacitacao/tarefas_habitos/calendario?view=month']);
      expect(controller.pendingRedirectRoute, isNull);

      // Subsequent login/entry check falls back to /home
      navigated.clear();
      controller.checkAuthentication('/', navigate: navigated.add);
      expect(navigated, [routePaths.home]);
    });

    test('concurrent checkAuthentication while Future navigate is in-flight prevents double redirect to /home', () async {
      final fakeAccount = FakeAccount(
        onGet: () async => throw AppwriteException('unauthorized', 401),
      );
      final controller = LoginController(customAccount: fakeAccount);
      await controller.loadUser();

      controller.setPendingRedirectRoute(routePaths.capacitacao.financas);

      fakeAccount.onGet = () async => _buildUser();
      await controller.loadUser();

      final completer = Completer<void>();
      final navigated = <String>[];

      controller.checkAuthentication(
        routePaths.login,
        navigate: (path) {
          navigated.add(path);
          return completer.future;
        },
      );
      // Second call before the first async navigation finishes
      controller.checkAuthentication(
        routePaths.login,
        navigate: (path) {
          navigated.add(path);
          return completer.future;
        },
      );

      expect(navigated, [routePaths.capacitacao.financas]);

      completer.complete();
      await Future<void>.delayed(Duration.zero);
    });

    test('signOut clears pendingRedirectRoute and sets status to unauthenticated', () async {
      final fakeAccount = FakeAccount(onGet: () async => _buildUser());
      final controller = LoginController(customAccount: fakeAccount);
      await controller.loadUser();
      controller.setPendingRedirectRoute(routePaths.capacitacao.financas);

      await controller.signOut();

      expect(controller.status, AuthStatus.unauthenticated);
      expect(controller.currentUser, isNull);
      expect(controller.pendingRedirectRoute, isNull);
    });

    test('late addStatusListener receives already-resolved status via microtask', () async {
      final fakeAccount = FakeAccount(onGet: () async => _buildUser());
      final controller = LoginController(customAccount: fakeAccount);
      await controller.loadUser();

      final received = <AuthStatus>[];
      controller.addStatusListener(received.add);
      await Future<void>.delayed(Duration.zero);

      expect(received, [AuthStatus.authenticated]);
      controller.removeStatusListener(received.add);
    });

    test('cache-first loadUser hydrates immediately and keeps auth on offline error', () async {
      final cachedUser = _buildUser(id: 'cached_1');
      await db.setSetting(
        'cached_user_json',
        json.encode(cachedUser.toMap()),
      );

      final fakeAccount = FakeAccount(
        onGet: () async => throw Exception('offline'),
      );
      final controller = LoginController(customAccount: fakeAccount);
      await controller.loadUser();
      await Future<void>.delayed(Duration.zero);

      expect(controller.status, AuthStatus.authenticated);
      expect(controller.currentUser?.$id, 'cached_1');
    });

    test('cache-first loadUser invalidates session when remote validation returns 401', () async {
      final cachedUser = _buildUser(id: 'cached_1');
      await db.setSetting(
        'cached_user_json',
        json.encode(cachedUser.toMap()),
      );

      final fakeAccount = FakeAccount(
        onGet: () async => throw AppwriteException('invalid_session', 401),
      );
      final controller = LoginController(customAccount: fakeAccount);
      await controller.loadUser();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(controller.status, AuthStatus.unauthenticated);
      expect(controller.currentUser, isNull);
      expect(await db.getSetting('cached_user_json'), isNull);
    });

    test('loadUser deduplicates concurrent in-flight calls', () async {
      final completer = Completer<models.User>();
      final fakeAccount = FakeAccount(onGet: () => completer.future);
      final controller = LoginController(customAccount: fakeAccount);

      // Constructor already triggered one loadUser(); a concurrent call shares it.
      final f2 = controller.loadUser();
      await Future<void>.delayed(Duration.zero);
      expect(fakeAccount.getCalls, 1);

      completer.complete(_buildUser());
      await f2;

      expect(fakeAccount.getCalls, 1);
      expect(controller.status, AuthStatus.authenticated);
    });
  });
}
