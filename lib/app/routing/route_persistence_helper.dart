import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ppvdigital/routes.g.dart';

class RoutePersistenceHelper {
  const RoutePersistenceHelper._();

  static const Set<String> transientQueryParams = {'_pwa_refresh'};

  static String resolveInitialPath({
    String? platformDefaultRouteName,
    Uri? webBaseUri,
    bool? isWebOverride,
  }) {
    final isWeb = isWebOverride ?? kIsWeb;
    final defaultRoute = platformDefaultRouteName ??
        WidgetsBinding.instance.platformDispatcher.defaultRouteName;

    late final Uri parsedUri;

    if (isWeb) {
      final base = webBaseUri ?? Uri.base;
      if (defaultRoute.isNotEmpty && defaultRoute != '/') {
        parsedUri = Uri.parse(defaultRoute);
      } else if (base.hasFragment && base.fragment.startsWith('/')) {
        parsedUri = Uri.parse(base.fragment);
      } else if (base.path.isNotEmpty && base.path != '/') {
        parsedUri = Uri(
          path: base.path,
          queryParameters:
              base.queryParametersAll.isEmpty ? null : base.queryParametersAll,
        );
      } else {
        final fallback = Uri.parse(defaultRoute.isNotEmpty ? defaultRoute : '/');
        if (defaultRoute == '/' && base.hasQuery) {
          parsedUri = Uri(
            path: fallback.path,
            queryParameters: base.queryParametersAll,
          );
        } else {
          parsedUri = fallback;
        }
      }
    } else {
      parsedUri = Uri.parse(defaultRoute.isNotEmpty ? defaultRoute : '/');
    }

    return sanitizeUri(parsedUri).toString();
  }

  static Uri sanitizeUri(Uri uri) {
    var cleanPath = uri.path;
    if (cleanPath.isEmpty ||
        cleanPath == '/index.html' ||
        cleanPath == '/auth.html') {
      cleanPath = '/';
    } else if (cleanPath.length > 1 && cleanPath.endsWith('/')) {
      cleanPath = cleanPath.replaceFirst(RegExp(r'/+$'), '');
      if (cleanPath.isEmpty) {
        cleanPath = '/';
      }
    }

    final filteredParams = <String, List<String>>{};
    uri.queryParametersAll.forEach((key, values) {
      if (!transientQueryParams.contains(key)) {
        filteredParams[key] = values;
      }
    });

    return Uri(
      path: cleanPath,
      queryParameters: filteredParams.isEmpty ? null : filteredParams,
    );
  }

  static String? defaultFallbackRouteFor(String path) {
    if (path == routePaths.capacitacao.criarEditarTransacao ||
        path == routePaths.capacitacao.criarEditarConta ||
        path == routePaths.capacitacao.criarEditarContato ||
        path == routePaths.capacitacao.criarEditarCategoriaTransacao) {
      return routePaths.capacitacao.financas;
    }
    if (path == routePaths.capacitacao.criarEditarHabitoTarefa) {
      return routePaths.capacitacao.tarefasHabitos.dashboard;
    }
    if (path == routePaths.capacitacao.criarEditarCategoria) {
      return routePaths.capacitacao.tarefasHabitos.categorias;
    }
    return null;
  }

  static bool isEntryOrLoginRoute(String path) {
    return path == routePaths.path || path == routePaths.login;
  }
}
