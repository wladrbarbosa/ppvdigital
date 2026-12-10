import 'package:flutter_test/flutter_test.dart';
import 'package:ppvdigital/app/routing/route_persistence_helper.dart';
import 'package:ppvdigital/routes.g.dart';

void main() {
  group('RoutePersistenceHelper', () {
    group('sanitizeUri', () {
      test('normalizes empty, /index.html and /auth.html to root', () {
        expect(RoutePersistenceHelper.sanitizeUri(Uri.parse('')).toString(), '/');
        expect(
          RoutePersistenceHelper.sanitizeUri(Uri.parse('/index.html')).toString(),
          '/',
        );
        expect(
          RoutePersistenceHelper.sanitizeUri(Uri.parse('/auth.html')).toString(),
          '/',
        );
      });

      test('strips trailing slashes on non-root paths', () {
        expect(
          RoutePersistenceHelper.sanitizeUri(
            Uri.parse('/capacitacao/financas/'),
          ).toString(),
          '/capacitacao/financas',
        );
        expect(
          RoutePersistenceHelper.sanitizeUri(Uri.parse('/home///')).toString(),
          '/home',
        );
        expect(
          RoutePersistenceHelper.sanitizeUri(Uri.parse('/')).toString(),
          '/',
        );
      });

      test('removes transient _pwa_refresh query parameter while keeping others', () {
        expect(
          RoutePersistenceHelper.sanitizeUri(
            Uri.parse('/capacitacao/financas?_pwa_refresh=1712345678'),
          ).toString(),
          '/capacitacao/financas',
        );
        expect(
          RoutePersistenceHelper.sanitizeUri(
            Uri.parse('/capacitacao/financas?_pwa_refresh=123&tab=2&filter=all'),
          ).toString(),
          '/capacitacao/financas?tab=2&filter=all',
        );
      });
    });

    group('resolveInitialPath', () {
      test('on web uses Uri.base path when platformDefaultRouteName is / (WASM scenario)', () {
        final resolved = RoutePersistenceHelper.resolveInitialPath(
          platformDefaultRouteName: '/',
          webBaseUri: Uri.parse(
            'https://seapruma.app/capacitacao/tarefas_habitos/calendario?_pwa_refresh=999&view=week',
          ),
          isWebOverride: true,
        );

        expect(
          resolved,
          '/capacitacao/tarefas_habitos/calendario?view=week',
        );
      });

      test('on web uses platformDefaultRouteName when non-root', () {
        final resolved = RoutePersistenceHelper.resolveInitialPath(
          platformDefaultRouteName: '/capacitacao/financas/?_pwa_refresh=42',
          webBaseUri: Uri.parse('https://seapruma.app/home'),
          isWebOverride: true,
        );

        expect(resolved, '/capacitacao/financas');
      });

      test('on web supports hash fragment routes when defaultRouteName is /', () {
        final resolved = RoutePersistenceHelper.resolveInitialPath(
          platformDefaultRouteName: '/',
          webBaseUri: Uri.parse('https://seapruma.app/#/capacitacao/financas'),
          isWebOverride: true,
        );

        expect(resolved, '/capacitacao/financas');
      });

      test('on web preserves query parameters on root path and normalizes index.html', () {
        expect(
          RoutePersistenceHelper.resolveInitialPath(
            platformDefaultRouteName: '/',
            webBaseUri: Uri.parse('https://seapruma.app/?_pwa_refresh=1&src=pwa'),
            isWebOverride: true,
          ),
          '/?src=pwa',
        );
        expect(
          RoutePersistenceHelper.resolveInitialPath(
            platformDefaultRouteName: '',
            webBaseUri: Uri.parse('https://seapruma.app/index.html'),
            isWebOverride: true,
          ),
          '/',
        );
      });

      test('on non-web uses platformDefaultRouteName and ignores webBaseUri', () {
        expect(
          RoutePersistenceHelper.resolveInitialPath(
            platformDefaultRouteName: '/capacitacao/financas/',
            webBaseUri: Uri.parse('https://seapruma.app/ignored'),
            isWebOverride: false,
          ),
          '/capacitacao/financas',
        );
        expect(
          RoutePersistenceHelper.resolveInitialPath(
            platformDefaultRouteName: '',
            webBaseUri: Uri.parse('https://seapruma.app/ignored'),
            isWebOverride: false,
          ),
          '/',
        );
      });
    });

    group('defaultFallbackRouteFor', () {
      test('maps financas modal routes to financas layout', () {
        expect(
          RoutePersistenceHelper.defaultFallbackRouteFor(
            routePaths.capacitacao.criarEditarTransacao,
          ),
          routePaths.capacitacao.financas,
        );
        expect(
          RoutePersistenceHelper.defaultFallbackRouteFor(
            routePaths.capacitacao.criarEditarConta,
          ),
          routePaths.capacitacao.financas,
        );
        expect(
          RoutePersistenceHelper.defaultFallbackRouteFor(
            routePaths.capacitacao.criarEditarContato,
          ),
          routePaths.capacitacao.financas,
        );
        expect(
          RoutePersistenceHelper.defaultFallbackRouteFor(
            routePaths.capacitacao.criarEditarCategoriaTransacao,
          ),
          routePaths.capacitacao.financas,
        );
      });

      test('maps tarefas/habitos modal routes to their module pages', () {
        expect(
          RoutePersistenceHelper.defaultFallbackRouteFor(
            routePaths.capacitacao.criarEditarHabitoTarefa,
          ),
          routePaths.capacitacao.tarefasHabitos.dashboard,
        );
        expect(
          RoutePersistenceHelper.defaultFallbackRouteFor(
            routePaths.capacitacao.criarEditarCategoria,
          ),
          routePaths.capacitacao.tarefasHabitos.categorias,
        );
      });

      test('returns null for non-modal routes', () {
        expect(
          RoutePersistenceHelper.defaultFallbackRouteFor(routePaths.home),
          isNull,
        );
        expect(
          RoutePersistenceHelper.defaultFallbackRouteFor(
            routePaths.capacitacao.financas,
          ),
          isNull,
        );
      });
    });

    group('isEntryOrLoginRoute', () {
      test('returns true only for / and /login', () {
        expect(RoutePersistenceHelper.isEntryOrLoginRoute('/'), isTrue);
        expect(RoutePersistenceHelper.isEntryOrLoginRoute('/login'), isTrue);
        expect(RoutePersistenceHelper.isEntryOrLoginRoute('/home'), isFalse);
        expect(
          RoutePersistenceHelper.isEntryOrLoginRoute('/capacitacao/financas'),
          isFalse,
        );
      });
    });
  });
}
