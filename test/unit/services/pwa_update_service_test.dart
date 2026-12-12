import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ppvdigital/services/pwa_update_service.dart';

void main() {
  group('PwaUpdateService', () {
    test('retorna false fora da Web quando isWebOverride é false', () async {
      var called = false;
      final client = MockClient((request) async {
        called = true;
        return http.Response('{}', 200);
      });

      final result = await PwaUpdateService.isUpdateAvailable(
        'b0.33.0+1',
        client: client,
        isWebOverride: false,
      );

      expect(result, isFalse);
      expect(called, isFalse);
    });

    test(
      'consulta version.json na raiz e retorna true quando servidor difere',
      () async {
        Uri? requestedUri;
        final client = MockClient((request) async {
          requestedUri = request.url;
          return http.Response(
            jsonEncode({'version': '0.35.0', 'build_number': '1'}),
            200,
          );
        });

        final result = await PwaUpdateService.isUpdateAvailable(
          'b0.33.0+1',
          client: client,
          isWebOverride: true,
        );

        expect(result, isTrue);
        expect(requestedUri?.path, '/version.json');
        expect(requestedUri?.queryParameters.containsKey('t'), isTrue);
      },
    );

    test('retorna false quando versão limpa coincide com o servidor', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({'version': '0.33.0', 'build_number': '1'}),
          200,
        );
      });

      final result = await PwaUpdateService.isUpdateAvailable(
        'b0.33.0+1',
        client: client,
        isWebOverride: true,
      );

      expect(result, isFalse);
    });

    test('retorna false em falha HTTP ou JSON inválido', () async {
      final errorClient = MockClient(
        (request) async => http.Response('Not Found', 404),
      );
      expect(
        await PwaUpdateService.isUpdateAvailable(
          '0.33.0+1',
          client: errorClient,
          isWebOverride: true,
        ),
        isFalse,
      );

      final brokenClient = MockClient(
        (request) async => http.Response('{invalid', 200),
      );
      expect(
        await PwaUpdateService.isUpdateAvailable(
          '0.33.0+1',
          client: brokenClient,
          isWebOverride: true,
        ),
        isFalse,
      );
    });
  });
}
