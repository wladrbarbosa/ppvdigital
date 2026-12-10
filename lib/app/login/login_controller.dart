import 'dart:async';
import 'dart:convert';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/enums.dart';
import 'package:appwrite/models.dart' hide Account;
import 'package:flutter/foundation.dart';
import 'package:mobx/mobx.dart' as mobx;
import 'package:ppvdigital/app/routing/route_persistence_helper.dart';
import 'package:ppvdigital/controllers/backup_controller.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/models/local/app_database.dart';
import 'package:ppvdigital/routes.g.dart';
import 'package:routefly/routefly.dart';

enum AuthStatus { uninitialized, authenticated, unauthenticated }

class LoginController {
  // Constructor
  LoginController({this.customAccount}) {
    init();
    loadUser();
  }

  @visibleForTesting
  final Account? customAccount;

  final StreamController<AuthStatus> _statusStreamController =
      StreamController<AuthStatus>.broadcast();

  late final Account account;
  final mobx.Observable<User?> _currentUser = mobx.Observable<User?>(
    null,
    name: 'currentUser',
  );
  final mobx.Observable<AuthStatus> _authStatus = mobx.Observable<AuthStatus>(
    AuthStatus.uninitialized,
    name: 'authStatus',
  );

  Future<void>? _inFlightLoadUser;
  String? _pendingRedirectRoute;
  String? _activePostLoginTarget;

  // Getter methods
  User? get currentUser => _currentUser.value;
  AuthStatus get status => _authStatus.value;
  String? get username => _currentUser.name;
  String? get email => _currentUser.value?.email;
  String? get userid => _currentUser.value?.$id;
  String? get pendingRedirectRoute => _pendingRedirectRoute;
  StreamSubscription<AuthStatus>? statusSubscription;

  void _setStatus(AuthStatus newStatus) {
    mobx.runInAction(() {
      _authStatus.value = newStatus;
    });
    if (!_statusStreamController.isClosed) {
      _statusStreamController.add(newStatus);
    }
  }

  void addStatusListener(void Function(AuthStatus)? callback) {
    statusSubscription?.cancel();
    statusSubscription = _statusStreamController.stream.listen(callback);
    if (callback != null && _authStatus.value != AuthStatus.uninitialized) {
      final currentStatus = _authStatus.value;
      Future.microtask(() => callback(currentStatus));
    }
  }

  void removeStatusListener(void Function(AuthStatus)? callback) {
    statusSubscription?.cancel();
    statusSubscription = null;
  }

  void setPendingRedirectRoute(String? route) {
    if (route == null || route.isEmpty) return;
    final sanitized = RoutePersistenceHelper.sanitizeUri(Uri.parse(route));
    if (!RoutePersistenceHelper.isEntryOrLoginRoute(sanitized.path)) {
      _pendingRedirectRoute = sanitized.toString();
    }
  }

  String consumePostLoginRoute() {
    final target = _pendingRedirectRoute ?? routePaths.home;
    _pendingRedirectRoute = null;
    return target;
  }

  // Initialize the Appwrite client
  void init() {
    account = customAccount ?? Account(Core.client);
  }

  Future<void> _handleUserAuthenticated(
    User user, {
    bool emitStatus = true,
  }) async {
    if (Core.getIt.isRegistered<AppDatabase>()) {
      try {
        final cachedJson = await Core.database.getSetting('cached_user_json');
        String? previousUserId;
        if (cachedJson != null) {
          try {
            final prevUser = User.fromMap(
              json.decode(cachedJson) as Map<String, dynamic>,
            );
            previousUserId = prevUser.$id;
          } catch (_) {}
        }

        // If switching to a different user, clear all previous user data and reset controllers
        if (previousUserId != null && previousUserId != user.$id) {
          Core.resetAllControllers();
          await Core.database.clearAllUserData();
        }

        await Core.database.setSetting(
          'cached_user_json',
          json.encode(user.toMap()),
        );
      } catch (_) {}
    }

    mobx.runInAction(() {
      _currentUser.value = user;
    });
    if (emitStatus) {
      _setStatus(AuthStatus.authenticated);
    }

    if (Core.getIt.isRegistered<BackupController>()) {
      Future.microtask(
        () => Core.backupController.checkAndExecuteDailyBackup(),
      );
    }
  }

