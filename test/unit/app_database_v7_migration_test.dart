import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ppvdigital/models/divisao_transacao_model.dart';
import 'package:ppvdigital/models/local/app_database.dart';

void main() {
  group('AppDatabase v7 - CartoesCredito, Faturas e Transacaos', () {
    test('schemaVersion é 7 e persiste CartoesCredito, Faturas e Transacaos', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      expect(db.schemaVersion, 7);

      await db.into(db.cartoesCredito).insert(
            CartoesCreditoCompanion.insert(
              remoteId: 'card_1',
              userId: 'u1',
              nome: 'Nubank',
              limite: const Value(4500.0),
              contaPagamentoId: const Value('conta_1'),
              corHex: const Value('#7CB9A8'),
            ),
          );

      final cards = await db.select(db.cartoesCredito).get();
      expect(cards.length, 1);
      expect(cards.first.nome, 'Nubank');
      expect(cards.first.modoFechamento, 'dias_antes');
      expect(cards.first.diaFechamento, 7);
      expect(cards.first.diaVencimento, 10);
      expect(cards.first.arquivado, isFalse);
      expect(cards.first.limite, 4500.0);

      await db.into(db.faturas).insert(
            FaturasCompanion.insert(
              remoteId: 'fat_1',
              userId: 'u1',
              cartaoId: 'card_1',
              ano: 2026,
              mes: 12,
              dataFechamento: DateTime(2026, 12, 3),
              dataVencimento: DateTime(2026, 12, 10),
            ),
          );

      final faturas = await db.select(db.faturas).get();
      expect(faturas.length, 1);
      expect(faturas.first.status, 'aberta');
      expect(faturas.first.valorTotal, 0.0);
      expect(faturas.first.valorPago, 0.0);

      await db.into(db.transacaos).insert(
            TransacaosCompanion.insert(
              remoteId: 'tx_1',
              descricao: 'Supermercado',
              valor: 230.0,
              tipo: 'despesa',
              dataCompetencia: DateTime(2026, 12, 10),
              cartaoCreditoId: const Value('card_1'),
              faturaId: const Value('fat_1'),
              dataCompra: Value(DateTime(2026, 11, 29)),
              divisoes: const <DivisaoTransacaoModel>[],
            ),
          );

      final txs = await db.select(db.transacaos).get();
      expect(txs.length, 1);
      expect(txs.first.cartaoCreditoId, 'card_1');
      expect(txs.first.faturaId, 'fat_1');
      expect(txs.first.dataCompra, DateTime(2026, 11, 29));
    });

    test('clearAllUserData limpa CartoesCredito e Faturas preservando preferências de tema', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await db.setSetting('theme_mode', 'dark');
      await db.setSetting('theme_palette', 'menta');
      await db.setSetting('last_financas_sync_time', '2026-12-15T00:00:00.000');

      await db.into(db.cartoesCredito).insert(
            CartoesCreditoCompanion.insert(
              remoteId: 'card_1',
              userId: 'u1',
              nome: 'Nubank',
            ),
          );
      await db.into(db.faturas).insert(
            FaturasCompanion.insert(
              remoteId: 'fat_1',
              userId: 'u1',
              cartaoId: 'card_1',
              ano: 2026,
              mes: 12,
              dataFechamento: DateTime(2026, 12, 3),
              dataVencimento: DateTime(2026, 12, 10),
            ),
          );

      await db.clearAllUserData();

      expect(await db.select(db.cartoesCredito).get(), isEmpty);
      expect(await db.select(db.faturas).get(), isEmpty);
      expect(await db.getSetting('theme_mode'), 'dark');
      expect(await db.getSetting('theme_palette'), 'menta');
      expect(await db.getSetting('last_financas_sync_time'), isNull);
    });

    test('migração de schema v6 para v7 cria tabelas/colunas e preserva transações legadas', () async {
      final executor = NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('''
            CREATE TABLE app_settings (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              key TEXT NOT NULL UNIQUE,
              value TEXT NOT NULL
            );
            CREATE TABLE tarefa_habitos (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              remote_id TEXT NOT NULL UNIQUE,
              nome TEXT NOT NULL,
              tipo TEXT NOT NULL,
              usuario TEXT NOT NULL,
              concluida INTEGER NOT NULL,
              arquivado INTEGER NOT NULL DEFAULT 0,
              agendamento INTEGER NULL,
              duration INTEGER NULL,
              metas TEXT NOT NULL
            );
            CREATE TABLE historico_tarefas_habitos (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              remote_id TEXT NOT NULL UNIQUE,
              usuario TEXT NOT NULL,
              tarefa_habito_id TEXT NOT NULL,
              created_at INTEGER NOT NULL
            );
            CREATE TABLE contas (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              remote_id TEXT NOT NULL UNIQUE,
              name TEXT NOT NULL,
              user_id TEXT NOT NULL,
              saldo_atual REAL NOT NULL
            );
            CREATE TABLE contatos (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              remote_id TEXT NOT NULL UNIQUE,
              owner_id TEXT NOT NULL,
              nome TEXT NOT NULL,
              telefone TEXT NULL,
              email TEXT NULL,
              user_id TEXT NULL
            );
            CREATE TABLE categoria_transacoes (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              remote_id TEXT NOT NULL UNIQUE,
              nome TEXT NOT NULL,
              icone TEXT NULL,
              cor_hex TEXT NOT NULL,
              user_id TEXT NOT NULL
            );
            CREATE TABLE transacaos (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              remote_id TEXT NOT NULL UNIQUE,
              descricao TEXT NOT NULL,
              valor REAL NOT NULL,
              tipo TEXT NOT NULL,
              data_competencia INTEGER NOT NULL,
              consolidada INTEGER NOT NULL DEFAULT 0,
              conta_id TEXT NULL,
              conta_destino_id TEXT NULL,
              categoria_id TEXT NULL,
              devedor_contato_id TEXT NULL,
              credor_contato_id TEXT NULL,
              divisoes TEXT NOT NULL,
              recorrencia TEXT NULL
            );
            INSERT INTO transacaos (remote_id, descricao, valor, tipo, data_competencia, consolidada, conta_id, divisoes)
            VALUES ('tx_legada', 'Aluguel', 1500.0, 'despesa', 1796860800, 1, 'conta_1', '[]');
            PRAGMA user_version = 6;
          ''');
        },
      );

      final db = AppDatabase(executor);
      addTearDown(db.close);

      final txs = await db.select(db.transacaos).get();
      expect(txs.length, 1);
      expect(txs.first.remoteId, 'tx_legada');
      expect(txs.first.descricao, 'Aluguel');
      expect(txs.first.cartaoCreditoId, isNull);
      expect(txs.first.faturaId, isNull);
      expect(txs.first.dataCompra, isNull);

      await db.into(db.cartoesCredito).insert(
            CartoesCreditoCompanion.insert(
              remoteId: 'card_pos_migracao',
              userId: 'u1',
              nome: 'Visa',
            ),
          );
      expect((await db.select(db.cartoesCredito).get()).length, 1);
    });
  });
}
