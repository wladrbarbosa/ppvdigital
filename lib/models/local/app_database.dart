import 'dart:convert';
import 'dart:developer';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:ppvdigital/models/divisao_transacao_model.dart';
import 'package:ppvdigital/models/tarefas_habitos_qtd_model.dart';
import 'package:ppvdigital/models/transacao_recorrencia_model.dart';

part 'app_database.g.dart';

// Conversor JSON para listas/objetos de Metas (TarefaHabitoQtdModel)
class MetasConverter extends TypeConverter<List<TarefaHabitoQtdModel>, String> {
  const MetasConverter();

  @override
  List<TarefaHabitoQtdModel> fromSql(String fromDb) {
    try {
      final list = json.decode(fromDb) as List;
      return list
          .map(
            (item) => TarefaHabitoQtdModel.fromMap(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } catch (e) {
      log('Error parsing metas from SQL: $e');
      return [];
    }
  }

  @override
  String toSql(List<TarefaHabitoQtdModel> value) {
    return json.encode(value.map((item) => item.toMap()).toList());
  }
}

// Conversor JSON para listas de Divisões (DivisaoTransacaoModel)
class DivisaoConverter
    extends TypeConverter<List<DivisaoTransacaoModel>, String> {
  const DivisaoConverter();

  @override
  List<DivisaoTransacaoModel> fromSql(String fromDb) {
    try {
      final list = json.decode(fromDb) as List;
      return list
          .map(
            (item) => DivisaoTransacaoModel.fromMap(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } catch (e) {
      log('Error parsing divisoes from SQL: $e');
      return [];
    }
  }

  @override
  String toSql(List<DivisaoTransacaoModel> value) {
    return json.encode(value.map((item) => item.toMap()).toList());
  }
}

// Conversor JSON para Objeto de Recorrência (TransacaoRecorrenciaModel)
class RecorrenciaConverter
    extends TypeConverter<TransacaoRecorrenciaModel, String> {
  const RecorrenciaConverter();

  @override
  TransacaoRecorrenciaModel fromSql(String fromDb) {
    try {
      final map = json.decode(fromDb) as Map;
      return TransacaoRecorrenciaModel.fromMap(Map<String, dynamic>.from(map));
    } catch (e) {
      log('Error parsing recorrencia from SQL: $e');
      return TransacaoRecorrenciaModel(
        id: '',
        tipoRecorrencia: 'mês',
        frequencia: 1,
      );
    }
  }

  @override
  String toSql(TransacaoRecorrenciaModel value) {
    return json.encode(value.toMap());
  }
}

class AppSettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get key => text().unique()();
  TextColumn get value => text()();
}

@TableIndex(name: 'idx_tarefa_usuario', columns: {#usuario})
@TableIndex(name: 'idx_tarefa_tipo', columns: {#tipo})
@TableIndex(name: 'idx_tarefa_arquivado', columns: {#arquivado})
class TarefaHabitos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().unique()();
  TextColumn get nome => text()();
  TextColumn get tipo => text()();
  TextColumn get usuario => text()();
  BoolColumn get concluida => boolean()();
  BoolColumn get arquivado => boolean().withDefault(const Constant(false))();
  DateTimeColumn get agendamento => dateTime().nullable()();
  IntColumn get duration => integer().nullable()();
  TextColumn get metas =>
      text().map(const MetasConverter())(); // Embutido como JSON
}

@TableIndex(name: 'idx_historico_usuario', columns: {#usuario})
@TableIndex(name: 'idx_historico_tarefa', columns: {#tarefaHabitoId})
@TableIndex(name: 'idx_historico_created', columns: {#createdAt})
class HistoricoTarefasHabitos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().unique()();
  TextColumn get usuario => text()();
  TextColumn get tarefaHabitoId => text()();
  DateTimeColumn get createdAt => dateTime()();
}

@TableIndex(name: 'idx_contas_user', columns: {#userId})
class Contas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().unique()();
  TextColumn get name => text()();
  TextColumn get userId => text()();
  RealColumn get saldoAtual => real()();
}

@TableIndex(name: 'idx_contatos_owner', columns: {#ownerId})
@TableIndex(name: 'idx_contatos_user', columns: {#userId})
class Contatos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().unique()();
  TextColumn get ownerId => text()();
  TextColumn get nome => text()();
  TextColumn get telefone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get userId => text().nullable()();
}

@TableIndex(name: 'idx_categoria_transacoes_user', columns: {#userId})
class CategoriaTransacoes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().unique()();
  TextColumn get nome => text()();
  TextColumn get icone => text().nullable()();
  TextColumn get corHex => text()();
  TextColumn get userId => text()();
}

@TableIndex(name: 'idx_cartoes_user', columns: {#userId})
@TableIndex(name: 'idx_cartoes_arquivado', columns: {#arquivado})
class CartoesCredito extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().unique()();
  TextColumn get userId => text()();
  TextColumn get nome => text()();
  TextColumn get modoFechamento =>
      text().withDefault(const Constant('dias_antes'))();
  IntColumn get diaFechamento => integer().withDefault(const Constant(7))();
  IntColumn get diaVencimento => integer().withDefault(const Constant(10))();
  RealColumn get limite => real().nullable()();
  TextColumn get contaPagamentoId => text().nullable()();
  TextColumn get corHex => text().nullable()();
  BoolColumn get arquivado => boolean().withDefault(const Constant(false))();
}

@TableIndex(name: 'idx_faturas_user', columns: {#userId})
@TableIndex(name: 'idx_faturas_cartao', columns: {#cartaoId})
@TableIndex(name: 'idx_faturas_ano_mes', columns: {#ano, #mes})
class Faturas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().unique()();
  TextColumn get userId => text()();
  TextColumn get cartaoId => text()();
  IntColumn get ano => integer()();
  IntColumn get mes => integer()();
  DateTimeColumn get dataFechamento => dateTime()();
  DateTimeColumn get dataVencimento => dateTime()();
  TextColumn get status => text().withDefault(const Constant('aberta'))();
  RealColumn get valorTotal => real().withDefault(const Constant(0.0))();
  RealColumn get valorPago => real().withDefault(const Constant(0.0))();
}

@TableIndex(name: 'idx_transacao_competencia', columns: {#dataCompetencia})
@TableIndex(name: 'idx_transacao_conta', columns: {#contaId})
@TableIndex(name: 'idx_transacao_conta_destino', columns: {#contaDestinoId})
@TableIndex(name: 'idx_transacao_categoria', columns: {#categoriaId})
@TableIndex(name: 'idx_transacao_cartao', columns: {#cartaoCreditoId})
@TableIndex(name: 'idx_transacao_fatura', columns: {#faturaId})
class Transacaos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().unique()();
  TextColumn get descricao => text()();
  RealColumn get valor => real()();
  TextColumn get tipo => text()();
  DateTimeColumn get dataCompetencia => dateTime()();
  DateTimeColumn get dataCompra => dateTime().nullable()();
  BoolColumn get consolidada => boolean().withDefault(const Constant(false))();
  TextColumn get contaId => text().nullable()();
  TextColumn get contaDestinoId => text().nullable()();
  TextColumn get cartaoCreditoId => text().nullable()();
  TextColumn get faturaId => text().nullable()();
  TextColumn get categoriaId => text().nullable()();
  TextColumn get devedorContatoId => text().nullable()();
  TextColumn get credorContatoId => text().nullable()();
  TextColumn get divisoes =>
      text().map(const DivisaoConverter())(); // Embutido como JSON
  TextColumn get recorrencia => text()
      .map(const RecorrenciaConverter())
      .nullable()(); // Embutido como JSON
}

@DriftDatabase(
  tables: [
    AppSettings,
    TarefaHabitos,
    HistoricoTarefasHabitos,
    Contas,
    Contatos,
    CategoriaTransacoes,
    CartoesCredito,
    Faturas,
    Transacaos,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
      },
      onUpgrade: (m, from, to) async {
        if (from < 3) {
          try {
            await m.createTable(historicoTarefasHabitos);
          } catch (e) {
            log('Migration error for historicoTarefasHabitos: $e');
          }
          try {
            await m.createTable(contas);
          } catch (e) {
            log('Migration error for contas: $e');
          }
          try {
            await m.createTable(contatos);
          } catch (e) {
            log('Migration error for contatos: $e');
          }
          try {
            await m.createTable(categoriaTransacoes);
          } catch (e) {
            log('Migration error for categoriaTransacoes: $e');
          }
          try {
            await m.createTable(transacaos);
          } catch (e) {
            log('Migration error for transacaos: $e');
          }
        }
        if (from < 4) {
          try {
            await m.addColumn(categoriaTransacoes, categoriaTransacoes.icone);
          } catch (e) {
            log('Migration error adding icone to categoriaTransacoes: $e');
          }
        }
        if (from < 5) {
          try {
            await m.addColumn(tarefaHabitos, tarefaHabitos.arquivado);
          } catch (e) {
            log('Migration error adding arquivado to tarefaHabitos: $e');
          }
        }
        if (from < 6) {
          try {
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_transacao_competencia ON transacaos (data_competencia);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_transacao_conta ON transacaos (conta_id);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_transacao_conta_destino ON transacaos (conta_destino_id);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_transacao_categoria ON transacaos (categoria_id);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_historico_usuario ON historico_tarefas_habitos (usuario);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_historico_tarefa ON historico_tarefas_habitos (tarefa_habito_id);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_historico_created ON historico_tarefas_habitos (created_at);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_tarefa_usuario ON tarefa_habitos (usuario);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_tarefa_tipo ON tarefa_habitos (tipo);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_tarefa_arquivado ON tarefa_habitos (arquivado);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_contas_user ON contas (user_id);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_contatos_owner ON contatos (owner_id);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_contatos_user ON contatos (user_id);',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_categoria_transacoes_user ON categoria_transacoes (user_id);',
            );
          } catch (e) {
            log('Migration error creating indices: $e');
          }
        }
        if (from < 7) {
          try {
            await m.createTable(cartoesCredito);
          } catch (e) {
            log('Migration error for cartoesCredito: $e');
          }
          try {
            await m.createTable(faturas);
          } catch (e) {
            log('Migration error for faturas: $e');
          }
          for (final col in [
            transacaos.cartaoCreditoId,
            transacaos.faturaId,
            transacaos.dataCompra,
          ]) {
            try {
              await m.addColumn(transacaos, col);
            } catch (e) {
              log('Migration error adding column to transacaos: $e');
            }
          }
          for (final sql in const [
            'CREATE INDEX IF NOT EXISTS idx_cartoes_user ON cartoes_credito (user_id);',
            'CREATE INDEX IF NOT EXISTS idx_cartoes_arquivado ON cartoes_credito (arquivado);',
            'CREATE INDEX IF NOT EXISTS idx_faturas_user ON faturas (user_id);',
            'CREATE INDEX IF NOT EXISTS idx_faturas_cartao ON faturas (cartao_id);',
            'CREATE INDEX IF NOT EXISTS idx_faturas_ano_mes ON faturas (ano, mes);',
            'CREATE INDEX IF NOT EXISTS idx_transacao_cartao ON transacaos (cartao_credito_id);',
            'CREATE INDEX IF NOT EXISTS idx_transacao_fatura ON transacaos (fatura_id);',
          ]) {
            try {
              await customStatement(sql);
            } catch (e) {
              log('Migration error creating v7 index: $e');
            }
          }
        }
      },
      beforeOpen: (details) async {
        for (final sql in const [
          'ALTER TABLE categoria_transacoes ADD COLUMN icone TEXT;',
          'ALTER TABLE tarefa_habitos ADD COLUMN arquivado INTEGER NOT NULL DEFAULT 0;',
          'ALTER TABLE transacaos ADD COLUMN cartao_credito_id TEXT;',
          'ALTER TABLE transacaos ADD COLUMN fatura_id TEXT;',
          'ALTER TABLE transacaos ADD COLUMN data_compra INTEGER;',
        ]) {
          try {
            await customStatement(sql);
          } catch (_) {}
        }
        try {
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_transacao_competencia ON transacaos (data_competencia);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_transacao_conta ON transacaos (conta_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_transacao_conta_destino ON transacaos (conta_destino_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_transacao_categoria ON transacaos (categoria_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_transacao_cartao ON transacaos (cartao_credito_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_transacao_fatura ON transacaos (fatura_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_cartoes_user ON cartoes_credito (user_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_cartoes_arquivado ON cartoes_credito (arquivado);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_faturas_user ON faturas (user_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_faturas_cartao ON faturas (cartao_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_faturas_ano_mes ON faturas (ano, mes);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_historico_usuario ON historico_tarefas_habitos (usuario);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_historico_tarefa ON historico_tarefas_habitos (tarefa_habito_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_historico_created ON historico_tarefas_habitos (created_at);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_tarefa_usuario ON tarefa_habitos (usuario);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_tarefa_tipo ON tarefa_habitos (tipo);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_tarefa_arquivado ON tarefa_habitos (arquivado);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_contas_user ON contas (user_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_contatos_owner ON contatos (owner_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_contatos_user ON contatos (user_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_categoria_transacoes_user ON categoria_transacoes (user_id);',
          );
        } catch (_) {}
      },
    );
  }

  Future<String?> getSetting(String key) async {
    final query = select(appSettings)..where((s) => s.key.equals(key));
    final row = await query.getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) async {
    final query = select(appSettings)..where((s) => s.key.equals(key));
    final existing = await query.getSingleOrNull();
    if (existing != null) {
      final updateQuery = update(appSettings)..where((s) => s.key.equals(key));
      await updateQuery.write(AppSettingsCompanion(value: Value(value)));
    } else {
      await into(appSettings)
          .insert(AppSettingsCompanion.insert(key: key, value: value));
    }
  }

  Future<void> deleteSetting(String key) async {
    final query = delete(appSettings)..where((s) => s.key.equals(key));
    await query.go();
  }

  Future<void> clearAllUserData() async {
    await transaction(() async {
      await delete(transacaos).go();
      await delete(faturas).go();
      await delete(cartoesCredito).go();
      await delete(contas).go();
      await delete(contatos).go();
      await delete(categoriaTransacoes).go();
      await delete(tarefaHabitos).go();
      await delete(historicoTarefasHabitos).go();
      await (delete(appSettings)..where(
            (s) => s.key.isNotIn(const [
              'theme_mode',
              'theme_palette',
              'google_client_id',
            ]),
          ))
          .go();
    });
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'ppv_digital_db',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('/sqlite3.wasm'),
        driftWorker: Uri.parse('/drift_worker.js'),
      ),
    );
  }
}
