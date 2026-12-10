import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:material_ui/material_ui.dart' as flutter_material;
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/tarefas_habitos_layout.dart';
import 'package:ppvdigital/app/login/auth_builder.dart';
import 'package:ppvdigital/app/login/login_controller.dart';
import 'package:ppvdigital/app/routing/route_persistence_helper.dart';
import 'package:ppvdigital/controllers/theme_controller.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/l10n/app_localizations.dart';
import 'package:ppvdigital/routes.g.dart';
import 'package:ppvdigital/theme.dart';
import 'package:ppvdigital/util.dart';
import 'package:routefly/routefly.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_localizations/syncfusion_localizations.dart';

class RootAppWidget extends StatefulWidget {
  const RootAppWidget({super.key, this.initialPath});

  final String? initialPath;

  @override
  State<RootAppWidget> createState() => _RootAppWidgetState();
}

class _RootAppWidgetState extends State<RootAppWidget>
    with WidgetsBindingObserver {
  MaterialTheme? _materialTheme;
  late final RouterConfig<Object> _routerConfig;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final resolvedInitialPath =
        widget.initialPath ?? RoutePersistenceHelper.resolveInitialPath();
    _routerConfig = Routefly.routerConfig(
      routes: routes,
      initialPath: resolvedInitialPath,
      middlewares: [_guardRoute],
    )!;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_materialTheme == null) {
      final TextTheme textTheme = createTextTheme(
        context,
        'Plus Jakarta Sans',
        'Plus Jakarta Sans',
      );
      _materialTheme = MaterialTheme(textTheme);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      log('AppLifecycleState.resumed');
      if (Core.loginController.currentUser != null) {
        Core.financasController.loadDocuments(forceSync: true);
        Core.tarefasHabitosController.loadDocuments(forceSync: true);
      }
      if (kIsWeb) {
        WidgetsBinding.instance.scheduleFrame();
        Future.delayed(const Duration(milliseconds: 50), () {
          if (mounted) setState(() {});
        });
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) setState(() {});
        });
      }
    }
  }

  FutureOr<RouteInformation> _guardRoute(RouteInformation routeInformation) {
    var currentRouteInfo = routeInformation;
    final sanitizedUri = RoutePersistenceHelper.sanitizeUri(
      currentRouteInfo.uri,
    );
    if (sanitizedUri != currentRouteInfo.uri) {
      currentRouteInfo = currentRouteInfo.rewrite(sanitizedUri);
    }

    final loginCtrl = Core.maybeLoginController;
    final path = currentRouteInfo.uri.path;
    if (loginCtrl != null &&
        loginCtrl.status == AuthStatus.unauthenticated &&
        path != routePaths.login) {
      if (path != routePaths.path) {
        loginCtrl.setPendingRedirectRoute(currentRouteInfo.uri.toString());
      }
      currentRouteInfo = currentRouteInfo.redirect(Uri.parse(routePaths.login));
    } else if (loginCtrl != null &&
        loginCtrl.status == AuthStatus.authenticated &&
        RoutePersistenceHelper.isEntryOrLoginRoute(path)) {
      currentRouteInfo = currentRouteInfo.redirect(
        Uri.parse(loginCtrl.consumePostLoginRoute()),
      );
    }

    log(currentRouteInfo.uri.path);

    if (TarefasPageState.tabController != null &&
        currentRouteInfo.uri.path.contains('/capacitacao/tarefas_habitos')) {
      if (!TarefasPageState.fromTabClick) {
        final targetIndex = switch (currentRouteInfo.uri.path) {
          final String url
              when url == routePaths.capacitacao.tarefasHabitos.dashboard =>
            0,
          final String url
              when url == routePaths.capacitacao.tarefasHabitos.tarefas =>
            1,
          final String url
              when url == routePaths.capacitacao.tarefasHabitos.habitos =>
            2,
          final String url
              when url == routePaths.capacitacao.tarefasHabitos.calendario =>
            3,
          final String url
              when url == routePaths.capacitacao.tarefasHabitos.categorias =>
            4,
          _ => 0,
        };

        WidgetsBinding.instance.addPostFrameCallback((_) {
          Core.globalKey.currentContext
              ?.findAncestorStateOfType<TarefasPageState>()
              ?.updateTabIndex(targetIndex);
        });
      } else {
        TarefasPageState.fromTabClick = false;
      }
    }

    return currentRouteInfo;
  }

  @override
  Widget build(BuildContext context) {
    final List<LocalizationsDelegate<dynamic>> appLocalizationDelegates = [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
      SfGlobalLocalizations.delegate,
    ];

    final MaterialTheme theme = _materialTheme ??
        MaterialTheme(
          createTextTheme(
            context,
            'Plus Jakarta Sans',
            'Plus Jakarta Sans',
          ),
        );

    return Observer(
      builder: (context) {
        final currentPalette = Core.getIt.isRegistered<ThemeController>()
            ? Core.themeController.palette
            : AppThemePalette.menta;
        final currentMode = Core.getIt.isRegistered<ThemeController>()
            ? Core.themeController.themeMode
            : ThemeMode.system;

        return MaterialApp.router(
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) {
            final uiTheme = Theme.of(context);
            final flutterTheme = ThemeBridge.toFlutterMaterialTheme(uiTheme);
            return flutter_material.Theme(
              data: flutterTheme,
              child: SfTheme(
                data: uiTheme.brightness == Brightness.dark
                    ? SfThemeData.dark()
                    : SfThemeData.light(),
                child: AuthBuilder(child: child!),
              ),
            );
          },
          routerConfig: _routerConfig,
          debugShowCheckedModeBanner: false,
          title: 'Seapruma',
          themeMode: currentMode,
          theme: theme.light(currentPalette),
          darkTheme: theme.dark(currentPalette),
        );
      },
    );
  }
}
