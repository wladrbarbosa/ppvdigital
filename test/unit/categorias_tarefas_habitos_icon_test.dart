import 'package:appwrite/models.dart' as appwrite_models;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Color;
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/categorias_controller.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/tarefas_habitos_controller.dart';
import 'package:ppvdigital/models/categorias_tarefas_habitos_model.dart';

void main() {
  group('CategoriasTarefasHabitosModel icone support', () {
    test('serializes, deserializes, copies, and compares icone correctly', () {
      final model = CategoriasTarefasHabitosModel(
        id: 'cat_1',
        nome: 'Saúde',
        pai: 'Vida',
        cor: const Color(0xFF7CB9A8),
        icone: 'fitness_center_rounded',
        usuario: 'user_1',
      );

      final map = model.toMap();
      expect(map['icone'], equals('fitness_center_rounded'));

      final fromMap = CategoriasTarefasHabitosModel.fromMap(map);
      expect(fromMap, equals(model));
      expect(fromMap.hashCode, equals(model.hashCode));
      expect(fromMap.toString(), contains('icone: fitness_center_rounded'));

      final fromJson = CategoriasTarefasHabitosModel.fromJson(model.toJson());
      expect(fromJson, equals(model));

      final updated = model.copyWith(icone: 'water_drop_outlined');
      expect(updated.icone, equals('water_drop_outlined'));
      expect(updated == model, isFalse);

      final cleared = updated.copyWith(clearIcone: true);
      expect(cleared.icone, isNull);
    });

    test('toCategoriasModelList and toCategoriasTarefasHabitosModelList preserve icone', () {
      final row = appwrite_models.Row(
        $id: 'cat_row_1',
        $sequence: '1',
        $createdAt: '2026-01-01T00:00:00Z',
        $updatedAt: '2026-01-01T00:00:00Z',
        $permissions: const <String>[],
        $databaseId: 'db',
        $tableId: 'tbl',
        data: <String, dynamic>{
          'nome': 'Leitura',
          'pai': 'Estudos',
          'cor': 'ff7cb9a8',
          'icone': 'menu_book_rounded',
          'usuario': 'u1',
        },
      );

      final list = <appwrite_models.Row>[row].toCategoriasModelList();
      expect(list.length, equals(1));
      expect(list.first.icone, equals('menu_book_rounded'));
      expect(list.first.pai, equals('Estudos'));

      final parsed =
          TarefasHabitosTransformDocumentList.toCategoriasTarefasHabitosModelList(
            <String, dynamic>{
              r'$id': 'cat_row_1',
              'nome': 'Leitura',
              'pai': 'Estudos',
              'cor': 'ff7cb9a8',
              'icone': 'menu_book_rounded',
              'usuario': 'u1',
            },
          );
      expect(parsed?.icone, equals('menu_book_rounded'));
      expect(parsed?.pai, equals('Estudos'));
      expect(
        TarefasHabitosTransformDocumentList.toCategoriasTarefasHabitosModelList(
          null,
        ),
        isNull,
      );
    });
  });
}
