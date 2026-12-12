import 'dart:developer';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/historico_controller.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/tarefas_habitos_controller.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/models/categorias_tarefas_habitos_model.dart';
import 'package:ppvdigital/models/historico_item_model.dart';
import 'package:ppvdigital/models/tarefas_habitos_model.dart';
import 'package:ppvdigital/repositories/tarefa_habito_repository.dart';

class AppwriteTarefaHabitoRepository implements TarefaHabitoRepository {
  AppwriteTarefaHabitoRepository(this.databases);
  final Databases databases;

  @override
  Future<List<TarefaHabitoModel>> getTarefasEHabitos({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final List<String> queries = [
      Query.select([
        'nome',
        'tipo',
        'usuario',
        'concluida',
        'arquivado',
        'agendamento',
        'duration',
        'tarefasHabitosQtds.*',
        'tarefasHabitosQtds.categoriasTarefasHabitos.*',
      ]),
      Query.equal('usuario', usuarioId),
      Query.limit(5000),
    ];
    if (lastSyncedAt != null) {
      queries.add(Query.greaterThan(r'$updatedAt', lastSyncedAt.toIso8601String()));
    }
    final RowList tarefasHabitosDocs = await tablesDB.listRows(
      databaseId: Core.databaseId,
      tableId: Core.tableTarefasEHabitos,
      queries: queries,
    );
    return await tarefasHabitosDocs.rows.toTarefaHabitoModelList(
      databases,
      usuarioId,
    );
  }

  @override
  Future<Set<String>> getActiveTarefaHabitoIds({
    required String usuarioId,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final queries = [
      Query.equal('usuario', usuarioId),
      Query.select([r'$id']),
      Query.limit(5000),
    ];
    final res = await tablesDB.listRows(
      databaseId: Core.databaseId,
      tableId: Core.tableTarefasEHabitos,
      queries: queries,
    );
    return res.rows.map((r) => r.$id).toSet();
  }

  @override
  Future<List<HistoricoItemModel>> getHistorico({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final List<String> queries = [
      Query.equal('usuario', usuarioId),
      Query.orderDesc(r'$createdAt'),
      Query.limit(5000),
    ];
    if (lastSyncedAt != null) {
      queries.add(Query.greaterThan(r'$updatedAt', lastSyncedAt.toIso8601String()));
    }
    final RowList res = await tablesDB.listRows(
      databaseId: Core.databaseId,
      tableId: Core.tableHistoricoTarefasHabitos,
      queries: queries,
    );
    return res.rows.toHistoricoModelList();
  }

  @override
  Future<Set<String>> getActiveHistoricoIds({
    required String usuarioId,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final queries = [
      Query.equal('usuario', usuarioId),
      Query.select([r'$id']),
      Query.limit(5000),
    ];
    final res = await tablesDB.listRows(
      databaseId: Core.databaseId,
      tableId: Core.tableHistoricoTarefasHabitos,
      queries: queries,
    );
    return res.rows.map((r) => r.$id).toSet();
  }

  @override
  Future<void> recordHistorico({
    String? id,
    required String foundId,
    required String usuarioId,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.createRow(
      databaseId: Core.databaseId,
      tableId: Core.tableHistoricoTarefasHabitos,
      rowId: id ?? ID.unique(),
      data: {'tarefasEHabitos': foundId, 'usuario': usuarioId},
    );
  }

  @override
  Future<void> updateConcluida({
    required String documentId,
    required bool concluida,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.updateRow(
      databaseId: Core.databaseId,
      tableId: Core.tableTarefasEHabitos,
      rowId: documentId,
      data: {'concluida': concluida},
    );
  }

  @override
  Future<bool> createTarefaHabito({
    String? id,
    required String nome,
    required String tipo,
    required List<Map<String, dynamic>> metas,
    DateTime? agendamento,
    int? duration,
    bool arquivado = false,
    required String usuarioId,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    const String qtdCollectionId = Core.tableTarefasHabitosQtds;

    final List<String> qtdRowIds = [];

    for (final meta in metas) {
      final String? metaId = meta['id'] as String?;
      final Map<String, dynamic> qtdData = {
        'metaVezes': meta['metaVezes'],
        'usuario': usuarioId,
        'valor': meta['valor'],
        'reiniciaEmQtd': meta['reiniciaEmQtd'],
        'reiniciaEmTipo': meta['reiniciaEmTipo'],
      };
      final dynamic catId = meta['categoriaId'];
      if (catId != null && catId is String && catId.isNotEmpty) {
        qtdData['categoriasTarefasHabitos'] = catId;
      }

      final Row qtdRow = await tablesDB.createRow(
        databaseId: Core.databaseId,
        tableId: qtdCollectionId,
        rowId: (metaId != null && metaId.isNotEmpty) ? metaId : ID.unique(),
        data: qtdData,
      );
      qtdRowIds.add(qtdRow.$id);
    }

    await tablesDB.createRow(
      databaseId: Core.databaseId,
      tableId: Core.tableTarefasEHabitos,
      rowId: id ?? ID.unique(),
      data: {
        'nome': nome,
        'tipo': tipo,
        'usuario': usuarioId,
        'concluida': false,
        'arquivado': arquivado,
        'agendamento': agendamento?.toUtc().toIso8601String(),
        'tarefasHabitosQtds': qtdRowIds,
        'duration': (duration != null && duration <= 0) ? null : duration,
      },
    );

    return true;
  }

  @override
  Future<bool> updateTarefaHabito({
    required String id,
    required String nome,
    required String tipo,
    required List<Map<String, dynamic>> metas,
    required List<String> allExistingQtdRowIds,
    DateTime? agendamento,
    int? duration,
    bool? arquivado,
    required String usuarioId,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    const String qtdCollectionId = Core.tableTarefasHabitosQtds;

    final List<String> savedQtdRowIds = [];
    final List<String> finalQtdRowIds = [];

    for (final meta in metas) {
      final String? metaId = meta['id'] as String?;
      final Map<String, dynamic> qtdData = {
        'metaVezes': meta['metaVezes'],
        'usuario': usuarioId,
        'valor': meta['valor'],
        'reiniciaEmQtd': meta['reiniciaEmQtd'],
        'reiniciaEmTipo': meta['reiniciaEmTipo'],
      };
      final dynamic catId = meta['categoriaId'];
      if (catId != null && catId is String && catId.isNotEmpty) {
        qtdData['categoriasTarefasHabitos'] = catId;
      }

      if (metaId == null || metaId.isEmpty) {
        final Row qtdRow = await tablesDB.createRow(
          databaseId: Core.databaseId,
          tableId: qtdCollectionId,
          rowId: ID.unique(),
          data: qtdData,
        );
        savedQtdRowIds.add(qtdRow.$id);
        finalQtdRowIds.add(qtdRow.$id);
      } else {
        await tablesDB.updateRow(
          databaseId: Core.databaseId,
          tableId: qtdCollectionId,
          rowId: metaId,
          data: qtdData,
        );
        savedQtdRowIds.add(metaId);
        finalQtdRowIds.add(metaId);
      }
    }

    final updateData = <String, dynamic>{
      'nome': nome,
      'tipo': tipo,
      'usuario': usuarioId,
      'agendamento': agendamento?.toUtc().toIso8601String(),
      'tarefasHabitosQtds': finalQtdRowIds,
      'duration': (duration != null && duration <= 0) ? null : duration,
    };
    if (arquivado != null) {
      updateData['arquivado'] = arquivado;
    }

    await tablesDB.updateRow(
      databaseId: Core.databaseId,
      tableId: Core.tableTarefasEHabitos,
      rowId: id,
      data: updateData,
    );

    for (final existingId in allExistingQtdRowIds) {
      if (!savedQtdRowIds.contains(existingId)) {
        try {
          await tablesDB.deleteRow(
            databaseId: Core.databaseId,
            tableId: qtdCollectionId,
            rowId: existingId,
          );
        } catch (e) {
          log('Error deleting obsolete meta row $existingId: $e');
        }
      }
    }

    return true;
  }

  @override
  Future<bool> deleteTarefaHabito({
    required String id,
    required List<String> qtdRowIds,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    const String qtdCollectionId = Core.tableTarefasHabitosQtds;

    for (final qtdRowId in qtdRowIds) {
      try {
        await tablesDB.deleteRow(
          databaseId: Core.databaseId,
          tableId: qtdCollectionId,
          rowId: qtdRowId,
        );
      } catch (e) {
        log('Error deleting meta row $qtdRowId: $e');
      }
    }

    await tablesDB.deleteRow(
      databaseId: Core.databaseId,
      tableId: Core.tableTarefasEHabitos,
      rowId: id,
    );

    return true;
  }

  @override
  Future<bool> deleteHistoricoItem({required String id}) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.deleteRow(
      databaseId: Core.databaseId,
      tableId: Core.tableHistoricoTarefasHabitos,
      rowId: id,
    );
    return true;
  }

  @override
  Future<bool> updateHistoricoItemDate({
    required String id,
    required DateTime newDate,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.updateRow(
      databaseId: Core.databaseId,
      tableId: Core.tableHistoricoTarefasHabitos,
      rowId: id,
      data: {'dataCriacao': newDate.toUtc().toIso8601String()},
    );
    return true;
  }

  @override
  Stream<List<TarefaHabitoModel>> watchTarefasEHabitos({
    required String usuarioId,
  }) {
    return const Stream.empty();
  }

  @override
  Stream<List<HistoricoItemModel>> watchHistorico({
    required String usuarioId,
  }) {
    return const Stream.empty();
  }

  @override
  Future<void> updateCategoryInMetas(CategoriasTarefasHabitosModel updatedCategory) async {}

  @override
  Future<void> removeCategoryFromMetas(String categoryId) async {}
}
