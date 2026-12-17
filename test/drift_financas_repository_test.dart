import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/local/app_database.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/models/transacao_recorrencia_model.dart';
import 'package:ppvdigital/repositories/drift_financas_repository.dart';
import 'package:ppvdigital/repositories/financas_repository.dart';

class MockRemoteFinancasRepository implements FinancasRepository {
  List<TransacaoModel> transacoes = [];
  List<CartaoCreditoModel> cartoes = [];
  List<FaturaModel> faturas = [];

  @override
  Future<List<CartaoCreditoModel>> getCartoes({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => cartoes;

  @override
  Future<CartaoCreditoModel?> createCartao({
    required CartaoCreditoModel cartao,
  }) async {
    final created = cartao.copyWith(
      id: cartao.id.isNotEmpty ? cartao.id : 'card_${cartoes.length + 1}',
    );
    cartoes.add(created);
    return created;
  }

  @override
  Future<bool> updateCartao({required CartaoCreditoModel cartao}) async {
    final idx = cartoes.indexWhere((c) => c.id == cartao.id);
    if (idx != -1) cartoes[idx] = cartao;
    return true;
  }

  @override
  Future<bool> deleteCartao({required String id}) async {
    cartoes.removeWhere((c) => c.id == id);
    return true;
  }

  @override
  Future<List<FaturaModel>> getFaturas({
    required String usuarioId,
    String? cartaoId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    if (cartaoId != null && cartaoId.isNotEmpty) {
      return faturas.where((f) => f.cartaoId == cartaoId).toList();
    }
    return faturas;
  }

  @override
  Future<FaturaModel?> createFatura({required FaturaModel fatura}) async {
    final created = fatura.copyWith(
      id: fatura.id.isNotEmpty ? fatura.id : 'fat_${faturas.length + 1}',
    );
    faturas.add(created);
    return created;
  }

  @override
  Future<bool> updateFatura({required FaturaModel fatura}) async {
    final idx = faturas.indexWhere((f) => f.id == fatura.id);
    if (idx != -1) faturas[idx] = fatura;
    return true;
  }

  @override
  Future<bool> deleteFatura({required String id}) async {
    faturas.removeWhere((f) => f.id == id);
    return true;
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
    return transacoes;
  }

  @override
  Future<Set<String>> getActiveTransacaoIdsInMonth({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
  }) async {
    return transacoes.map((t) => t.id).toSet();
  }

  @override
  Future<List<TransacaoModel>> getRecurrenceSeries({
    required String recurrenceId,
  }) async {
    return transacoes.where((t) => t.recorrencia?.id == recurrenceId).toList();
  }

  @override
  Future<String> createRecorrenciaRow({
    required String tipoRecorrencia,
    required int frequencia,
    int? totalParcelas,
    int? parcelaInicio,
    DateTime? fimRecorrencia,
  }) async {
    return 'new_rec_id';
  }

  @override
  Future<void> executeBatchOperations(
    List<Map<String, dynamic>> operations,
  ) async {
    for (final op in operations) {
      final action = op['action'] as String;
      final rowId = op['rowId'] as String;
      final data = op['data'] as Map<String, dynamic>?;

      if (action == 'update' && data != null) {
        final index = transacoes.indexWhere((t) => t.id == rowId);
        if (index != -1) {
          final t = transacoes[index];
          DateTime? nextDate = t.dataCompetencia;
          if (data.containsKey('dataCompetencia')) {
            nextDate = DateTime.parse(data['dataCompetencia'] as String);
          }
          transacoes[index] = t.copyWith(
            descricao: data['descricao'] as String? ?? t.descricao,
            valor: (data['valor'] as num?)?.toDouble() ?? t.valor,
            tipo: data['tipo'] as String? ?? t.tipo,
            dataCompetencia: nextDate,
            consolidada: data.containsKey('consolidada')
                ? data['consolidada'] as bool
                : t.consolidada,
          );
        }
      }
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase database;
  late MockRemoteFinancasRepository remoteRepository;
  late DriftFinancasRepository driftRepository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    remoteRepository = MockRemoteFinancasRepository();
    driftRepository = DriftFinancasRepository(
      database: database,
      remoteRepository: remoteRepository,
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('Batch update updates transactions locally and remotely', () async {
    final t1 = TransacaoModel(
      id: 't1',
      descricao: 'Transacao 1',
      valor: 100.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(2026, 7, 10),
      consolidada: false,
      divisoes: [],
    );

    final t2 = TransacaoModel(
      id: 't2',
      descricao: 'Transacao 2',
      valor: 200.0,
      tipo: 'receita',
      dataCompetencia: DateTime(2026, 7, 12),
      consolidada: false,
      divisoes: [],
    );

    remoteRepository.transacoes = [t1, t2];

    // Seed local database by syncing
    await driftRepository.getTransacoes(
      usuarioId: 'user1',
      contaIds: [],
      targetMonth: DateTime(2026, 7),
    );

    // Verify seeded correctly
    var localTrans = await driftRepository
        .watchTransacoes(
          usuarioId: 'user1',
          contaIds: [],
          targetMonth: DateTime(2026, 7),
        )
        .first;

    expect(localTrans.length, equals(2));
    expect(localTrans[0].dataCompetencia, equals(DateTime(2026, 7, 10)));

    // Perform batch update on date
    final nextDate = DateTime(2026, 7, 15);
    final ops = [
      {
        'action': 'update',
        'databaseId': 'db1',
        'tableId': '671f7a6f000cb3ab17b9',
        'rowId': 't1',
        'data': {
          'descricao': 'Transacao 1',
          'valor': 100.0,
          'tipo': 'despesa',
          'dataCompetencia': nextDate.toIso8601String(),
          'consolidada': false,
          'conta': null,
          'contaDestino': null,
          'categoria': null,
          'recorrencia': 'rec_123',
          'devedorContato': null,
          'credorContato': null,
        },
      },
      {
        'action': 'update',
        'databaseId': 'db1',
        'tableId': '671f7a6f000cb3ab17b9',
        'rowId': 't2',
        'data': {
          'descricao': 'Transacao 2',
          'valor': 200.0,
          'tipo': 'receita',
          'dataCompetencia': nextDate.toIso8601String(),
          'consolidada': false,
          'conta': null,
          'contaDestino': null,
          'categoria': null,
          'recorrencia': null,
          'devedorContato': null,
          'credorContato': null,
        },
      },
    ];

    await driftRepository.executeBatchOperations(ops);

    // Check local database is updated
    localTrans = await driftRepository
        .watchTransacoes(
          usuarioId: 'user1',
          contaIds: [],
          targetMonth: DateTime(2026, 7),
        )
        .first;

    expect(localTrans.length, equals(2));
    expect(
      localTrans.firstWhere((t) => t.id == 't1').dataCompetencia,
      equals(nextDate),
    );
    expect(
      localTrans.firstWhere((t) => t.id == 't2').dataCompetencia,
      equals(nextDate),
    );

    // Verify remote is updated
    expect(
      remoteRepository.transacoes
          .firstWhere((t) => t.id == 't1')
          .dataCompetencia,
      equals(nextDate),
    );
  });

  test('Batch update updates transaction types in SQLite', () async {
    final t1 = TransacaoModel(
      id: 't1',
      descricao: 'Transacao 1',
      valor: 100.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(2026, 7, 10),
      consolidada: false,
      divisoes: [],
    );

    final t2 = TransacaoModel(
      id: 't2',
      descricao: 'Transacao 2',
      valor: 200.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(2026, 8, 10),
      consolidada: false,
      divisoes: [],
    );

    remoteRepository.transacoes = [t1, t2];

    // Seed local database
    await driftRepository.getTransacoes(
      usuarioId: 'user1',
      contaIds: [],
      targetMonth: DateTime(2026, 7),
    );
    await driftRepository.getTransacoes(
      usuarioId: 'user1',
      contaIds: [],
      targetMonth: DateTime(2026, 8),
    );

    // Perform update
    final ops = [
      {
        'action': 'update',
        'databaseId': 'db1',
        'tableId': '671f7a6f000cb3ab17b9',
        'rowId': 't1',
        'data': {
          'descricao': 'Transacao 1',
          'valor': 100.0,
          'tipo': 'receita',
          'dataCompetencia': DateTime(2026, 7, 10).toIso8601String(),
          'consolidada': false,
        },
      },
      {
        'action': 'update',
        'databaseId': 'db1',
        'tableId': '671f7a6f000cb3ab17b9',
        'rowId': 't2',
        'data': {
          'descricao': 'Transacao 2',
          'valor': 200.0,
          'tipo': 'receita',
          'dataCompetencia': DateTime(2026, 8, 10).toIso8601String(),
          'consolidada': false,
        },
      }
    ];

    await driftRepository.executeBatchOperations(ops);

    // Verify local is updated
    final localTrans = await database.select(database.transacaos).get();
    expect(localTrans.firstWhere((t) => t.remoteId == 't1').tipo, equals('receita'));
    expect(localTrans.firstWhere((t) => t.remoteId == 't2').tipo, equals('receita'));
  });

  test('current_and_future recurrent update updates current and future transactions', () async {
    final rec = TransacaoRecorrenciaModel(
      id: 'rec_1',
      tipoRecorrencia: 'mês',
      frequencia: 1,
    );

    final t1 = TransacaoModel(
      id: 't1',
      descricao: 'Aluguel (Parcela 1/3)',
      valor: 1000.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(2026, 7, 10),
      consolidada: false,
      recorrencia: rec,
      divisoes: [],
    );

    final t2 = TransacaoModel(
      id: 't2',
      descricao: 'Aluguel (Parcela 2/3)',
      valor: 1000.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(2026, 8, 10),
      consolidada: false,
      recorrencia: rec,
      divisoes: [],
    );

    final t3 = TransacaoModel(
      id: 't3',
      descricao: 'Aluguel (Parcela 3/3)',
      valor: 1000.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(2026, 9, 10),
      consolidada: false,
      recorrencia: rec,
      divisoes: [],
    );

    remoteRepository.transacoes = [t1, t2, t3];

    // Seed local database
    await driftRepository.getTransacoes(
      usuarioId: 'user1',
      contaIds: [],
      targetMonth: DateTime(2026, 7),
    );
    await driftRepository.getTransacoes(
      usuarioId: 'user1',
      contaIds: [],
      targetMonth: DateTime(2026, 8),
    );
    await driftRepository.getTransacoes(
      usuarioId: 'user1',
      contaIds: [],
      targetMonth: DateTime(2026, 9),
    );

    // Let's verify SQLite has 3 transactions
    var localTrans = await database.select(database.transacaos).get();
    expect(localTrans.length, equals(3));
    expect(localTrans.every((t) => t.tipo == 'despesa'), isTrue);

    // Simulate controller updateTransacao for 'current_and_future' on t2 (August)
    // original is t2. We change it to receita.
    // futureTrans should be t3 (September).
    // t1 (July) is in the past, so it should NOT be updated.
    
    // 1. Fetch series
    final allRecTrans = await driftRepository.getRecurrenceSeries(
      recurrenceId: 'rec_1',
    );
    expect(allRecTrans.length, equals(3));

    // 2. newRecId
    final newRecId = await driftRepository.createRecorrenciaRow(
      tipoRecorrencia: 'mês',
      frequencia: 1,
      totalParcelas: 3,
      parcelaInicio: 2,
    );
    expect(newRecId, equals('new_rec_id'));

    // 3. Sort and filter future transactions
    final futureTrans = allRecTrans
        .where((t) => t.id != 't2' && t.dataCompetencia.isAfter(DateTime(2026, 8, 10)))
        .toList();
    expect(futureTrans.length, equals(1));
    expect(futureTrans.first.id, equals('t3'));

    // 4. Create batch ops
    final ops = <Map<String, dynamic>>[];
    
    // Future update
    ops.add({
      'action': 'update',
      'databaseId': 'db1',
      'tableId': '671f7a6f000cb3ab17b9',
      'rowId': 't3',
      'data': {
        'descricao': 'Aluguel (Parcela 3/3)',
        'valor': 1000.0,
        'tipo': 'receita',
        'dataCompetencia': DateTime(2026, 9, 10).toIso8601String(),
        'recorrencia': newRecId,
      },
    });

    // Current update
    ops.add({
      'action': 'update',
      'databaseId': 'db1',
      'tableId': '671f7a6f000cb3ab17b9',
      'rowId': 't2',
      'data': {
        'descricao': 'Aluguel (Parcela 2/3)',
        'valor': 1000.0,
        'tipo': 'receita',
        'dataCompetencia': DateTime(2026, 8, 10).toIso8601String(),
        'recorrencia': newRecId,
      },
    });

    await driftRepository.executeBatchOperations(ops);

    // Verify SQLite
    localTrans = await database.select(database.transacaos).get();
    expect(localTrans.firstWhere((t) => t.remoteId == 't1').tipo, equals('despesa')); // Past unchanged
    expect(localTrans.firstWhere((t) => t.remoteId == 't2').tipo, equals('receita')); // Current updated
    expect(localTrans.firstWhere((t) => t.remoteId == 't3').tipo, equals('receita')); // Future updated
    expect(localTrans.firstWhere((t) => t.remoteId == 't2').recorrencia?.id, equals('new_rec_id'));
    expect(localTrans.firstWhere((t) => t.remoteId == 't3').recorrencia?.id, equals('new_rec_id'));
  });

  test('setSetting overwrites existing keys without throwing UNIQUE constraint errors', () async {
    await database.setSetting('pending_financas_syncs', 'initial_value');
    await database.setSetting('pending_financas_syncs', 'updated_value_1');
    await database.setSetting('pending_financas_syncs', 'updated_value_2');

    final value = await database.getSetting('pending_financas_syncs');
    expect(value, equals('updated_value_2'));
  });

  test('handleRealtimeEvent deletes and upserts local transactions correctly', () async {
    // 1. Create via Realtime
    await driftRepository.handleRealtimeEvent(
      tableId: '671f7a6f000cb3ab17b9',
      action: 'create',
      payload: {
        '\$id': 'rt1',
        'descricao': 'Realtime Tx 1',
        'valor': 150.0,
        'tipo': 'despesa',
        'dataCompetencia': DateTime(2026, 7, 15).toIso8601String(),
        'consolidada': true,
      },
    );

    var rows = await database.select(database.transacaos).get();
    expect(rows.length, equals(1));
    expect(rows.first.remoteId, equals('rt1'));
    expect(rows.first.descricao, equals('Realtime Tx 1'));

    // 2. Update via Realtime
    await driftRepository.handleRealtimeEvent(
      tableId: '671f7a6f000cb3ab17b9',
      action: 'update',
      payload: {
        '\$id': 'rt1',
        'descricao': 'Realtime Tx 1 Updated',
        'valor': 200.0,
        'tipo': 'despesa',
        'dataCompetencia': DateTime(2026, 7, 15).toIso8601String(),
        'consolidada': true,
      },
    );

    rows = await database.select(database.transacaos).get();
    expect(rows.length, equals(1));
    expect(rows.first.descricao, equals('Realtime Tx 1 Updated'));

    // 3. Delete via Realtime
    await driftRepository.handleRealtimeEvent(
      tableId: '671f7a6f000cb3ab17b9',
      action: 'delete',
      payload: {'\$id': 'rt1'},
    );

    rows = await database.select(database.transacaos).get();
    expect(rows, isEmpty);
  });

  test('getTransacoes reconciles deleted remote transactions when lastSyncedAt is provided', () async {
    final conta = ContaModel(id: 'c1', name: 'Conta 1', userId: 'user1', saldoAtual: 0);
    final t1 = TransacaoModel(
      id: 't_active',
      descricao: 'Active Tx',
      valor: 100.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(2026, 7, 10),
      consolidada: true,
      conta: conta,
      divisoes: [],
    );
    final t2 = TransacaoModel(
      id: 't_deleted',
      descricao: 'Deleted Tx',
      valor: 50.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(2026, 7, 12),
      consolidada: true,
      conta: conta,
      divisoes: [],
    );

    // Initial state in SQLite: contains both t1 and t2
    await database.into(database.transacaos).insert(driftRepository.toTransacaoCompanion(t1));
    await database.into(database.transacaos).insert(driftRepository.toTransacaoCompanion(t2));

    var localRows = await database.select(database.transacaos).get();
    expect(localRows.length, equals(2));

    // Remote database only has t1 left (t2 was deleted on remote)
    remoteRepository.transacoes = [t1];

    // Incremental sync for targetMonth
    await driftRepository.getTransacoes(
      usuarioId: 'user1',
      contaIds: ['c1'],
      targetMonth: DateTime(2026, 7),
      lastSyncedAt: DateTime(2026, 7),
    );

    // t_deleted should be reconciled and removed from SQLite
    localRows = await database.select(database.transacaos).get();
    expect(localRows.length, equals(1));
    expect(localRows.first.remoteId, equals('t_active'));
  });

  test('executeBatchOperations updates local recurrence rules in transacaos when tableTransacaoRecorrencias is updated or deleted', () async {
    final rec = TransacaoRecorrenciaModel(
      id: 'rec_inf',
      tipoRecorrencia: 'mês',
      frequencia: 1,
    );
    final t1 = TransacaoModel(
      id: 't1',
      descricao: 'Netflix',
      valor: 50.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(2026, 1, 10),
      consolidada: true,
      recorrencia: rec,
      divisoes: [],
    );
    await database.into(database.transacaos).insert(driftRepository.toTransacaoCompanion(t1));

    // Update recurrence rule to finite (totalParcelas: 1, fimRecorrencia: 2026-01-10)
    await driftRepository.executeBatchOperations([
      {
        'action': 'update',
        'databaseId': 'db1',
        'tableId': 'transacao_recorrencia',
        'rowId': 'rec_inf',
        'data': {
          'totalParcelas': 1,
          'fimRecorrencia': DateTime(2026, 1, 10).toIso8601String(),
        },
      },
    ]);

    var rows = await database.select(database.transacaos).get();
    expect(rows.first.recorrencia?.totalParcelas, equals(1));
    expect(rows.first.recorrencia?.fimRecorrencia, equals(DateTime(2026, 1, 10)));

    // Delete recurrence rule
    await driftRepository.executeBatchOperations([
      {
        'action': 'delete',
        'databaseId': 'db1',
        'tableId': 'transacao_recorrencia',
        'rowId': 'rec_inf',
      },
    ]);

    rows = await database.select(database.transacaos).get();
    expect(rows.first.recorrencia, isNull);
  });

  test('getTransacoes reconciles deleted remote transactions when beforeDate and lastSyncedAt are provided', () async {
    final conta = ContaModel(id: 'c1', name: 'Conta 1', userId: 'user1', saldoAtual: 0);
    final t1 = TransacaoModel(
      id: 't_past_active',
      descricao: 'Past Active Tx',
      valor: 100.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(2026, 5, 10),
      consolidada: true,
      conta: conta,
      divisoes: [],
    );
    final t2 = TransacaoModel(
      id: 't_past_deleted',
      descricao: 'Past Deleted Tx',
      valor: 50.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(2026, 6, 12),
      consolidada: true,
      conta: conta,
      divisoes: [],
    );

    await database.into(database.transacaos).insert(driftRepository.toTransacaoCompanion(t1));
    await database.into(database.transacaos).insert(driftRepository.toTransacaoCompanion(t2));

    // Remote database only has t1 left (t2 was deleted on remote)
    remoteRepository.transacoes = [t1];

    // Incremental sync for beforeDate (July 1st)
    await driftRepository.getTransacoes(
      usuarioId: 'user1',
      contaIds: ['c1'],
      beforeDate: DateTime(2026, 7),
      lastSyncedAt: DateTime(2026, 7),
    );

    final localRows = await database.select(database.transacaos).get();
    expect(localRows.length, equals(1));
    expect(localRows.first.remoteId, equals('t_past_active'));
  });

  test('FinancasController saves and loads filters using repository and cache', () async {
    final controller = FinancasController(driftRepository);
    final filters = {
      'tabIndex': 2,
      'selectedMonth': '2026-08-01',
      'mostrarDivisoes': true,
      'somarAcumulado': true,
      'filterOpen': true,
      'selectedContas': ['c1', 'c2'],
      'selectedTipos': ['despesa'],
    };

    await controller.saveFinancasFilters(filters);
    expect(controller.cachedFilters, isNotNull);
    expect(controller.cachedFilters!['tabIndex'], equals(2));

    // Loading from fresh controller reading from driftRepository
    final newController = FinancasController(driftRepository);
    final loaded = await newController.loadFinancasFilters();
    expect(loaded, isNotNull);
    expect(loaded!['tabIndex'], equals(2));
    expect(loaded['mostrarDivisoes'], equals(true));
    expect(loaded['selectedContas'], equals(['c1', 'c2']));
  });

  test('Cartões e Faturas: CRUD, watch e reconciliação incremental no Drift', () async {
    final card = CartaoCreditoModel(
      id: 'card_1',
      userId: 'user1',
      nome: 'Nubank',
      diaVencimento: 5,
      limite: 4000.0,
    );

    final createdCard = await driftRepository.createCartao(cartao: card);
    expect(createdCard?.id, 'card_1');
    expect((await driftRepository.watchCartoes(usuarioId: 'user1').first).length, 1);

    await driftRepository.updateCartao(
      cartao: createdCard!.copyWith(nome: 'Nubank Ultravioleta'),
    );
    expect(
      (await driftRepository.getCartoes(usuarioId: 'user1', forceLocal: true)).first.nome,
      'Nubank Ultravioleta',
    );

    final fatura = FaturaModel(
      id: 'fat_1',
      userId: 'user1',
      cartaoId: 'card_1',
      ano: 2026,
      mes: 12,
      dataFechamento: DateTime(2026, 11, 28),
      dataVencimento: DateTime(2026, 12, 5),
      valorTotal: 300.0,
    );
    await driftRepository.createFatura(fatura: fatura);
    expect(
      (await driftRepository.watchFaturas(usuarioId: 'user1', cartaoId: 'card_1').first).length,
      1,
    );

    await driftRepository.updateFatura(
      fatura: fatura.copyWith(valorPago: 150.0, status: 'parcial'),
    );
    final updatedFaturas = await driftRepository.getFaturas(
      usuarioId: 'user1',
      cartaoId: 'card_1',
      forceLocal: true,
    );
    expect(updatedFaturas.first.status, 'parcial');
    expect(updatedFaturas.first.valorPago, 150.0);

    // Simula exclusão remota e verifica reconciliação incremental
    remoteRepository.faturas.clear();
    final afterReconcile = await driftRepository.getFaturas(
      usuarioId: 'user1',
      lastSyncedAt: DateTime(2026, 12),
    );
    expect(afterReconcile, isEmpty);

    await driftRepository.deleteCartao(id: 'card_1');
    expect(
      await driftRepository.getCartoes(usuarioId: 'user1', forceLocal: true),
      isEmpty,
    );
  });

  test('Transações de cartão sem conta são sincronizadas, assistidas via watchTransacoes e atualizadas por batch/realtime', () async {
    final card = CartaoCreditoModel(
      id: 'card_1',
      userId: 'user1',
      nome: 'Nubank',
      diaVencimento: 5,
    );
    final fatura = FaturaModel(
      id: 'fat_1',
      userId: 'user1',
      cartaoId: 'card_1',
      ano: 2026,
      mes: 12,
      dataFechamento: DateTime(2026, 11, 28),
      dataVencimento: DateTime(2026, 12, 5),
    );
    remoteRepository.cartoes = [card];
    remoteRepository.faturas = [fatura];
    remoteRepository.transacoes = [
      TransacaoModel(
        id: 'tx_card_1',
        descricao: 'Restaurante',
        valor: 120.0,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 12, 5),
        dataCompra: DateTime(2026, 11, 20),
        consolidada: false,
        cartaoCredito: card,
        fatura: fatura,
        divisoes: const [],
      ),
    ];

    await driftRepository.getCartoes(usuarioId: 'user1');
    await driftRepository.getFaturas(usuarioId: 'user1');
    final synced = await driftRepository.getTransacoes(
      usuarioId: 'user1',
      contaIds: [],
      cartaoIds: ['card_1'],
      targetMonth: DateTime(2026, 12),
    );

    expect(synced.length, 1);
    expect(synced.first.isCartaoCredito, isTrue);
    expect(synced.first.cartaoCredito?.nome, 'Nubank');
    expect(synced.first.fatura?.id, 'fat_1');
    expect(synced.first.dataCompra, DateTime(2026, 11, 20));

    final watched = await driftRepository
        .watchTransacoes(
          usuarioId: 'user1',
          contaIds: const [],
          cartaoIds: const ['card_1'],
          targetMonth: DateTime(2026, 12),
        )
        .first;
    expect(watched.length, 1);
    expect(watched.first.cartaoCredito?.id, 'card_1');

    // Batch local para atualizar fatura e dataCompra de transação
    await driftRepository.executeBatchOperations([
      {
        'action': 'update',
        'tableId': Core.tableFaturas,
        'rowId': 'fat_1',
        'data': {'valorTotal': 220.0, 'status': 'fechada'},
      },
      {
        'action': 'update',
        'tableId': Core.tableTransacoes,
        'rowId': 'tx_card_1',
        'data': {'dataCompra': DateTime(2026, 11, 21).toIso8601String()},
      },
    ]);

    final faturasPosBatch = await driftRepository.getFaturas(
      usuarioId: 'user1',
      forceLocal: true,
    );
    expect(faturasPosBatch.first.valorTotal, 220.0);
    expect(faturasPosBatch.first.status, 'fechada');

    // Realtime events para cartão, fatura e transação de cartão
    await driftRepository.handleRealtimeEvent(
      tableId: Core.tableCartoesCredito,
      action: 'update',
      payload: {
        r'$id': 'card_1',
        'userId': 'user1',
        'nome': 'Nubank Black',
        'diaVencimento': 5,
      },
    );
    await driftRepository.handleRealtimeEvent(
      tableId: Core.tableTransacoes,
      action: 'create',
      payload: {
        r'$id': 'tx_rt_card',
        'descricao': 'Compra Realtime',
        'valor': 99.0,
        'tipo': 'despesa',
        'dataCompetencia': DateTime(2026, 12, 5).toIso8601String(),
        'dataCompra': DateTime(2026, 11, 22).toIso8601String(),
        'consolidada': false,
        'cartaoCredito': 'card_1',
        'fatura': 'fat_1',
      },
    );

    final afterRt = await driftRepository.getTransacoes(
      usuarioId: 'user1',
      contaIds: const [],
      cartaoIds: const ['card_1'],
      targetMonth: DateTime(2026, 12),
      forceLocal: true,
    );
    expect(afterRt.any((t) => t.id == 'tx_rt_card'), isTrue);
    expect(
      afterRt.firstWhere((t) => t.id == 'tx_rt_card').cartaoCredito?.nome,
      'Nubank Black',
    );
  });

  test(
    'handleRealtimeEvent preserves cartaoId on fatura update without cartaoCredito',
    () async {
      final card = CartaoCreditoModel(
        id: 'card_rt_1',
        userId: 'user1',
        nome: 'Cartão Dourado',
      );
      await driftRepository.createCartao(cartao: card);

      final fatura = FaturaModel(
        id: 'fat_rt_1',
        userId: 'user1',
        cartaoId: 'card_rt_1',
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 11, 28),
        dataVencimento: DateTime(2026, 12, 10),
        valorTotal: 100.0,
      );
      await driftRepository.createFatura(fatura: fatura);

      // Realtime update sem cartaoCredito (como o Appwrite envia em relationships)
      await driftRepository.handleRealtimeEvent(
        tableId: Core.tableFaturas,
        action: 'update',
        payload: {
          r'$id': 'fat_rt_1',
          'userId': 'user1',
          'ano': 2026,
          'mes': 12,
          'dataFechamento': DateTime(2026, 11, 28).toIso8601String(),
          'dataVencimento': DateTime(2026, 12, 10).toIso8601String(),
          'status': 'paga',
          'valorTotal': 250.0,
          'valorPago': 250.0,
        },
      );

      // Realtime update com cartaoCredito: null
      await driftRepository.handleRealtimeEvent(
        tableId: Core.tableFaturas,
        action: 'update',
        payload: {
          r'$id': 'fat_rt_1',
          'userId': 'user1',
          'cartaoCredito': null,
          'ano': 2026,
          'mes': 12,
          'dataFechamento': DateTime(2026, 11, 28).toIso8601String(),
          'dataVencimento': DateTime(2026, 12, 10).toIso8601String(),
          'status': 'paga',
          'valorTotal': 300.0,
          'valorPago': 300.0,
        },
      );

      final localFaturas = await driftRepository.getFaturas(
        usuarioId: 'user1',
        cartaoId: 'card_rt_1',
        forceLocal: true,
      );
      expect(localFaturas.length, 1);
      expect(localFaturas.first.id, 'fat_rt_1');
      expect(localFaturas.first.cartaoId, 'card_rt_1');
      expect(localFaturas.first.valorTotal, 300.0);
      expect(localFaturas.first.valorPago, 300.0);
      expect(localFaturas.first.status, 'paga');
    },
  );

  test(
    'handleRealtimeEvent infers cartaoId from local transaction when fatura create omits cartaoCredito',
    () async {
      final card = CartaoCreditoModel(
        id: 'card_infer_1',
        userId: 'user1',
        nome: 'Cartão Inferido',
      );
      await driftRepository.createCartao(cartao: card);

      // Cria transação local vinculada à fatura fat_infer_1 antes da fatura existir no Drift
      await driftRepository.handleRealtimeEvent(
        tableId: Core.tableTransacoes,
        action: 'create',
        payload: {
          r'$id': 'tx_infer_1',
          'descricao': 'Compra prévia',
          'valor': 120.0,
          'tipo': 'despesa',
          'dataCompetencia': DateTime(2026, 12, 10).toIso8601String(),
          'dataCompra': DateTime(2026, 11, 20).toIso8601String(),
          'consolidada': false,
          'cartaoCredito': 'card_infer_1',
          'fatura': 'fat_infer_1',
        },
      );

      await driftRepository.handleRealtimeEvent(
        tableId: Core.tableFaturas,
        action: 'create',
        payload: {
          r'$id': 'fat_infer_1',
          'userId': 'user1',
          'ano': 2026,
          'mes': 12,
          'dataFechamento': DateTime(2026, 11, 28).toIso8601String(),
          'dataVencimento': DateTime(2026, 12, 10).toIso8601String(),
          'status': 'aberta',
          'valorTotal': 120.0,
          'valorPago': 0.0,
        },
      );

      final localFaturas = await driftRepository.getFaturas(
        usuarioId: 'user1',
        cartaoId: 'card_infer_1',
        forceLocal: true,
      );
      expect(localFaturas.length, 1);
      expect(localFaturas.first.id, 'fat_infer_1');
      expect(localFaturas.first.cartaoId, 'card_infer_1');
    },
  );

  test(
    'executeBatchOperations preserves cartaoId on fatura update with empty or null cartaoCredito',
    () async {
      final fatura = FaturaModel(
        id: 'fat_batch_preserve',
        userId: 'user1',
        cartaoId: 'card_batch_1',
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 11, 28),
        dataVencimento: DateTime(2026, 12, 10),
        valorTotal: 150.0,
      );
      await driftRepository.createFatura(fatura: fatura);

      await driftRepository.executeBatchOperations([
        {
          'action': 'update',
          'tableId': Core.tableFaturas,
          'rowId': 'fat_batch_preserve',
          'data': {'cartaoCredito': '', 'valorTotal': 200.0},
        },
        {
          'action': 'update',
          'tableId': Core.tableFaturas,
          'rowId': 'fat_batch_preserve',
          'data': {'cartaoCredito': null, 'status': 'fechada'},
        },
      ]);

      final localFaturas = await driftRepository.getFaturas(
        usuarioId: 'user1',
        cartaoId: 'card_batch_1',
        forceLocal: true,
      );
      expect(localFaturas.length, 1);
      expect(localFaturas.first.cartaoId, 'card_batch_1');
      expect(localFaturas.first.valorTotal, 200.0);
      expect(localFaturas.first.status, 'fechada');
    },
  );
}