  Future<void> _validateRemoteSession(User cachedUser) async {
    try {
      final user = await account.get();
      await _handleUserAuthenticated(
        user,
        emitStatus: user.$id != cachedUser.$id,
      );
    } on AppwriteException catch (e) {
      if (e.code == 401) {
        Core.resetAllControllers();
        if (Core.getIt.isRegistered<AppDatabase>()) {
          try {
            await Core.database.clearAllUserData();
          } catch (_) {}
        }
        mobx.runInAction(() {
          _currentUser.value = null;
        });
        _setStatus(AuthStatus.unauthenticated);
      }
    } catch (_) {
      // Offline or transient network error: preserve cached authenticated state.
    }
  }

  Future<void> loadUser() {
    return _inFlightLoadUser ??= _performLoadUser().whenComplete(() {
      _inFlightLoadUser = null;
    });
  }

  Future<void> _performLoadUser() async {
    User? cachedUser;
    if (Core.getIt.isRegistered<AppDatabase>()) {
      try {
        final cachedJson = await Core.database.getSetting('cached_user_json');
        if (cachedJson != null && cachedJson.isNotEmpty) {
          cachedUser = User.fromMap(
            json.decode(cachedJson) as Map<String, dynamic>,
          );
        }
      } catch (_) {
        cachedUser = null;
      }
    }

    if (cachedUser != null) {
      mobx.runInAction(() {
        _currentUser.value = cachedUser;
      });
      _setStatus(AuthStatus.authenticated);
      unawaited(_validateRemoteSession(cachedUser));
      return;
    }

    try {
      final user = await account.get();
      await _handleUserAuthenticated(user);
    } catch (_) {
      mobx.runInAction(() {
        _currentUser.value = null;
      });
      _setStatus(AuthStatus.unauthenticated);
    }
  }

  Future<User> createUser(String email, String password, String name) async {
    final user = await account.create(
      userId: ID.unique(),
      email: email,
      password: password,
      name: name,
    );
    return user;
  }

  Future<Session> createEmailPasswordSession(
    String email,
    String password,
  ) async {
    try {
      final session = await account.createEmailPasswordSession(
        email: email,
        password: password,
      );
      final user = await account.get();
      await _handleUserAuthenticated(user);
      return session;
    } on AppwriteException catch (e) {
      if (e.type == 'user_session_already_exists') {
        try {
          await account.deleteSession(sessionId: 'current');
        } catch (_) {}
        final session = await account.createEmailPasswordSession(
          email: email,
          password: password,
        );
        final user = await account.get();
        await _handleUserAuthenticated(user);
        return session;
      }
      rethrow;
    }
  }

  Future<dynamic> signInWithProvider({required OAuthProvider provider}) async {
    final dynamic session = await account.createOAuth2Session(
      provider: provider,
    );
    final user = await account.get();
    await _handleUserAuthenticated(user);
    return session;
  }

  Future<void> signOut() async {
    try {
      await account.deleteSession(sessionId: 'current');
    } catch (_) {}
    _pendingRedirectRoute = null;
    _activePostLoginTarget = null;
    Core.resetAllControllers();
    if (Core.getIt.isRegistered<AppDatabase>()) {
      await Core.database.clearAllUserData();
    }
    mobx.runInAction(() {
      _currentUser.value = null;
    });
    _setStatus(AuthStatus.unauthenticated);
  }

  Future<Preferences> getUserPreferences() async {
    return await account.getPrefs();
  }

  Future<User> updatePreferences({required String bio}) {
    return account.updatePrefs(prefs: {'bio': bio});
  }

  void checkAuthentication(
    String currentUri, {
    FutureOr<void> Function(String path)? navigate,
  }) {
    final nav = navigate ?? Routefly.navigate;
    final sanitized = RoutePersistenceHelper.sanitizeUri(Uri.parse(currentUri));
    final currentPath = sanitized.path;

    if (_authStatus.value == AuthStatus.uninitialized) {
      return;
    }

    if (_authStatus.value == AuthStatus.unauthenticated) {
      _activePostLoginTarget = null;
      if (currentPath != routePaths.login) {
        if (currentPath != routePaths.path) {
          setPendingRedirectRoute(sanitized.toString());
        }
        nav(routePaths.login);
      }
      return;
    }

    if (_authStatus.value == AuthStatus.authenticated) {
      if (RoutePersistenceHelper.isEntryOrLoginRoute(currentPath)) {
        if (_activePostLoginTarget != null) {
          return;
        }
        final target = consumePostLoginRoute();
        final result = nav(target);
        if (result is Future) {
          _activePostLoginTarget = target;
          unawaited(
            result.whenComplete(() {
              if (_activePostLoginTarget == target) {
                _activePostLoginTarget = null;
              }
            }),
          );
        }
      } else {
        _pendingRedirectRoute = null;
        _activePostLoginTarget = null;
      }
    }
  }
}
