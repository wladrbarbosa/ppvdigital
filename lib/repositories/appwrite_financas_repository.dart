import 'dart:developer';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/categoria_transacao_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/contato_model.dart';
import 'package:ppvdigital/models/divisao_transacao_model.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/repositories/financas_repository.dart';

class AppwriteFinancasRepository implements FinancasRepository {
  AppwriteFinancasRepository(this.databases);
  final Databases databases;

  @override
  Future<List<ContatoModel>> getContatos({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final queries = [Query.equal('ownerId', usuarioId), Query.limit(5000)];
    if (lastSyncedAt != null) {
      queries.add(Query.greaterThan(r'$updatedAt', lastSyncedAt.toIso8601String()));
    }
    final contatosDocs = await tablesDB.listRows(
      databaseId: Core.databaseId,
      tableId: Core.tableContatos,
      queries: queries,
    );
    return contatosDocs.rows.map((d) {
      final map = Map<String, dynamic>.from(d.data);
      map['\$id'] = d.$id;
      return ContatoModel.fromMap(map);
    }).toList();
  }

  @override
  Future<ContatoModel> createContato({
    required String ownerId,
    required String nome,
    String? email,
    String? userId,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final Row newContactRow = await tablesDB.createRow(
      databaseId: Core.databaseId,
      tableId: Core.tableContatos,
      rowId: ID.unique(),
      data: {
        'ownerId': ownerId,
        'nome': nome,
        'email': email,
        'userId': userId,
      },
    );
    final map = Map<String, dynamic>.from(newContactRow.data);
    map['\$id'] = newContactRow.$id;
    return ContatoModel.fromMap(map);
  }

  @override
  Future<List<ContaModel>> getContas({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final queries = [Query.equal('userId', usuarioId), Query.limit(5000)];
    if (lastSyncedAt != null) {
      queries.add(Query.greaterThan(r'$updatedAt', lastSyncedAt.toIso8601String()));
    }
    final accountsDocs = await tablesDB.listRows(
      databaseId: Core.databaseId,
      tableId: Core.tableContas,
      queries: queries,
    );
    return accountsDocs.rows.map((d) {
      final map = Map<String, dynamic>.from(d.data);
      map['\$id'] = d.$id;
      return ContaModel.fromMap(map);
    }).toList();
  }

  @override
  Future<bool> createConta({
    required String name,
    required double saldoInicial,
    required String usuarioId,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.createRow(
      databaseId: Core.databaseId,
      tableId: Core.tableContas,
      rowId: ID.unique(),
      data: {'name': name, 'userId': usuarioId, 'saldoAtual': saldoInicial},
    );
    return true;
  }

  @override
  Future<bool> updateConta({
    required String id,
    required String name,
    required double saldoAtual,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.updateRow(
      databaseId: Core.databaseId,
      tableId: Core.tableContas,
      rowId: id,
      data: {'name': name, 'saldoAtual': saldoAtual},
    );
    return true;
  }

  @override
  Future<bool> deleteConta({required String id}) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.deleteRow(
      databaseId: Core.databaseId,
      tableId: Core.tableContas,
      rowId: id,
    );
    return true;
  }

  @override
  Future<List<CartaoCreditoModel>> getCartoes({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final queries = [Query.equal('userId', usuarioId), Query.limit(5000)];
    if (lastSyncedAt != null) {
      queries.add(
        Query.greaterThan(r'$updatedAt', lastSyncedAt.toIso8601String()),
      );
    }
    final docs = await tablesDB.listRows(
      databaseId: Core.databaseId,
      tableId: Core.tableCartoesCredito,
      queries: queries,
    );
    return docs.rows.map((d) {
      final map = Map<String, dynamic>.from(d.data);
      map[r'$id'] = d.$id;
      return CartaoCreditoModel.fromMap(map);
    }).toList();
  }

  @override
  Future<CartaoCreditoModel?> createCartao({
    required CartaoCreditoModel cartao,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final row = await tablesDB.createRow(
      databaseId: Core.databaseId,
      tableId: Core.tableCartoesCredito,
      rowId: cartao.id.isNotEmpty ? cartao.id : ID.unique(),
      data: cartao.toMap(),
    );
    final map = Map<String, dynamic>.from(row.data);
    map[r'$id'] = row.$id;
    return CartaoCreditoModel.fromMap(map);
  }

  @override
  Future<bool> updateCartao({required CartaoCreditoModel cartao}) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.updateRow(
      databaseId: Core.databaseId,
      tableId: Core.tableCartoesCredito,
      rowId: cartao.id,
      data: cartao.toMap(),
    );
    return true;
  }

  @override
  Future<bool> deleteCartao({required String id}) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.deleteRow(
      databaseId: Core.databaseId,
      tableId: Core.tableCartoesCredito,
      rowId: id,
    );
    return true;
  }

  @override
  Future<List<FaturaModel>> getFaturas({
    required String usuarioId,
    String? cartaoId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final queries = [
      Query.equal('userId', usuarioId),
      Query.limit(5000),
      Query.select([
        'userId',
        'ano',
        'mes',
        'dataFechamento',
        'dataVencimento',
        'status',
        'valorTotal',
        'valorPago',
        'cartaoCredito.*',
      ]),
    ];
    if (cartaoId != null && cartaoId.isNotEmpty) {
      queries.add(Query.equal('cartaoCredito', cartaoId));
    }
    if (lastSyncedAt != null) {
      queries.add(
        Query.greaterThan(r'$updatedAt', lastSyncedAt.toIso8601String()),
      );
    }
    final docs = await tablesDB.listRows(
      databaseId: Core.databaseId,
      tableId: Core.tableFaturas,
      queries: queries,
    );
    return docs.rows.map((d) {
      final map = Map<String, dynamic>.from(d.data);
      map[r'$id'] = d.$id;
      final parsed = FaturaModel.fromMap(map);
      if (parsed.cartaoId.isEmpty && cartaoId != null && cartaoId.isNotEmpty) {
        return parsed.copyWith(cartaoId: cartaoId);
      }
      return parsed;
    }).toList();
  }

  @override
  Future<FaturaModel?> createFatura({required FaturaModel fatura}) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final row = await tablesDB.createRow(
      databaseId: Core.databaseId,
      tableId: Core.tableFaturas,
      rowId: fatura.id.isNotEmpty ? fatura.id : ID.unique(),
      data: fatura.toMap(),
    );
    final map = Map<String, dynamic>.from(row.data);
    map[r'$id'] = row.$id;
    final parsed = FaturaModel.fromMap(map);
    return parsed.cartaoId.isNotEmpty
        ? parsed
        : parsed.copyWith(cartaoId: fatura.cartaoId);
  }

  @override
  Future<bool> updateFatura({required FaturaModel fatura}) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final data = fatura.toMap();
    if (fatura.cartaoId.isEmpty) {
      data.remove('cartaoCredito');
    }
    await tablesDB.updateRow(
      databaseId: Core.databaseId,
      tableId: Core.tableFaturas,
      rowId: fatura.id,
      data: data,
    );
    return true;
  }

  @override
  Future<bool> deleteFatura({required String id}) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.deleteRow(
      databaseId: Core.databaseId,
      tableId: Core.tableFaturas,
      rowId: id,
    );
    return true;
  }

  @override
  Future<List<CategoriaTransacaoModel>> getCategorias({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final queries = [Query.equal('userId', usuarioId), Query.limit(5000)];
    if (lastSyncedAt != null) {
      queries.add(Query.greaterThan(r'$updatedAt', lastSyncedAt.toIso8601String()));
    }
    final catDocs = await tablesDB.listRows(
      databaseId: Core.databaseId,
      tableId: Core.tableCategoriasTransacoes,
      queries: queries,
    );
    return catDocs.rows.map((d) {
      final map = Map<String, dynamic>.from(d.data);
      map['\$id'] = d.$id;
      return CategoriaTransacaoModel.fromMap(map);
    }).toList();
  }

  @override
  Future<bool> createCategoria({
    required String name,
    String? icone,
    required String hexColor,
    required String usuarioId,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.createRow(
      databaseId: Core.databaseId,
      tableId: Core.tableCategoriasTransacoes,
      rowId: ID.unique(),
      data: {
        'userId': usuarioId,
        'name': name,
        'icone': icone,
        'cor': hexColor,
      },
    );
    return true;
  }

  @override
  Future<bool> updateCategoria({
    required String id,
    required String name,
    String? icone,
    required String hexColor,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.updateRow(
      databaseId: Core.databaseId,
      tableId: Core.tableCategoriasTransacoes,
      rowId: id,
      data: {'name': name, 'icone': icone, 'cor': hexColor},
    );
    return true;
  }

  @override
  Future<bool> deleteCategoria({required String id}) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.deleteRow(
      databaseId: Core.databaseId,
      tableId: Core.tableCategoriasTransacoes,
      rowId: id,
    );
    return true;
  }

  Future<void> _collectTransacoesByFieldChunks({
    required TablesDB tablesDB,
    required String fieldName,
    required List<String> ids,
    required List<String> baseQueries,
    required Map<String, TransacaoModel> targetById,
  }) async {
    for (int k = 0; k < ids.length; k += 100) {
      final chunk = ids.sublist(
        k,
        k + 100 > ids.length ? ids.length : k + 100,
      );
      final docs = await tablesDB.listRows(
        databaseId: Core.databaseId,
        tableId: Core.tableTransacoes,
        queries: [Query.equal(fieldName, chunk), ...baseQueries],
      );
      for (final doc in docs.rows) {
        if (targetById.containsKey(doc.$id)) continue;
        final map = Map<String, dynamic>.from(doc.data);
        map[r'$id'] = doc.$id;
        targetById[doc.$id] = TransacaoModel.fromMap(map);
      }
    }
  }

  Future<void> _collectTransacaoIdsByFieldChunks({
    required TablesDB tablesDB,
    required String fieldName,
    required List<String> ids,
    required List<String> baseQueries,
    required Set<String> targetIds,
  }) async {
    for (int k = 0; k < ids.length; k += 100) {
      final chunk = ids.sublist(
        k,
        k + 100 > ids.length ? ids.length : k + 100,
      );
      final docs = await tablesDB.listRows(
        databaseId: Core.databaseId,
        tableId: Core.tableTransacoes,
        queries: [Query.equal(fieldName, chunk), ...baseQueries],
      );
      for (final doc in docs.rows) {
        targetIds.add(doc.$id);
      }
    }
  }

  @override
  Future<List<TransacaoModel>> getTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    if (contaIds.isEmpty && cartaoIds.isEmpty) {
      return [];
    }

    final TablesDB tablesDB = TablesDB(databases.client);
    final Map<String, TransacaoModel> loadedById = {};

    final List<String> selectFields = [
      'descricao',
      'valor',
      'tipo',
      'dataCompetencia',
      'dataCompra',
      'consolidada',
      'conta.*',
      'contaDestino.*',
      'cartaoCredito.*',
      'fatura.*',
      'categoria.*',
      'recorrencia.*',
      'devedorContato.*',
      'credorContato.*',
    ];

    final List<String> baseQueries = [
      Query.select(selectFields),
      Query.limit(5000),
    ];

    if (targetMonth != null) {
      final firstDayOfMonth = DateTime(targetMonth.year, targetMonth.month);
      final lastDayOfMonth = DateTime(
        targetMonth.year,
        targetMonth.month + 1,
      ).subtract(const Duration(milliseconds: 1));
      baseQueries.add(
        Query.greaterThanEqual(
          'dataCompetencia',
          firstDayOfMonth.toIso8601String(),
        ),
      );
      baseQueries.add(
        Query.lessThanEqual(
          'dataCompetencia',
          lastDayOfMonth.toIso8601String(),
        ),
      );
    } else if (beforeDate != null) {
      baseQueries.add(
        Query.lessThan('dataCompetencia', beforeDate.toIso8601String()),
      );
    }

    if (lastSyncedAt != null) {
      baseQueries.add(
        Query.greaterThan(r'$updatedAt', lastSyncedAt.toIso8601String()),
      );
    }

    if (contaIds.isNotEmpty) {
      await _collectTransacoesByFieldChunks(
        tablesDB: tablesDB,
        fieldName: 'conta',
        ids: contaIds,
        baseQueries: baseQueries,
        targetById: loadedById,
      );
      await _collectTransacoesByFieldChunks(
        tablesDB: tablesDB,
        fieldName: 'contaDestino',
        ids: contaIds,
        baseQueries: baseQueries,
        targetById: loadedById,
      );
    }

    if (cartaoIds.isNotEmpty) {
      await _collectTransacoesByFieldChunks(
        tablesDB: tablesDB,
        fieldName: 'cartaoCredito',
        ids: cartaoIds,
        baseQueries: baseQueries,
        targetById: loadedById,
      );
    }

    return loadedById.values.toList();
  }

  @override
  Future<Set<String>> getActiveTransacaoIdsInMonth({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
  }) async {
    if (contaIds.isEmpty && cartaoIds.isEmpty) return {};
    final TablesDB tablesDB = TablesDB(databases.client);

    final List<String> baseQueries = [
      Query.select([r'$id']),
      Query.limit(5000),
    ];

    if (targetMonth != null) {
      final firstDayOfMonth = DateTime(targetMonth.year, targetMonth.month);
      final lastDayOfMonth = DateTime(
        targetMonth.year,
        targetMonth.month + 1,
      ).subtract(const Duration(milliseconds: 1));
      baseQueries.addAll([
        Query.greaterThanEqual(
          'dataCompetencia',
          firstDayOfMonth.toIso8601String(),
        ),
        Query.lessThanEqual(
          'dataCompetencia',
          lastDayOfMonth.toIso8601String(),
        ),
      ]);
    } else if (beforeDate != null) {
      baseQueries.add(
        Query.lessThan('dataCompetencia', beforeDate.toIso8601String()),
      );
    }

    final Set<String> ids = {};
    if (contaIds.isNotEmpty) {
      await _collectTransacaoIdsByFieldChunks(
        tablesDB: tablesDB,
        fieldName: 'conta',
        ids: contaIds,
        baseQueries: baseQueries,
        targetIds: ids,
      );
      await _collectTransacaoIdsByFieldChunks(
        tablesDB: tablesDB,
        fieldName: 'contaDestino',
        ids: contaIds,
        baseQueries: baseQueries,
        targetIds: ids,
      );
    }
    if (cartaoIds.isNotEmpty) {
      await _collectTransacaoIdsByFieldChunks(
        tablesDB: tablesDB,
        fieldName: 'cartaoCredito',
        ids: cartaoIds,
        baseQueries: baseQueries,
        targetIds: ids,
      );
    }
    return ids;
  }

  @override
  Future<List<TransacaoModel>> getRecurrenceSeries({
    required String recurrenceId,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final recTransDocs = await tablesDB.listRows(
      databaseId: Core.databaseId,
      tableId: Core.tableTransacoes,
      queries: [
        Query.equal('recorrencia', [recurrenceId]),
        Query.select([
          'descricao',
          'valor',
          'tipo',
          'dataCompetencia',
          'dataCompra',
          'consolidada',
          'conta.*',
          'contaDestino.*',
          'cartaoCredito.*',
          'fatura.*',
          'categoria.*',
          'recorrencia.*',
          'devedorContato.*',
          'credorContato.*',
        ]),
        Query.limit(5000),
      ],
    );

    final List<TransacaoModel> allRecTrans = [];
    for (final doc in recTransDocs.rows) {
      final map = Map<String, dynamic>.from(doc.data);
      map['\$id'] = doc.$id;
      allRecTrans.add(TransacaoModel.fromMap(map));
    }

    final List<String> recTransIds = allRecTrans.map((t) => t.id).toList();
    if (recTransIds.isNotEmpty) {
      final List<DivisaoTransacaoModel> allRecDivs = [];
      for (int k = 0; k < recTransIds.length; k += 100) {
        final chunkIds = recTransIds.sublist(
          k,
          k + 100 > recTransIds.length ? recTransIds.length : k + 100,
        );
        final divsDocs = await tablesDB.listRows(
          databaseId: Core.databaseId,
          tableId: Core.tableDivisaoTransacoes,
          queries: [Query.equal('transacao', chunkIds), Query.limit(5000)],
        );
        for (final d in divsDocs.rows) {
          final map = Map<String, dynamic>.from(d.data);
          map['\$id'] = d.$id;
          allRecDivs.add(DivisaoTransacaoModel.fromMap(map));
        }
      }

      for (int i = 0; i < allRecTrans.length; i++) {
        final t = allRecTrans[i];
        final divsForT = allRecDivs
            .where((d) => d.transacaoId == t.id)
            .toList();
        allRecTrans[i] = t.copyWith(divisoes: divsForT);
      }
    }

    return allRecTrans;
  }

  @override
  Future<List<DivisaoTransacaoModel>> getDivisoes({
    required List<String> contatoResponsavelIds,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final List<DivisaoTransacaoModel> allDivs = [];

    for (int k = 0; k < contatoResponsavelIds.length; k += 100) {
      final chunkIds = contatoResponsavelIds.sublist(
        k,
        k + 100 > contatoResponsavelIds.length
            ? contatoResponsavelIds.length
            : k + 100,
      );
      final queries = [
        Query.equal('contatoResponsavel', chunkIds),
        Query.select(['transacao', 'contatoResponsavel', 'peso']),
        Query.limit(5000),
      ];
      if (lastSyncedAt != null) {
        queries.add(Query.greaterThan(r'$updatedAt', lastSyncedAt.toIso8601String()));
      }
      final divsDocs = await tablesDB.listRows(
        databaseId: Core.databaseId,
        tableId: Core.tableDivisaoTransacoes,
        queries: queries,
      );
      for (final doc in divsDocs.rows) {
        final map = Map<String, dynamic>.from(doc.data);
        map['\$id'] = doc.$id;
        allDivs.add(DivisaoTransacaoModel.fromMap(map));
      }
    }
    return allDivs;
  }

  @override
  Future<String> createRecorrenciaRow({
    required String tipoRecorrencia,
    required int frequencia,
    int? totalParcelas,
    int? parcelaInicio,
    DateTime? fimRecorrencia,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final Row recRow = await tablesDB.createRow(
      databaseId: Core.databaseId,
      tableId: Core.tableTransacaoRecorrencias,
      rowId: ID.unique(),
      data: {
        'tipoRecorrencia': tipoRecorrencia,
        'frequencia': frequencia,
        'totalParcelas': totalParcelas,
        'parcelaInicio': parcelaInicio,
        'fimRecorrencia': fimRecorrencia?.toIso8601String(),
      },
    );
    return recRow.$id;
  }

  @override
  Future<void> updateAccountBalance({
    required String contaId,
    required double newSaldo,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.updateRow(
      databaseId: Core.databaseId,
      tableId: Core.tableContas,
      rowId: contaId,
      data: {'saldoAtual': newSaldo},
    );
  }

  @override
  Future<void> deleteRow({
    required String tableId,
    required String rowId,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.deleteRow(
      databaseId: Core.databaseId,
      tableId: tableId,
      rowId: rowId,
    );
  }

  @override
  Future<void> updateRow({
    required String tableId,
    required String rowId,
    required Map<String, dynamic> data,
  }) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    await tablesDB.updateRow(
      databaseId: Core.databaseId,
      tableId: tableId,
      rowId: rowId,
      data: data,
    );
  }

  @override
  Future<void> executeBatchOperations(
    List<Map<String, dynamic>> operations,
  ) async {
    final TablesDB tablesDB = TablesDB(databases.client);
    final List<Map<String, dynamic>> cleanedOperations = operations
        .where((op) => ((op['rowId'] as String?) ?? '').isNotEmpty)
        .map((op) {
      final cleanedOp = Map<String, dynamic>.from(op);
      final action = cleanedOp['action'] as String?;
      if (cleanedOp['data'] is Map<String, dynamic>) {
        final dataMap = Map<String, dynamic>.from(
          cleanedOp['data'] as Map<String, dynamic>,
        );
        // Only strip nulls on create to prevent 400s; on update, null is required to disassociate relationships/attributes.
        if (action == 'create') {
          dataMap.removeWhere((key, value) => value == null);
        }
        cleanedOp['data'] = dataMap;
      }
      return cleanedOp;
    }).toList();

    if (cleanedOperations.isEmpty) return;

    try {
      for (int j = 0; j < cleanedOperations.length; j += 100) {
        final chunk = cleanedOperations.sublist(
          j,
          j + 100 > cleanedOperations.length
              ? cleanedOperations.length
              : j + 100,
        );
        final String txId = (await tablesDB.createTransaction()).$id;
        await tablesDB.createOperations(
          transactionId: txId,
          operations: chunk,
        );
        await tablesDB.updateTransaction(transactionId: txId, commit: true);
      }
    } catch (e) {
      log(
        'Appwrite transaction failed: $e. Falling back to individual operations...',
      );
      Object? firstError;
      for (final op in cleanedOperations) {
        final action = op['action'] as String;
        final tableId = op['tableId'] as String;
        final rowId = op['rowId'] as String;
        final data = op['data'] as Map<String, dynamic>?;
        try {
          if (action == 'update' && data != null) {
            await tablesDB.updateRow(
              databaseId: Core.databaseId,
              tableId: tableId,
              rowId: rowId,
              data: data,
            );
          } else if (action == 'create' && data != null) {
            await tablesDB.createRow(
              databaseId: Core.databaseId,
              tableId: tableId,
              rowId: rowId,
              data: data,
            );
          } else if (action == 'delete') {
            await tablesDB.deleteRow(
              databaseId: Core.databaseId,
              tableId: tableId,
              rowId: rowId,
            );
          }
        } catch (opError) {
          if (opError is AppwriteException) {
            if (action == 'delete' && opError.code == 404) {
              continue;
            }
            if (action == 'create' && opError.code == 409) {
              continue;
            }
          }
          log('Fallback operation failed for row ${op['rowId']}: $opError');
          firstError ??= opError;
        }
      }
      if (firstError != null) {
        throw firstError;
      }
    }
  }

  @override
  Stream<List<ContatoModel>> watchContatos({required String usuarioId}) {
    return const Stream.empty();
  }

  @override
  Stream<List<ContaModel>> watchContas({required String usuarioId}) {
    return const Stream.empty();
  }

  @override
  Stream<List<CartaoCreditoModel>> watchCartoes({required String usuarioId}) {
    return const Stream.empty();
  }

  @override
  Stream<List<FaturaModel>> watchFaturas({
    required String usuarioId,
    String? cartaoId,
  }) {
    return const Stream.empty();
  }

  @override
  Stream<List<CategoriaTransacaoModel>> watchCategorias({
    required String usuarioId,
  }) {
    return const Stream.empty();
  }

  @override
  Stream<List<TransacaoModel>> watchTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
  }) {
    return const Stream.empty();
  }

  @override
  Future<void> saveSetting(String key, String value) async {}

  @override
  Future<String?> getSetting(String key) async => null;
}
