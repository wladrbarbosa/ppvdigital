import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/models/historico_item_model.dart';
import 'package:ppvdigital/models/local/app_database.dart';
import 'package:ppvdigital/models/tarefas_habitos_model.dart';
import 'package:ppvdigital/repositories/drift_tarefa_habito_repository.dart';
import 'package:ppvdigital/repositories/tarefa_habito_repository.dart';

class _SyncMockRemoteRepo implements TarefaHabitoRepository {
  List<TarefaHabitoModel> remoteItems = [];
  Completer<bool>? updateCompleter;
  bool shouldFailUpdate = false;
  DateTime? lastUpdatedAgendamento;

  @override
  Future<List<TarefaHabitoModel>> getTarefasEHabitos({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => remoteItems;

  @override
  Future<Set<String>> getActiveTarefaHabitoIds({
    required String usuarioId,
  }) async => remoteItems.map((e) => e.id).toSet();

  @override
  Future<List<HistoricoItemModel>> getHistorico({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => [];

  @override
  Future<Set<String>> getActiveHistoricoIds({
    required String usuarioId,
  }) async => {};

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
    lastUpdatedAgendamento = agendamento;
    if (updateCompleter != null) {
      return await updateCompleter!.future;
    }
    if (shouldFailUpdate) {
      throw Exception('Offline error');
    }
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;
  late _SyncMockRemoteRepo remoteRepo;
  late DriftTarefaHabitoRepository driftRepo;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    remoteRepo = _SyncMockRemoteRepo();
    driftRepo = DriftTarefaHabitoRepository(
      database: database,
      remoteRepository: remoteRepo,
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('TarefaHabitoModel.fromMap converts UTC agendamento string to local DateTime', () {
    final localTarget = DateTime(2026, 12, 12, 13, 30);
    final utcIso = localTarget.toUtc().toIso8601String();

    final model = TarefaHabitoModel.fromMap({
      r'$id': 't1',
      'nome': 'Comprar lâmpada',
      'tipo': 'tarefa',
      'usuario': 'u1',
      'concluida': false,
      'agendamento': utcIso,
      'tarefasHabitosQtds': <dynamic>[],
    });

    expect(model.agendamento, isNotNull);
    expect(model.agendamento!.isUtc, isFalse);
    expect(model.agendamento, localTarget);
  });

  test('updateTarefaHabito preserves exact local agendamento across UTC Realtime echo', () async {
    final initialDate = DateTime(2026, 12, 12, 9);
    final updatedDate = DateTime(2026, 12, 15, 16, 45);

    await driftRepo.createTarefaHabito(
      id: 'task_1',
      nome: 'Revisar entrega',
      tipo: 'tarefa',
      metas: [
        {
          'id': 'q1',
          'metaVezes': 1,
          'valor': 5,
          'reiniciaEmQtd': 1,
          'reiniciaEmTipo': 'dias',
        },
      ],
      agendamento: initialDate,
      usuarioId: 'u1',
    );

    await driftRepo.updateTarefaHabito(
      id: 'task_1',
      nome: 'Revisar entrega',
      tipo: 'tarefa',
      metas: [
        {
          'id': 'q1',
          'metaVezes': 1,
          'valor': 5,
          'reiniciaEmQtd': 1,
          'reiniciaEmTipo': 'dias',
        },
      ],
      allExistingQtdRowIds: ['q1'],
      agendamento: updatedDate,
      usuarioId: 'u1',
    );

    expect(remoteRepo.lastUpdatedAgendamento, updatedDate);

    // Simulate Appwrite Realtime sending back the UTC ISO string
    await driftRepo.handleRealtimeEvent(
      tableId: Core.tableTarefasEHabitos,
      action: 'update',
      payload: {
        r'$id': 'task_1',
        'nome': 'Revisar entrega',
        'tipo': 'tarefa',
        'usuario': 'u1',
        'concluida': false,
        'arquivado': false,
        'agendamento': updatedDate.toUtc().toIso8601String(),
        'tarefasHabitosQtds': <dynamic>[],
      },
    );

    final localItems = await driftRepo.getTarefasEHabitos(
      usuarioId: 'u1',
      forceLocal: true,
    );
    expect(localItems.single.agendamento, updatedDate);
  });

  test('stale Realtime event during in-flight updateTarefaHabito does not revert agendamento', () async {
    final initialDate = DateTime(2026, 12, 12, 9);
    final updatedDate = DateTime(2026, 12, 20, 14, 15);

    await driftRepo.createTarefaHabito(
      id: 'task_2',
      nome: 'Pagar boleto',
      tipo: 'tarefa',
      metas: [
        {
          'id': 'q2',
          'metaVezes': 1,
          'valor': 3,
          'reiniciaEmQtd': 1,
          'reiniciaEmTipo': 'dias',
        },
      ],
      agendamento: initialDate,
      usuarioId: 'u1',
    );

    remoteRepo.updateCompleter = Completer<bool>();
    final updateFuture = driftRepo.updateTarefaHabito(
      id: 'task_2',
      nome: 'Pagar boleto',
      tipo: 'tarefa',
      metas: [
        {
          'id': 'q2',
          'metaVezes': 1,
          'valor': 3,
          'reiniciaEmQtd': 1,
          'reiniciaEmTipo': 'dias',
        },
      ],
      allExistingQtdRowIds: ['q2'],
      agendamento: updatedDate,
      usuarioId: 'u1',
    );

    // Let Drift write and queue finish so _inFlightMutationIds holds 'task_2'
    await Future<void>.delayed(const Duration(milliseconds: 20));

    // Stale Realtime event arrives with old initialDate while remote update is still in flight
    await driftRepo.handleRealtimeEvent(
      tableId: Core.tableTarefasEHabitos,
      action: 'update',
      payload: {
        r'$id': 'task_2',
        'nome': 'Pagar boleto',
        'tipo': 'tarefa',
        'usuario': 'u1',
        'concluida': false,
        'arquivado': false,
        'agendamento': initialDate.toUtc().toIso8601String(),
        'tarefasHabitosQtds': <dynamic>[],
      },
    );

    remoteRepo.updateCompleter!.complete(true);
    await updateFuture;

    final localItems = await driftRepo.getTarefasEHabitos(
      usuarioId: 'u1',
      forceLocal: true,
    );
    expect(localItems.single.agendamento, updatedDate);
  });

  test('pending offline agendamento update is not overwritten by stale getTarefasEHabitos sync', () async {
    final initialDate = DateTime(2026, 12, 12, 9);
    final updatedDate = DateTime(2026, 12, 22, 18);

    await driftRepo.createTarefaHabito(
      id: 'task_3',
      nome: 'Enviar documento',
      tipo: 'tarefa',
      metas: [
        {
          'id': 'q3',
          'metaVezes': 1,
          'valor': 2,
          'reiniciaEmQtd': 1,
          'reiniciaEmTipo': 'dias',
        },
      ],
      agendamento: initialDate,
      usuarioId: 'u1',
    );

    // Simulate offline failure during update
    remoteRepo.shouldFailUpdate = true;
    await driftRepo.updateTarefaHabito(
      id: 'task_3',
      nome: 'Enviar documento',
      tipo: 'tarefa',
      metas: [
        {
          'id': 'q3',
          'metaVezes': 1,
          'valor': 2,
          'reiniciaEmQtd': 1,
          'reiniciaEmTipo': 'dias',
        },
      ],
      allExistingQtdRowIds: ['q3'],
      agendamento: updatedDate,
      usuarioId: 'u1',
    );

    // Next sync: flush throws again so pending item stays queued, and remote returns stale initialDate
    remoteRepo.remoteItems = [
      TarefaHabitoModel(
        id: 'task_3',
        nome: 'Enviar documento',
        tipo: 'tarefa',
        usuario: 'u1',
        concluida: false,
        agendamento: initialDate,
        tarefasHabitosQtd: const [],
      ),
    ];

    final syncedItems = await driftRepo.getTarefasEHabitos(usuarioId: 'u1');
    expect(syncedItems.single.agendamento, updatedDate);
  });
}
