import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/design_system/design_system.dart';

void main() {
  group('AppIcons catalog', () {
    test('exposes complete Material Icons catalog with > 8000 icons', () {
      expect(AppIcons.totalCount, greaterThan(8000));
      expect(AppIcons.allIcons.length, equals(AppIcons.totalCount));
    });

    test('includes all 10 legacy finance icons and all 4 visual styles', () {
      const legacyIcons = <String>[
        'monetization_on',
        'shopping_cart',
        'restaurant',
        'directions_car',
        'home',
        'medical_services',
        'school',
        'work',
        'account_balance',
        'category',
      ];
      for (final iconName in legacyIcons) {
        expect(AppIcons.contains(iconName), isTrue, reason: iconName);
      }

      expect(AppIcons.contains('home'), isTrue);
      expect(AppIcons.contains('home_outlined'), isTrue);
      expect(AppIcons.contains('home_rounded'), isTrue);
      expect(AppIcons.contains('home_sharp'), isTrue);
    });

    test('featuredFinanceIcons and featuredTaskHabitIcons all exist in catalog', () {
      for (final icon in AppIcons.featuredFinanceIcons) {
        expect(AppIcons.contains(icon), isTrue, reason: icon);
      }
      for (final icon in AppIcons.featuredTaskHabitIcons) {
        expect(AppIcons.contains(icon), isTrue, reason: icon);
      }
    });

    test('resolve and tryResolve handle valid, null, empty, and unknown names', () {
      expect(AppIcons.resolve('home'), equals(Icons.home));
      expect(AppIcons.resolve('home_outlined'), equals(Icons.home_outlined));
      expect(AppIcons.resolve(null), equals(Icons.category));
      expect(AppIcons.resolve(''), equals(Icons.category));
      expect(
        AppIcons.resolve('non_existent_xyz', fallback: Icons.monetization_on),
        equals(Icons.monetization_on),
      );

      expect(AppIcons.tryResolve('rocket_launch_rounded'), equals(Icons.rocket_launch_rounded));
      expect(AppIcons.tryResolve(null), isNull);
      expect(AppIcons.tryResolve(''), isNull);
      expect(AppIcons.tryResolve('unknown_icon_abc'), isNull);
      expect(AppIcons.contains(null), isFalse);
      expect(AppIcons.contains('unknown_icon_abc'), isFalse);
    });

    test('styleOf and formatLabel classify and format all 4 styles', () {
      expect(AppIcons.styleOf('home'), equals(AppIconStyle.filled));
      expect(AppIcons.styleOf('home_outlined'), equals(AppIconStyle.outlined));
      expect(AppIcons.styleOf('home_rounded'), equals(AppIconStyle.rounded));
      expect(AppIcons.styleOf('home_sharp'), equals(AppIconStyle.sharp));

      expect(AppIcons.formatLabel('monetization_on'), equals('monetization on'));
      expect(
        AppIcons.formatLabel('shopping_cart_outlined'),
        equals('shopping cart (contorno)'),
      );
      expect(
        AppIcons.formatLabel('rocket_launch_rounded'),
        equals('rocket launch (arredondado)'),
      );
      expect(
        AppIcons.formatLabel('fitness_center_sharp'),
        equals('fitness center (afiado)'),
      );
    });

    test('entriesForStyle partitions totalCount cleanly', () {
      final filled = AppIcons.entriesForStyle(AppIconStyle.filled);
      final outlined = AppIcons.entriesForStyle(AppIconStyle.outlined);
      final rounded = AppIcons.entriesForStyle(AppIconStyle.rounded);
      final sharp = AppIcons.entriesForStyle(AppIconStyle.sharp);
      final all = AppIcons.entriesForStyle(AppIconStyle.all);

      expect(all.length, equals(AppIcons.totalCount));
      expect(
        filled.length + outlined.length + rounded.length + sharp.length,
        equals(all.length),
      );
      expect(filled.length, greaterThan(2000));
      expect(outlined.length, greaterThan(2000));
      expect(rounded.length, greaterThan(2000));
      expect(sharp.length, greaterThan(2000));
    });

    test('search filters by English terms, tokens, style, and PT-BR synonyms', () {
      expect(AppIcons.search().length, equals(AppIcons.totalCount));
      expect(AppIcons.search(query: '   ').length, equals(AppIcons.totalCount));

      final rocketResults = AppIcons.search(
        query: 'rocket launch',
        style: AppIconStyle.rounded,
      );
      expect(
        rocketResults.any((e) => e.key == 'rocket_launch_rounded'),
        isTrue,
      );
      expect(
        rocketResults.every((e) => AppIcons.styleOf(e.key) == AppIconStyle.rounded),
        isTrue,
      );

      // PT-BR synonyms with and without accents
      final healthAccented = AppIcons.search(query: 'Saúde');
      final healthUnaccented = AppIcons.search(query: 'saude');
      expect(healthAccented.any((e) => e.key == 'medical_services'), isTrue);
      expect(healthUnaccented.length, equals(healthAccented.length));

      final cardResults = AppIcons.search(query: 'cartão');
      expect(cardResults.any((e) => e.key == 'credit_card'), isTrue);

      final marketResults = AppIcons.search(query: 'mercado');
      expect(marketResults.any((e) => e.key == 'shopping_cart'), isTrue);

      final travelResults = AppIcons.search(query: 'viagem');
      expect(travelResults.any((e) => e.key == 'flight'), isTrue);

      final prefixResults = AppIcons.search(query: 'exerc');
      expect(prefixResults.any((e) => e.key == 'fitness_center'), isTrue);

      expect(AppIcons.search(query: 'zzzz_no_match_999'), isEmpty);
    });
  });
}
