import 'dart:convert';
import 'dart:developer';

import 'package:appwrite/appwrite.dart';
import 'package:drift/drift.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/categoria_transacao_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/contato_model.dart';
import 'package:ppvdigital/models/divisao_transacao_model.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/local/app_database.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/models/transacao_recorrencia_model.dart';
import 'package:ppvdigital/repositories/financas_repository.dart';

class DriftFinancasRepository implements FinancasRepository {
  DriftFinancasRepository({
    required this.database,
    required this.remoteRepository,
  });
  final AppDatabase database;
  final FinancasRepository remoteRepository;

  bool _categoriaIconeColumnChecked = false;
  Future<void> _ensureCategoriaIconeColumnExists() async {
    if (_categoriaIconeColumnChecked) return;
    try {
      await database.customStatement(
        'ALTER TABLE categoria_transacoes ADD COLUMN icone TEXT;',
      );
    } catch (_) {}
    _categoriaIconeColumnChecked = true;
  }

  Contato toContatoRow(ContatoModel model) {
    return Contato(
      id: 0,
      remoteId: model.id,
      ownerId: model.ownerId,
      nome: model.nome,
      telefone: model.telefone,
      email: model.email,
      userId: model.userId,
    );
  }

  ContatosCompanion toContatoCompanion(ContatoModel model) {
    return ContatosCompanion.insert(
      remoteId: model.id,
      ownerId: model.ownerId,
      nome: model.nome,
      telefone: Value(model.telefone),
      email: Value(model.email),
      userId: Value(model.userId),
    );
  }

  ContatoModel toContatoDomain(Contato row) {
    return ContatoModel(
      id: row.remoteId,
      ownerId: row.ownerId,
      nome: row.nome,
      telefone: row.telefone,
      email: row.email,
      userId: row.userId,
    );
  }

  Conta toContaRow(ContaModel model) {
    return Conta(
      id: 0,
      remoteId: model.id,
      name: model.name,
      userId: model.userId,
      saldoAtual: model.saldoAtual,
    );
  }

  ContasCompanion toContaCompanion(ContaModel model) {
    return ContasCompanion.insert(
      remoteId: model.id,
      name: model.name,
      userId: model.userId,
      saldoAtual: model.saldoAtual,
    );
  }

  ContaModel toContaDomain(Conta row) {
    return ContaModel(
      id: row.remoteId,
      name: row.name,
      userId: row.userId,
      saldoAtual: row.saldoAtual,
    );
  }

  CategoriaTransacoe toCategoriaRow(CategoriaTransacaoModel model) {
    return CategoriaTransacoe(
      id: 0,
      remoteId: model.id,
      nome: model.name,
      icone: model.icone,
      corHex: model.cor?.toHex() ?? '#ffffff',
      userId: model.userId,
    );
  }

  CategoriaTransacoesCompanion toCategoriaCompanion(
    CategoriaTransacaoModel model,
  ) {
    return CategoriaTransacoesCompanion.insert(
      remoteId: model.id,
      nome: model.name,
      icone: Value(model.icone),
      corHex: model.cor?.toHex() ?? '#ffffff',
      userId: model.userId,
    );
  }

  CategoriaTransacaoModel toCategoriaDomain(CategoriaTransacoe row) {
    return CategoriaTransacaoModel(
      id: row.remoteId,
      name: row.nome,
      icone: row.icone,
      cor: HexColor.fromHex(row.corHex),
      userId: row.userId,
    );
  }

  CartoesCreditoCompanion toCartaoCompanion(CartaoCreditoModel model) {
    return CartoesCreditoCompanion.insert(
      remoteId: model.id,
      userId: model.userId,
      nome: model.nome,
      modoFechamento: Value(model.modoFechamento),
      diaFechamento: Value(model.diaFechamento),
      diaVencimento: Value(model.diaVencimento),
      limite: Value(model.limite),
      contaPagamentoId: Value(model.contaPagamentoId),
      corHex: Value(model.corHex),
      arquivado: Value(model.arquivado),
    );
  }

  CartaoCreditoModel toCartaoDomain(CartoesCreditoData row) {
    return CartaoCreditoModel(
      id: row.remoteId,
      userId: row.userId,
      nome: row.nome,
      modoFechamento: row.modoFechamento,
      diaFechamento: row.diaFechamento,
      diaVencimento: row.diaVencimento,
      limite: row.limite,
      contaPagamentoId: row.contaPagamentoId,
      corHex: row.corHex,
      arquivado: row.arquivado,
    );
  }

  FaturasCompanion toFaturaCompanion(FaturaModel model) {
    return FaturasCompanion.insert(
      remoteId: model.id,
      userId: model.userId,
      cartaoId: model.cartaoId,
      ano: model.ano,
      mes: model.mes,
      dataFechamento: model.dataFechamento,
      dataVencimento: model.dataVencimento,
      status: Value(model.status),
      valorTotal: Value(model.valorTotal),
      valorPago: Value(model.valorPago),
    );
  }

  FaturaModel toFaturaDomain(Fatura row) {
    return FaturaModel(
      id: row.remoteId,
      userId: row.userId,
      cartaoId: row.cartaoId,
      ano: row.ano,
      mes: row.mes,
      dataFechamento: row.dataFechamento,
      dataVencimento: row.dataVencimento,
      status: row.status,
      valorTotal: row.valorTotal,
      valorPago: row.valorPago,
    );
  }

  TransacaosCompanion toTransacaoCompanion(TransacaoModel model) {
    return TransacaosCompanion.insert(
      remoteId: model.id,
      descricao: model.descricao,
      valor: model.valor,
      tipo: model.tipo,
      dataCompetencia: model.dataCompetencia,
      dataCompra: Value(model.dataCompra),
      consolidada: Value(model.consolidada),
      contaId: Value(model.conta?.id),
      contaDestinoId: Value(model.contaDestino?.id),
      cartaoCreditoId: Value(model.cartaoCredito?.id),
      faturaId: Value(model.fatura?.id),
      categoriaId: Value(model.categoria?.id),
      devedorContatoId: Value(model.devedorContato?.id),
      credorContatoId: Value(model.credorContato?.id),
      divisoes: model.divisoes,
      recorrencia: Value(model.recorrencia),
    );
  }

  TransacaoModel toTransacaoDomain(
    Transacao row, {
    required Map<String, ContaModel> contasMap,
    required Map<String, ContatoModel> contatosMap,
    required Map<String, CategoriaTransacaoModel> categoriasMap,
    Map<String, CartaoCreditoModel> cartoesMap = const {},
    Map<String, FaturaModel> faturasMap = const {},
  }) {
    CartaoCreditoModel? resolvedCartao;
    if (row.cartaoCreditoId != null && row.cartaoCreditoId!.isNotEmpty) {
      resolvedCartao =
          cartoesMap[row.cartaoCreditoId] ??
          CartaoCreditoModel(
            id: row.cartaoCreditoId!,
            userId: '',
            nome: '',
          );
    }

    FaturaModel? resolvedFatura;
    if (row.faturaId != null && row.faturaId!.isNotEmpty) {
      resolvedFatura =
          faturasMap[row.faturaId] ??
          FaturaModel(
            id: row.faturaId!,
            userId: '',
            cartaoId: row.cartaoCreditoId ?? '',
            ano: row.dataCompetencia.year,
            mes: row.dataCompetencia.month,
            dataFechamento: row.dataCompetencia,
            dataVencimento: row.dataCompetencia,
          );
    }

    return TransacaoModel(
      id: row.remoteId,
      descricao: row.descricao,
      valor: row.valor,
      tipo: row.tipo,
      dataCompetencia: row.dataCompetencia,
      dataCompra: row.dataCompra,
      consolidada: row.consolidada,
      conta: row.contaId != null ? contasMap[row.contaId] : null,
      contaDestino: row.contaDestinoId != null
          ? contasMap[row.contaDestinoId]
          : null,
      cartaoCredito: resolvedCartao,
      fatura: resolvedFatura,
      categoria: row.categoriaId != null
          ? categoriasMap[row.categoriaId]
          : null,
      devedorContato: row.devedorContatoId != null
          ? contatosMap[row.devedorContatoId]
          : null,
      credorContato: row.credorContatoId != null
          ? contatosMap[row.credorContatoId]
          : null,
      recorrencia: row.recorrencia,
      divisoes: row.divisoes
          .map((d) => d.copyWith(transacaoId: row.remoteId))
          .toList(),
    );
  }

  @override
  Future<List<ContatoModel>> getContatos({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    final localQuery = database.select(database.contatos)
      ..where((c) => c.ownerId.equals(usuarioId));
    final local = await localQuery.get();
    final localList = local.map(toContatoDomain).toList();

    if (forceLocal) {
      return localList;
    }

    await flushPendingSyncs();

    try {
      final remote = await remoteRepository.getContatos(
        usuarioId: usuarioId,
        lastSyncedAt: lastSyncedAt,
      );
      if (remote.isNotEmpty || lastSyncedAt == null) {
        await database.transaction(() async {
          if (lastSyncedAt == null) {
            final deleteQuery = database.delete(database.contatos)
              ..where((c) => c.ownerId.equals(usuarioId));
            await deleteQuery.go();
          }

          for (final item in remote) {
            await _upsertContato(item);
          }
        });
      }
      if (lastSyncedAt != null) {
        final fullRemote =
            await remoteRepository.getContatos(usuarioId: usuarioId);
        final remoteIds = fullRemote.map((c) => c.id).toSet();
        final pendingIds = await _getPendingIds();
        final localRows = await localQuery.get();
        for (final row in localRows) {
          if (!remoteIds.contains(row.remoteId) &&
              !pendingIds.contains(row.remoteId)) {
            await (database.delete(database.contatos)
                  ..where((c) => c.remoteId.equals(row.remoteId)))
                .go();
          }
        }
      }
      return (await localQuery.get()).map(toContatoDomain).toList();
    } catch (e) {
      log('Offline contatos load fallback: $e');
      return local.map(toContatoDomain).toList();
    }
  }

  @override
  Future<ContatoModel> createContato({
    required String ownerId,
    required String nome,
    String? email,
    String? userId,
  }) async {
    final result = await remoteRepository.createContato(
      ownerId: ownerId,
      nome: nome,
      email: email,
      userId: userId,
    );
    await database.into(database.contatos).insert(toContatoCompanion(result));
    return result;
  }

  @override
  Future<List<ContaModel>> getContas({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    final localQuery = database.select(database.contas)
      ..where((c) => c.userId.equals(usuarioId));
    final local = await localQuery.get();
    final localList = local.map(toContaDomain).toList();

    if (forceLocal) {
      return localList;
    }

    await flushPendingSyncs();

    try {
      final remote = await remoteRepository.getContas(
        usuarioId: usuarioId,
        lastSyncedAt: lastSyncedAt,
      );
      if (remote.isNotEmpty || lastSyncedAt == null) {
        await database.transaction(() async {
          if (lastSyncedAt == null) {
            final deleteQuery = database.delete(database.contas)
              ..where((c) => c.userId.equals(usuarioId));
            await deleteQuery.go();
          }

          for (final item in remote) {
            await _upsertConta(item);
          }
        });
      }
      if (lastSyncedAt != null) {
        final fullRemote = await remoteRepository.getContas(usuarioId: usuarioId);
        final remoteIds = fullRemote.map((c) => c.id).toSet();
        final pendingIds = await _getPendingIds();
        final localRows = await localQuery.get();
        for (final row in localRows) {
          if (!remoteIds.contains(row.remoteId) &&
              !pendingIds.contains(row.remoteId)) {
            await (database.delete(database.contas)
                  ..where((c) => c.remoteId.equals(row.remoteId)))
                .go();
          }
        }
      }
      return (await localQuery.get()).map(toContaDomain).toList();
    } catch (e) {
      log('Offline contas load fallback: $e');
      return local.map(toContaDomain).toList();
    }
  }

  @override
  Future<bool> createConta({
    required String name,
    required double saldoInicial,
    required String usuarioId,
  }) async {
    final success = await remoteRepository.createConta(
      name: name,
      saldoInicial: saldoInicial,
      usuarioId: usuarioId,
    );
    return success;
  }

  @override
  Future<bool> updateConta({
    required String id,
    required String name,
    required double saldoAtual,
  }) async {
    final localQuery = database.select(database.contas)
      ..where((c) => c.remoteId.equals(id));
    final local = await localQuery.getSingleOrNull();

    if (local != null) {
      final updateQuery = database.update(database.contas)
        ..where((c) => c.remoteId.equals(id));
      await updateQuery.write(
        ContasCompanion(name: Value(name), saldoAtual: Value(saldoAtual)),
      );
    }

    await _addPendingSync({
      'actionType': 'updateConta',
      'id': id,
      'name': name,
      'saldoAtual': saldoAtual,
    });

    try {
      await remoteRepository.updateConta(
        id: id,
        name: name,
        saldoAtual: saldoAtual,
      );
      final syncs = await _getPendingSyncs();
      syncs.removeWhere(
        (item) =>
            item['actionType'] == 'updateConta' &&
            item['id'] == id &&
            item['name'] == name &&
            item['saldoAtual'] == saldoAtual,
      );
      await _savePendingSyncs(syncs);
      return true;
    } catch (e) {
      log('Remote update account failed: $e. Saved to offline queue.');
      return true;
    }
  }

  @override
  Future<bool> deleteConta({required String id}) async {
    final localQuery = database.select(database.contas)
      ..where((c) => c.remoteId.equals(id));
    final local = await localQuery.getSingleOrNull();

    if (local != null) {
      final deleteQuery = database.delete(database.contas)
        ..where((c) => c.remoteId.equals(id));
      await deleteQuery.go();
    }

    try {
      return await remoteRepository.deleteConta(id: id);
    } catch (e) {
      log('Remote delete account failed: $e');
      rethrow;
    }
  }

  @override
  Future<List<CartaoCreditoModel>> getCartoes({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    final localQuery = database.select(database.cartoesCredito)
      ..where((c) => c.userId.equals(usuarioId));
    final local = await localQuery.get();
    final localList = local.map(toCartaoDomain).toList();

    if (forceLocal) {
      return localList;
    }

    await flushPendingSyncs();

    try {
      final remote = await remoteRepository.getCartoes(
        usuarioId: usuarioId,
        lastSyncedAt: lastSyncedAt,
      );
      if (remote.isNotEmpty || lastSyncedAt == null) {
        await database.transaction(() async {
          if (lastSyncedAt == null) {
            await (database.delete(database.cartoesCredito)
                  ..where((c) => c.userId.equals(usuarioId)))
                .go();
          }
          for (final item in remote) {
            await _upsertCartao(item);
          }
        });
      }
      if (lastSyncedAt != null) {
        final fullRemote =
            await remoteRepository.getCartoes(usuarioId: usuarioId);
        final remoteIds = fullRemote.map((c) => c.id).toSet();
        final pendingIds = await _getPendingIds();
        final localRows = await localQuery.get();
        for (final row in localRows) {
          if (!remoteIds.contains(row.remoteId) &&
              !pendingIds.contains(row.remoteId)) {
            await (database.delete(database.cartoesCredito)
                  ..where((c) => c.remoteId.equals(row.remoteId)))
                .go();
          }
        }
      }
      return (await localQuery.get()).map(toCartaoDomain).toList();
    } catch (e) {
      log('Offline cartoes load fallback: $e');
      return localList;
    }
  }

  @override
  Future<CartaoCreditoModel?> createCartao({
    required CartaoCreditoModel cartao,
  }) async {
    final created = await remoteRepository.createCartao(cartao: cartao);
    if (created != null) {
      await _upsertCartao(created);
    }
    return created;
  }

  @override
  Future<bool> updateCartao({required CartaoCreditoModel cartao}) async {
    await _upsertCartao(cartao);

    final pendingItem = {
      'actionType': 'updateCartao',
      'id': cartao.id,
      'cartao': cartao.toMap(),
    };
    await _addPendingSync(pendingItem);

    try {
      await remoteRepository.updateCartao(cartao: cartao);
      final syncs = await _getPendingSyncs();
      syncs.removeWhere(
        (item) =>
            item['actionType'] == 'updateCartao' && item['id'] == cartao.id,
      );
      await _savePendingSyncs(syncs);
      return true;
    } catch (e) {
      log('Remote update cartao failed: $e. Saved to offline queue.');
      return true;
    }
  }

  @override
  Future<bool> deleteCartao({required String id}) async {
    await (database.delete(database.cartoesCredito)
          ..where((c) => c.remoteId.equals(id)))
        .go();
    try {
      return await remoteRepository.deleteCartao(id: id);
    } catch (e) {
      log('Remote delete cartao failed: $e');
      rethrow;
    }
  }

  @override
  Future<List<FaturaModel>> getFaturas({
    required String usuarioId,
    String? cartaoId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    final localQuery = database.select(database.faturas)
      ..where((f) {
        final userMatch = f.userId.equals(usuarioId);
        if (cartaoId != null && cartaoId.isNotEmpty) {
          return userMatch & f.cartaoId.equals(cartaoId);
        }
        return userMatch;
      });
    final local = await localQuery.get();
    final localList = local.map(toFaturaDomain).toList();

    if (forceLocal) {
      return localList;
    }

    await flushPendingSyncs();

    try {
      final remote = await remoteRepository.getFaturas(
        usuarioId: usuarioId,
        cartaoId: cartaoId,
        lastSyncedAt: lastSyncedAt,
      );
      if (remote.isNotEmpty || lastSyncedAt == null) {
        final Map<String, String> existingCartaoByFaturaId = {
          for (final row in local)
            if (row.cartaoId.isNotEmpty) row.remoteId: row.cartaoId,
        };
        await database.transaction(() async {
          if (lastSyncedAt == null) {
            final delQuery = database.delete(database.faturas)
              ..where((f) {
                final userMatch = f.userId.equals(usuarioId);
                if (cartaoId != null && cartaoId.isNotEmpty) {
                  return userMatch & f.cartaoId.equals(cartaoId);
                }
                return userMatch;
              });
            await delQuery.go();
          }
          for (final item in remote) {
            final resolvedItem =
                (item.cartaoId.isEmpty &&
                    existingCartaoByFaturaId.containsKey(item.id))
                ? item.copyWith(cartaoId: existingCartaoByFaturaId[item.id])
                : item;
            await _upsertFatura(resolvedItem);
          }
        });
      }
      if (lastSyncedAt != null) {
        final fullRemote = await remoteRepository.getFaturas(
          usuarioId: usuarioId,
          cartaoId: cartaoId,
        );
        final remoteIds = fullRemote.map((f) => f.id).toSet();
        final pendingIds = await _getPendingIds();
        final localRows = await localQuery.get();
        for (final row in localRows) {
          if (!remoteIds.contains(row.remoteId) &&
              !pendingIds.contains(row.remoteId)) {
            await (database.delete(database.faturas)
                  ..where((f) => f.remoteId.equals(row.remoteId)))
                .go();
          }
        }
      }
      return (await localQuery.get()).map(toFaturaDomain).toList();
    } catch (e) {
      log('Offline faturas load fallback: $e');
      return localList;
    }
  }

  @override
  Future<FaturaModel?> createFatura({required FaturaModel fatura}) async {
    final created = await remoteRepository.createFatura(fatura: fatura);
    if (created != null) {
      final resolved = created.cartaoId.isNotEmpty
          ? created
          : created.copyWith(cartaoId: fatura.cartaoId);
      await _upsertFatura(resolved);
      return resolved;
    }
    return null;
  }

  @override
  Future<bool> updateFatura({required FaturaModel fatura}) async {
    await _upsertFatura(fatura);

    final pendingItem = {
      'actionType': 'updateFatura',
      'id': fatura.id,
      'fatura': fatura.toMap(),
    };
    await _addPendingSync(pendingItem);

    try {
      await remoteRepository.updateFatura(fatura: fatura);
      final syncs = await _getPendingSyncs();
      syncs.removeWhere(
        (item) =>
            item['actionType'] == 'updateFatura' && item['id'] == fatura.id,
      );
      await _savePendingSyncs(syncs);
      return true;
    } catch (e) {
      log('Remote update fatura failed: $e. Saved to offline queue.');
      return true;
    }
  }

  @override
  Future<bool> deleteFatura({required String id}) async {
    await (database.delete(database.faturas)
          ..where((f) => f.remoteId.equals(id)))
        .go();
    try {
      return await remoteRepository.deleteFatura(id: id);
    } catch (e) {
      log('Remote delete fatura failed: $e');
      rethrow;
    }
  }

  @override
  Future<List<CategoriaTransacaoModel>> getCategorias({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    await _ensureCategoriaIconeColumnExists();
    final localQuery = database.select(database.categoriaTransacoes)
      ..where((c) => c.userId.equals(usuarioId));
    final local = await localQuery.get();
    final localList = local.map(toCategoriaDomain).toList();

    if (forceLocal) {
      return localList;
    }

    await flushPendingSyncs();

    try {
      final remote = await remoteRepository.getCategorias(
        usuarioId: usuarioId,
        lastSyncedAt: lastSyncedAt,
      );
      if (remote.isNotEmpty || lastSyncedAt == null) {
        await database.transaction(() async {
          if (lastSyncedAt == null) {
            final deleteQuery = database.delete(database.categoriaTransacoes)
              ..where((c) => c.userId.equals(usuarioId));
            await deleteQuery.go();
          }

          for (final item in remote) {
            await _upsertCategoria(item);
          }
        });
      }
      if (lastSyncedAt != null) {
        final fullRemote =
            await remoteRepository.getCategorias(usuarioId: usuarioId);
        final remoteIds = fullRemote.map((c) => c.id).toSet();
        final pendingIds = await _getPendingIds();
        final localRows = await localQuery.get();
        for (final row in localRows) {
          if (!remoteIds.contains(row.remoteId) &&
              !pendingIds.contains(row.remoteId)) {
            await (database.delete(database.categoriaTransacoes)
                  ..where((c) => c.remoteId.equals(row.remoteId)))
                .go();
          }
        }
      }
      return (await localQuery.get()).map(toCategoriaDomain).toList();
    } catch (e) {
      log('Offline categorias load fallback: $e');
      return local.map(toCategoriaDomain).toList();
    }
  }

  @override
  Future<bool> createCategoria({
    required String name,
    String? icone,
    required String hexColor,
    required String usuarioId,
  }) async {
    return await remoteRepository.createCategoria(
      name: name,
      icone: icone,
      hexColor: hexColor,
      usuarioId: usuarioId,
    );
  }

  @override
  Future<bool> updateCategoria({
    required String id,
    required String name,
    String? icone,
    required String hexColor,
  }) async {
    await _ensureCategoriaIconeColumnExists();
    try {
      final localQuery = database.select(database.categoriaTransacoes)
        ..where((c) => c.remoteId.equals(id));
      final local = await localQuery.getSingleOrNull();

      if (local != null) {
        final updateQuery = database.update(database.categoriaTransacoes)
          ..where((c) => c.remoteId.equals(id));
        await updateQuery.write(
          CategoriaTransacoesCompanion(
            nome: Value(name),
            icone: Value(icone),
            corHex: Value(hexColor),
          ),
        );
      }
    } catch (e) {
      log('Local update category failed: $e');
    }

    try {
      return await remoteRepository.updateCategoria(
        id: id,
        name: name,
        icone: icone,
        hexColor: hexColor,
      );
    } catch (e) {
      log('Remote update category failed: $e');
      rethrow;
    }
  }

  @override
  Future<bool> deleteCategoria({required String id}) async {
    final localQuery = database.select(database.categoriaTransacoes)
      ..where((c) => c.remoteId.equals(id));
    final local = await localQuery.getSingleOrNull();

    if (local != null) {
      final deleteQuery = database.delete(database.categoriaTransacoes)
        ..where((c) => c.remoteId.equals(id));
      await deleteQuery.go();
    }

    try {
      return await remoteRepository.deleteCategoria(id: id);
    } catch (e) {
      log('Remote delete category failed: $e');
      rethrow;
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
    final localContas = await (database.select(database.contas)
          ..where((c) => c.userId.equals(usuarioId)))
        .get();
    final userContaIds = localContas.map((c) => c.remoteId).toSet();

    final localCartoes = await (database.select(database.cartoesCredito)
          ..where((c) => c.userId.equals(usuarioId)))
        .get();
    final userCartaoIds = localCartoes.map((c) => c.remoteId).toSet();

    final localFaturas = await (database.select(database.faturas)
          ..where((f) => f.userId.equals(usuarioId)))
        .get();

    final bool noExplicitScope = contaIds.isEmpty && cartaoIds.isEmpty;
    final List<String> effectiveContaIds = noExplicitScope
        ? userContaIds.toList()
        : (userContaIds.isNotEmpty
            ? contaIds.where((id) => userContaIds.contains(id)).toList()
            : contaIds);
    final List<String> effectiveCartaoIds = noExplicitScope
        ? userCartaoIds.toList()
        : (userCartaoIds.isNotEmpty
            ? cartaoIds.where((id) => userCartaoIds.contains(id)).toList()
            : cartaoIds);

    // If explicit scopes were requested by caller, but none belong to the user, return empty
    if (!noExplicitScope &&
        effectiveContaIds.isEmpty &&
        effectiveCartaoIds.isEmpty) {
      return [];
    }

    final localContatos = await database.select(database.contatos).get();
    final localCategorias = await database
        .select(database.categoriaTransacoes)
        .get();

    final contasMap = {
      for (final c in localContas) c.remoteId: toContaDomain(c),
    };
    final cartoesMap = {
      for (final c in localCartoes) c.remoteId: toCartaoDomain(c),
    };
    final faturasMap = {
      for (final f in localFaturas) f.remoteId: toFaturaDomain(f),
    };
    final contatosMap = {
      for (final c in localContatos) c.remoteId: toContatoDomain(c),
    };
    final categoriasMap = {
      for (final c in localCategorias) c.remoteId: toCategoriaDomain(c),
    };

    Expression<bool> buildScopeExpr(Transacaos t) {
      Expression<bool>? expr;
      if (effectiveContaIds.isNotEmpty) {
        expr =
            t.contaId.isIn(effectiveContaIds) |
            t.contaDestinoId.isIn(effectiveContaIds);
      }
      if (effectiveCartaoIds.isNotEmpty) {
        final cartaoExpr = t.cartaoCreditoId.isIn(effectiveCartaoIds);
        expr = expr == null ? cartaoExpr : (expr | cartaoExpr);
      }
      return expr ?? const Constant(true);
    }

    final localQuery = database.select(database.transacaos);
    if (effectiveContaIds.isNotEmpty || effectiveCartaoIds.isNotEmpty) {
      localQuery.where(buildScopeExpr);
    }

    if (targetMonth != null) {
      final firstDayOfMonth = DateTime(targetMonth.year, targetMonth.month);
      final lastDayOfMonth = DateTime(
        targetMonth.year,
        targetMonth.month + 1,
      ).subtract(const Duration(milliseconds: 1));
      localQuery.where(
        (t) =>
            t.dataCompetencia.isBiggerThanValue(
              firstDayOfMonth.subtract(const Duration(seconds: 1)),
            ) &
            t.dataCompetencia.isSmallerThanValue(
              lastDayOfMonth.add(const Duration(seconds: 1)),
            ),
      );
    } else if (beforeDate != null) {
      localQuery.where((t) => t.dataCompetencia.isSmallerThanValue(beforeDate));
    }

    final localTrans = await localQuery.get();
    final localList = localTrans
        .map(
          (t) => toTransacaoDomain(
            t,
            contasMap: contasMap,
            contatosMap: contatosMap,
            categoriasMap: categoriasMap,
            cartoesMap: cartoesMap,
            faturasMap: faturasMap,
          ),
        )
        .toList();

    if (forceLocal) {
      return localList;
    }

    await flushPendingSyncs();

    try {
      final remote = await remoteRepository.getTransacoes(
        usuarioId: usuarioId,
        contaIds: effectiveContaIds,
        cartaoIds: effectiveCartaoIds,
        targetMonth: targetMonth,
        beforeDate: beforeDate,
        lastSyncedAt: lastSyncedAt,
      );

      if (remote.isNotEmpty || lastSyncedAt == null) {
        await database.transaction(() async {
          if (lastSyncedAt == null) {
            final deleteQuery = database.delete(database.transacaos);
            if (effectiveContaIds.isNotEmpty || effectiveCartaoIds.isNotEmpty) {
              deleteQuery.where(buildScopeExpr);
            }
            if (targetMonth != null) {
              final firstDayOfMonth = DateTime(
                targetMonth.year,
                targetMonth.month,
              );
              final lastDayOfMonth = DateTime(
                targetMonth.year,
                targetMonth.month + 1,
              ).subtract(const Duration(milliseconds: 1));
              deleteQuery.where(
                (t) =>
                    t.dataCompetencia.isBiggerThanValue(
                      firstDayOfMonth.subtract(const Duration(seconds: 1)),
                    ) &
                    t.dataCompetencia.isSmallerThanValue(
                      lastDayOfMonth.add(const Duration(seconds: 1)),
                    ),
              );
            } else if (beforeDate != null) {
              deleteQuery.where(
                (t) => t.dataCompetencia.isSmallerThanValue(beforeDate),
              );
            }
            await deleteQuery.go();
          }

          for (final item in remote) {
            await _upsertTransacao(item);
          }
        });
      }

      if (lastSyncedAt != null && (targetMonth != null || beforeDate != null)) {
        final activeIds = await remoteRepository.getActiveTransacaoIdsInMonth(
          usuarioId: usuarioId,
          contaIds: effectiveContaIds,
          cartaoIds: effectiveCartaoIds,
          targetMonth: targetMonth,
          beforeDate: beforeDate,
        );
        final pendingIds = await _getPendingIds();

        final scopeQuery = database.select(database.transacaos);
        if (effectiveContaIds.isNotEmpty || effectiveCartaoIds.isNotEmpty) {
          scopeQuery.where(buildScopeExpr);
        }
        if (targetMonth != null) {
          final firstDayOfMonth = DateTime(targetMonth.year, targetMonth.month);
          final lastDayOfMonth = DateTime(
            targetMonth.year,
            targetMonth.month + 1,
          ).subtract(const Duration(milliseconds: 1));
          scopeQuery.where(
            (t) =>
                t.dataCompetencia.isBiggerThanValue(
                  firstDayOfMonth.subtract(const Duration(seconds: 1)),
                ) &
                t.dataCompetencia.isSmallerThanValue(
                  lastDayOfMonth.add(const Duration(seconds: 1)),
                ),
          );
        } else if (beforeDate != null) {
          scopeQuery.where(
            (t) => t.dataCompetencia.isSmallerThanValue(beforeDate),
          );
        }

        final localRowsInScope = await scopeQuery.get();
        for (final row in localRowsInScope) {
          if (!activeIds.contains(row.remoteId) &&
              !pendingIds.contains(row.remoteId)) {
            await (database.delete(database.transacaos)
                  ..where((t) => t.remoteId.equals(row.remoteId)))
                .go();
          }
        }
      }

      final updatedLocalTrans = await localQuery.get();
      return updatedLocalTrans
          .map(
            (t) => toTransacaoDomain(
              t,
              contasMap: contasMap,
              contatosMap: contatosMap,
              categoriasMap: categoriasMap,
              cartoesMap: cartoesMap,
              faturasMap: faturasMap,
            ),
          )
          .toList();
    } catch (e) {
      log('Offline transactions load fallback: $e');
      return localList;
    }
  }

  @override
  Future<Set<String>> getActiveTransacaoIdsInMonth({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
  }) async {
    try {
      return await remoteRepository.getActiveTransacaoIdsInMonth(
        usuarioId: usuarioId,
        contaIds: contaIds,
        cartaoIds: cartaoIds,
        targetMonth: targetMonth,
        beforeDate: beforeDate,
      );
    } catch (_) {
      return {};
    }
  }

  @override
  Future<List<TransacaoModel>> getRecurrenceSeries({
    required String recurrenceId,
  }) async {
    try {
      return await remoteRepository.getRecurrenceSeries(
        recurrenceId: recurrenceId,
      );
    } catch (e) {
      log('Offline recurrence series load fallback: $e');
      final localContas = await database.select(database.contas).get();
      final localCartoes = await database.select(database.cartoesCredito).get();
      final localFaturas = await database.select(database.faturas).get();
      final localContatos = await database.select(database.contatos).get();
      final localCategorias = await database
          .select(database.categoriaTransacoes)
          .get();

      final contasMap = {
        for (final c in localContas) c.remoteId: toContaDomain(c),
      };
      final cartoesMap = {
        for (final c in localCartoes) c.remoteId: toCartaoDomain(c),
      };
      final faturasMap = {
        for (final f in localFaturas) f.remoteId: toFaturaDomain(f),
      };
      final contatosMap = {
        for (final c in localContatos) c.remoteId: toContatoDomain(c),
      };
      final categoriasMap = {
        for (final c in localCategorias) c.remoteId: toCategoriaDomain(c),
      };

      final allTrans = await database.select(database.transacaos).get();
      final localTrans = allTrans
          .where((t) => t.recorrencia?.id == recurrenceId)
          .toList();

      return localTrans
          .map(
            (t) => toTransacaoDomain(
              t,
              contasMap: contasMap,
              contatosMap: contatosMap,
              categoriasMap: categoriasMap,
              cartoesMap: cartoesMap,
              faturasMap: faturasMap,
            ),
          )
          .toList();
    }
  }

  @override
  Future<List<DivisaoTransacaoModel>> getDivisoes({
    required List<String> contatoResponsavelIds,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    if (forceLocal) {
      return [];
    }
    try {
      return await remoteRepository.getDivisoes(
        contatoResponsavelIds: contatoResponsavelIds,
        lastSyncedAt: lastSyncedAt,
      );
    } catch (e) {
      log('Offline divisions fetch: $e');
      return [];
    }
  }

  @override
  Future<String> createRecorrenciaRow({
    required String tipoRecorrencia,
    required int frequencia,
    int? totalParcelas,
    int? parcelaInicio,
    DateTime? fimRecorrencia,
  }) async {
    return await remoteRepository.createRecorrenciaRow(
      tipoRecorrencia: tipoRecorrencia,
      frequencia: frequencia,
      totalParcelas: totalParcelas,
      parcelaInicio: parcelaInicio,
      fimRecorrencia: fimRecorrencia,
    );
  }

  @override
  Future<void> updateAccountBalance({
    required String contaId,
    required double newSaldo,
  }) async {
    final localQuery = database.select(database.contas)
      ..where((c) => c.remoteId.equals(contaId));
    final local = await localQuery.getSingleOrNull();

    if (local != null) {
      final updateQuery = database.update(database.contas)
        ..where((c) => c.remoteId.equals(contaId));
      await updateQuery.write(ContasCompanion(saldoAtual: Value(newSaldo)));
    }

    await _addPendingSync({
      'actionType': 'updateAccountBalance',
      'contaId': contaId,
      'newSaldo': newSaldo,
    });

    try {
      await remoteRepository.updateAccountBalance(
        contaId: contaId,
        newSaldo: newSaldo,
      );
      final syncs = await _getPendingSyncs();
      syncs.removeWhere(
        (item) =>
            item['actionType'] == 'updateAccountBalance' &&
            item['contaId'] == contaId &&
            item['newSaldo'] == newSaldo,
      );
      await _savePendingSyncs(syncs);
    } catch (e) {
      log('Remote update account balance failed: $e. Saved to offline queue.');
    }
  }

  @override
  Future<void> deleteRow({
    required String tableId,
    required String rowId,
  }) async {
    // Delete locally if it is transaction
    if (tableId == Core.tableTransacoes) {
      final deleteQuery = database.delete(database.transacaos)
        ..where((t) => t.remoteId.equals(rowId));
      await deleteQuery.go();
    }

    await _addPendingSync({
      'actionType': 'deleteRow',
      'tableId': tableId,
      'rowId': rowId,
    });

    try {
      await remoteRepository.deleteRow(tableId: tableId, rowId: rowId);
      final syncs = await _getPendingSyncs();
      syncs.removeWhere(
        (item) =>
            item['actionType'] == 'deleteRow' &&
            item['tableId'] == tableId &&
            item['rowId'] == rowId,
      );
      await _savePendingSyncs(syncs);
    } catch (e) {
      log('Remote delete row failed: $e. Saved to offline queue.');
    }
  }

  @override
  Future<void> updateRow({
    required String tableId,
    required String rowId,
    required Map<String, dynamic> data,
  }) async {
    if (tableId == Core.tableContatos) {
      final updateQuery = database.update(database.contatos)
        ..where((c) => c.remoteId.equals(rowId));
      await updateQuery.write(
        ContatosCompanion(
          nome: data['nome'] != null
              ? Value(data['nome'] as String)
              : const Value.absent(),
          email: data['email'] != null
              ? Value(data['email'] as String?)
              : const Value.absent(),
          telefone: data['telefone'] != null
              ? Value(data['telefone'] as String?)
              : const Value.absent(),
        ),
      );
    }

    await _addPendingSync({
      'actionType': 'updateRow',
      'tableId': tableId,
      'rowId': rowId,
      'data': json.encode(data),
    });

    try {
      await remoteRepository.updateRow(
        tableId: tableId,
        rowId: rowId,
        data: data,
      );
      final syncs = await _getPendingSyncs();
      syncs.removeWhere(
        (item) =>
            item['actionType'] == 'updateRow' &&
            item['tableId'] == tableId &&
            item['rowId'] == rowId &&
            item['data'] == json.encode(data),
      );
      await _savePendingSyncs(syncs);
    } catch (e) {
      log('Remote update row failed: $e. Saved to offline queue.');
    }
  }

  @override
  Future<void> executeBatchOperations(
    List<Map<String, dynamic>> operations,
  ) async {
    await _applyBatchLocally(operations);

    await _addPendingSync({
      'actionType': 'executeBatchOperations',
      'operations': json.encode(operations),
    });

    try {
      await remoteRepository.executeBatchOperations(operations);
      final syncs = await _getPendingSyncs();
      syncs.removeWhere(
        (item) =>
            item['actionType'] == 'executeBatchOperations' &&
            item['operations'] == json.encode(operations),
      );
      await _savePendingSyncs(syncs);
    } catch (e) {
      log(
        'Remote execute batch operations failed: $e. Saved to offline queue.',
      );
    }
  }

  @override
  Stream<List<ContatoModel>> watchContatos({required String usuarioId}) {
    final query = database.select(database.contatos)
      ..where((c) => c.ownerId.equals(usuarioId));
    return query.watch().map((rows) => rows.map(toContatoDomain).toList());
  }

  @override
  Stream<List<ContaModel>> watchContas({required String usuarioId}) {
    final query = database.select(database.contas)
      ..where((c) => c.userId.equals(usuarioId));
    return query.watch().map((rows) => rows.map(toContaDomain).toList());
  }

  @override
  Stream<List<CartaoCreditoModel>> watchCartoes({required String usuarioId}) {
    final query = database.select(database.cartoesCredito)
      ..where((c) => c.userId.equals(usuarioId));
    return query.watch().map((rows) => rows.map(toCartaoDomain).toList());
  }

  @override
  Stream<List<FaturaModel>> watchFaturas({
    required String usuarioId,
    String? cartaoId,
  }) {
    final query = database.select(database.faturas)
      ..where((f) {
        final userMatch = f.userId.equals(usuarioId);
        if (cartaoId != null && cartaoId.isNotEmpty) {
          return userMatch & f.cartaoId.equals(cartaoId);
        }
        return userMatch;
      });
    return query.watch().map((rows) => rows.map(toFaturaDomain).toList());
  }

  @override
  Stream<List<CategoriaTransacaoModel>> watchCategorias({
    required String usuarioId,
  }) {
    final query = database.select(database.categoriaTransacoes)
      ..where((c) => c.userId.equals(usuarioId));
    return query.watch().map((rows) => rows.map(toCategoriaDomain).toList());
  }

  @override
  Stream<List<TransacaoModel>> watchTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
  }) {
    final query = database.select(database.transacaos);
    if (targetMonth != null) {
      final firstDayOfMonth = DateTime(targetMonth.year, targetMonth.month);
      final lastDayOfMonth = DateTime(
        targetMonth.year,
        targetMonth.month + 1,
      ).subtract(const Duration(milliseconds: 1));
      query.where(
        (t) =>
            t.dataCompetencia.isBiggerThanValue(
              firstDayOfMonth.subtract(const Duration(seconds: 1)),
            ) &
            t.dataCompetencia.isSmallerThanValue(
              lastDayOfMonth.add(const Duration(seconds: 1)),
            ),
      );
    }
    final stream = query.watch();
    return stream.asyncMap((localTrans) async {
      final contasQuery = database.select(database.contas);
      if (usuarioId.isNotEmpty) {
        contasQuery.where((c) => c.userId.equals(usuarioId));
      }
      final localContas = await contasQuery.get();

      final cartoesQuery = database.select(database.cartoesCredito);
      if (usuarioId.isNotEmpty) {
        cartoesQuery.where((c) => c.userId.equals(usuarioId));
      }
      final localCartoes = await cartoesQuery.get();

      final faturasQuery = database.select(database.faturas);
      if (usuarioId.isNotEmpty) {
        faturasQuery.where((f) => f.userId.equals(usuarioId));
      }
      final localFaturas = await faturasQuery.get();

      final contatosQuery = database.select(database.contatos);
      if (usuarioId.isNotEmpty) {
        contatosQuery.where((c) => c.ownerId.equals(usuarioId));
      }
      final localContatos = await contatosQuery.get();

      final categoriasQuery = database.select(database.categoriaTransacoes);
      if (usuarioId.isNotEmpty) {
        categoriasQuery.where((c) => c.userId.equals(usuarioId));
      }
      final localCategorias = await categoriasQuery.get();

      final contasMap = {
        for (final c in localContas) c.remoteId: toContaDomain(c),
      };
      final cartoesMap = {
        for (final c in localCartoes) c.remoteId: toCartaoDomain(c),
      };
      final faturasMap = {
        for (final f in localFaturas) f.remoteId: toFaturaDomain(f),
      };
      final contatosMap = {
        for (final c in localContatos) c.remoteId: toContatoDomain(c),
      };
      final categoriasMap = {
        for (final c in localCategorias) c.remoteId: toCategoriaDomain(c),
      };

      final userContaIds = localContas.map((c) => c.remoteId).toSet();
      final userCartaoIds = localCartoes.map((c) => c.remoteId).toSet();
      final bool noExplicitScope = contaIds.isEmpty && cartaoIds.isEmpty;

      final Set<String> validContaIds = noExplicitScope
          ? userContaIds
          : (userContaIds.isNotEmpty
              ? contaIds.where((id) => userContaIds.contains(id)).toSet()
              : contaIds.toSet());

      final Set<String> validCartaoIds = noExplicitScope
          ? userCartaoIds
          : (userCartaoIds.isNotEmpty
              ? cartaoIds.where((id) => userCartaoIds.contains(id)).toSet()
              : cartaoIds.toSet());

      Iterable<Transacao> filtered = localTrans;
      if (validContaIds.isNotEmpty || validCartaoIds.isNotEmpty) {
        filtered = filtered.where(
          (t) =>
              (t.contaId != null && validContaIds.contains(t.contaId)) ||
              (t.contaDestinoId != null &&
                  validContaIds.contains(t.contaDestinoId)) ||
              (t.cartaoCreditoId != null &&
                  validCartaoIds.contains(t.cartaoCreditoId)),
        );
      } else if (!noExplicitScope &&
          (userContaIds.isNotEmpty || userCartaoIds.isNotEmpty)) {
        filtered = [];
      }

      return filtered
          .map(
            (t) => toTransacaoDomain(
              t,
              contasMap: contasMap,
              contatosMap: contatosMap,
              categoriasMap: categoriasMap,
              cartoesMap: cartoesMap,
              faturasMap: faturasMap,
            ),
          )
          .toList();
    });
  }

  Future<List<Map<String, dynamic>>> _getPendingSyncs() async {
    final str = await database.getSetting('pending_financas_syncs');
    if (str == null || str.isEmpty) return [];
    final list = json.decode(str) as List;
    return list.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  Future<void> _savePendingSyncs(List<Map<String, dynamic>> syncs) async {
    final str = json.encode(syncs);
    await database.setSetting('pending_financas_syncs', str);
  }

  Future<void> _addPendingSync(Map<String, dynamic> syncItem) async {
    final syncs = await _getPendingSyncs();
    syncs.add(syncItem);
    await _savePendingSyncs(syncs);
  }

  Future<void> flushPendingSyncs() async {
    final syncs = await _getPendingSyncs();
    if (syncs.isEmpty) return;

    log('Flushing ${syncs.length} pending offline syncs for Financas...');
    final remainingSyncs = List<Map<String, dynamic>>.from(syncs);

    for (final item in syncs) {
      final actionType = item['actionType'] as String;
      try {
        if (actionType == 'executeBatchOperations') {
          final ops = List<Map<String, dynamic>>.from(
            json.decode(item['operations'] as String) as List,
          );
          await remoteRepository.executeBatchOperations(ops);
        } else if (actionType == 'updateAccountBalance') {
          final contaId = item['contaId'] as String;
          final newSaldo = item['newSaldo'] as double;
          await remoteRepository.updateAccountBalance(
            contaId: contaId,
            newSaldo: newSaldo,
          );
        } else if (actionType == 'deleteRow') {
          final tableId = item['tableId'] as String;
          final rowId = item['rowId'] as String;
          await remoteRepository.deleteRow(tableId: tableId, rowId: rowId);
        } else if (actionType == 'updateRow') {
          final tableId = item['tableId'] as String;
          final rowId = item['rowId'] as String;
          final data =
              json.decode(item['data'] as String) as Map<String, dynamic>;
          await remoteRepository.updateRow(
            tableId: tableId,
            rowId: rowId,
            data: data,
          );
        } else if (actionType == 'updateConta') {
          final id = item['id'] as String;
          final name = item['name'] as String;
          final saldoAtual = item['saldoAtual'] as double;
          await remoteRepository.updateConta(
            id: id,
            name: name,
            saldoAtual: saldoAtual,
          );
        } else if (actionType == 'updateCartao') {
          final id = item['id'] as String;
          final map = Map<String, dynamic>.from(item['cartao'] as Map);
          map[r'$id'] = id;
          await remoteRepository.updateCartao(
            cartao: CartaoCreditoModel.fromMap(map),
          );
        } else if (actionType == 'updateFatura') {
          final id = item['id'] as String;
          final map = Map<String, dynamic>.from(item['fatura'] as Map);
          map[r'$id'] = id;
          await remoteRepository.updateFatura(
            fatura: FaturaModel.fromMap(map),
          );
        }
        remainingSyncs.remove(item);
      } catch (e) {
        log('Failed to sync offline action $item: $e. Will retry later.');
        if (e is AppwriteException && (e.code == 404 || e.code == 400)) {
          log('Permanent error. Removing action from queue: $item');
          remainingSyncs.remove(item);
        }
      }
    }

    await _savePendingSyncs(remainingSyncs);
  }

  Future<void> _applyBatchLocally(List<Map<String, dynamic>> operations) async {
    await database.transaction(() async {
      final bool hasDivDeleteOps = operations.any(
        (op) =>
            op['tableId'] == Core.tableDivisaoTransacoes &&
            op['action'] == 'delete',
      );
      final Map<String, List<DivisaoTransacaoModel>> divMap = {};
      if (hasDivDeleteOps) {
        final allTx = await database.select(database.transacaos).get();
        for (final tx in allTx) {
          divMap[tx.remoteId] = List<DivisaoTransacaoModel>.from(tx.divisoes);
        }
      }

      for (final op in operations) {
        final action = op['action'] as String;
        final tableId = op['tableId'] as String;
        final rowId = op['rowId'] as String;
        final data = op['data'] as Map<String, dynamic>?;

        if (tableId == Core.tableTransacoes) {
          if (action == 'delete') {
            final deleteQuery = database.delete(database.transacaos)
              ..where((t) => t.remoteId.equals(rowId));
            await deleteQuery.go();
            divMap.remove(rowId);
          } else if (action == 'create' && data != null) {
            final model = _parseTransacaoModelFromData(rowId, data);
            await database
                .into(database.transacaos)
                .insert(
                  toTransacaoCompanion(model),
                  mode: InsertMode.insertOrReplace,
                );
            divMap[rowId] = List<DivisaoTransacaoModel>.from(model.divisoes);
          } else if (action == 'update' && data != null) {
            final companion = _mapDataToTransacaoCompanion(data);
            final updateQuery = database.update(database.transacaos)
              ..where((t) => t.remoteId.equals(rowId));
            await updateQuery.write(companion);
          }
        } else if (tableId == Core.tableCartoesCredito) {
          if (action == 'delete') {
            await (database.delete(database.cartoesCredito)
                  ..where((c) => c.remoteId.equals(rowId)))
                .go();
          } else if (action == 'create' && data != null) {
            final map = Map<String, dynamic>.from(data)..[r'$id'] = rowId;
            await _upsertCartao(CartaoCreditoModel.fromMap(map));
          } else if (action == 'update' && data != null) {
            await (database.update(database.cartoesCredito)
                  ..where((c) => c.remoteId.equals(rowId)))
                .write(_mapDataToCartaoCompanion(data));
          }
        } else if (tableId == Core.tableFaturas) {
          if (action == 'delete') {
            await (database.delete(database.faturas)
                  ..where((f) => f.remoteId.equals(rowId)))
                .go();
          } else if (action == 'create' && data != null) {
            final map = Map<String, dynamic>.from(data)..[r'$id'] = rowId;
            await _upsertFatura(FaturaModel.fromMap(map));
          } else if (action == 'update' && data != null) {
            await (database.update(database.faturas)
                  ..where((f) => f.remoteId.equals(rowId)))
                .write(_mapDataToFaturaCompanion(data));
          }
        } else if (tableId == Core.tableDivisaoTransacoes) {
          if (action == 'create' && data != null) {
            final transId = data['transacao'] as String;
            List<DivisaoTransacaoModel>? divs = divMap[transId];
            if (divs == null) {
              final query = database.select(database.transacaos)
                ..where((t) => t.remoteId.equals(transId));
              final row = await query.getSingleOrNull();
              if (row != null) {
                divs = List<DivisaoTransacaoModel>.from(row.divisoes);
                divMap[transId] = divs;
              }
            }
            if (divs != null) {
              final newDiv = DivisaoTransacaoModel(
                id: rowId,
                transacaoId: transId,
                contatoResponsavel: data['contatoResponsavel'] as String? ?? '',
                peso: (data['peso'] as num).toDouble(),
              );
              divs.add(newDiv);
              final updateQuery = database.update(database.transacaos)
                ..where((t) => t.remoteId.equals(transId));
              await updateQuery.write(
                TransacaosCompanion(divisoes: Value(divs)),
              );
            }
          } else if (action == 'delete') {
            for (final entry in divMap.entries) {
              if (entry.value.any((d) => d.id == rowId)) {
                entry.value.removeWhere((d) => d.id == rowId);
                final updateQuery = database.update(database.transacaos)
                  ..where((t) => t.remoteId.equals(entry.key));
                await updateQuery.write(
                  TransacaosCompanion(divisoes: Value(entry.value)),
                );
                break;
              }
            }
          }
        } else if (tableId == Core.tableTransacaoRecorrencias) {
          final allTx = await database.select(database.transacaos).get();
          for (final tx in allTx) {
            if (tx.recorrencia?.id == rowId) {
              if (action == 'delete') {
                final updateQuery = database.update(database.transacaos)
                  ..where((t) => t.remoteId.equals(tx.remoteId));
                await updateQuery.write(
                  const TransacaosCompanion(recorrencia: Value(null)),
                );
              } else if (action == 'update' && data != null) {
                final existingRec = tx.recorrencia!;
                final updatedRec = TransacaoRecorrenciaModel(
                  id: existingRec.id,
                  tipoRecorrencia:
                      data['tipoRecorrencia'] as String? ??
                      existingRec.tipoRecorrencia,
                  frequencia:
                      (data['frequencia'] as num?)?.toInt() ??
                      existingRec.frequencia,
                  totalParcelas: data.containsKey('totalParcelas')
                      ? (data['totalParcelas'] as num?)?.toInt()
                      : existingRec.totalParcelas,
                  parcelaInicio: data.containsKey('parcelaInicio')
                      ? (data['parcelaInicio'] as num?)?.toInt()
                      : existingRec.parcelaInicio,
                  fimRecorrencia: data.containsKey('fimRecorrencia')
                      ? (data['fimRecorrencia'] != null
                            ? DateTime.tryParse(
                                data['fimRecorrencia'] as String,
                              )
                            : null)
                      : existingRec.fimRecorrencia,
                );
                final updateQuery = database.update(database.transacaos)
                  ..where((t) => t.remoteId.equals(tx.remoteId));
                await updateQuery.write(
                  TransacaosCompanion(recorrencia: Value(updatedRec)),
                );
              }
            }
          }
        }
      }
    });
  }



  String? _extractStringId(dynamic val) {
    if (val == null) return null;
    if (val is String) return val.isEmpty ? null : val;
    if (val is Map) {
      final id = val[r'$id'] ?? val['id'];
      if (id is String && id.isNotEmpty) return id;
    }
    return null;
  }

  CartoesCreditoCompanion _mapDataToCartaoCompanion(
    Map<String, dynamic> data,
  ) {
    return CartoesCreditoCompanion(
      userId: data.containsKey('userId')
          ? Value(data['userId'] as String? ?? '')
          : const Value.absent(),
      nome: data.containsKey('nome')
          ? Value(data['nome'] as String? ?? '')
          : const Value.absent(),
      modoFechamento: data.containsKey('modoFechamento')
          ? Value(data['modoFechamento'] as String? ?? 'dias_antes')
          : const Value.absent(),
      diaFechamento: data.containsKey('diaFechamento')
          ? Value((data['diaFechamento'] as num?)?.toInt() ?? 7)
          : const Value.absent(),
      diaVencimento: data.containsKey('diaVencimento')
          ? Value((data['diaVencimento'] as num?)?.toInt() ?? 10)
          : const Value.absent(),
      limite: data.containsKey('limite')
          ? Value((data['limite'] as num?)?.toDouble())
          : const Value.absent(),
      contaPagamentoId: data.containsKey('contaPagamentoId')
          ? Value(data['contaPagamentoId'] as String?)
          : const Value.absent(),
      corHex: data.containsKey('corHex')
          ? Value(data['corHex'] as String?)
          : const Value.absent(),
      arquivado: data.containsKey('arquivado')
          ? Value(data['arquivado'] as bool? ?? false)
          : const Value.absent(),
    );
  }

  FaturasCompanion _mapDataToFaturaCompanion(Map<String, dynamic> data) {
    final String? extractedCartaoId =
        _extractStringId(data['cartaoCredito']) ??
        (data['cartaoId'] as String?);
    return FaturasCompanion(
      userId: data.containsKey('userId')
          ? Value(data['userId'] as String? ?? '')
          : const Value.absent(),
      cartaoId: (extractedCartaoId != null && extractedCartaoId.isNotEmpty)
          ? Value(extractedCartaoId)
          : const Value.absent(),
      ano: data.containsKey('ano')
          ? Value((data['ano'] as num?)?.toInt() ?? DateTime.now().year)
          : const Value.absent(),
      mes: data.containsKey('mes')
          ? Value((data['mes'] as num?)?.toInt() ?? DateTime.now().month)
          : const Value.absent(),
      dataFechamento: data.containsKey('dataFechamento')
          ? Value(
              data['dataFechamento'] is DateTime
                  ? (data['dataFechamento'] as DateTime)
                  : TransacaoModel.parseDateCompetencia(
                      data['dataFechamento']?.toString() ?? '',
                    ),
            )
          : const Value.absent(),
      dataVencimento: data.containsKey('dataVencimento')
          ? Value(
              data['dataVencimento'] is DateTime
                  ? (data['dataVencimento'] as DateTime)
                  : TransacaoModel.parseDateCompetencia(
                      data['dataVencimento']?.toString() ?? '',
                    ),
            )
          : const Value.absent(),
      status: data.containsKey('status')
          ? Value(data['status'] as String? ?? 'aberta')
          : const Value.absent(),
      valorTotal: data.containsKey('valorTotal')
          ? Value((data['valorTotal'] as num?)?.toDouble() ?? 0.0)
          : const Value.absent(),
      valorPago: data.containsKey('valorPago')
          ? Value((data['valorPago'] as num?)?.toDouble() ?? 0.0)
          : const Value.absent(),
    );
  }

  TransacaosCompanion _mapDataToTransacaoCompanion(Map<String, dynamic> data) {
    return TransacaosCompanion(
      descricao: data.containsKey('descricao')
          ? Value(data['descricao'] as String? ?? '')
          : const Value.absent(),
      valor: data.containsKey('valor')
          ? Value((data['valor'] as num?)?.toDouble() ?? 0.0)
          : const Value.absent(),
      tipo: data.containsKey('tipo')
          ? Value(data['tipo'] as String? ?? 'despesa')
          : const Value.absent(),
      dataCompetencia: data.containsKey('dataCompetencia')
          ? Value(data['dataCompetencia'] is DateTime
              ? (data['dataCompetencia'] as DateTime)
              : TransacaoModel.parseDateCompetencia(
                  data['dataCompetencia']?.toString() ?? '',
                ))
          : const Value.absent(),
      dataCompra: data.containsKey('dataCompra')
          ? Value(
              data['dataCompra'] == null
                  ? null
                  : (data['dataCompra'] is DateTime
                        ? (data['dataCompra'] as DateTime)
                        : TransacaoModel.parseDateCompetencia(
                            data['dataCompra'].toString(),
                          )),
            )
          : const Value.absent(),
      consolidada: data.containsKey('consolidada')
          ? Value(data['consolidada'] as bool? ?? false)
          : const Value.absent(),
      contaId: data.containsKey('conta')
          ? Value(_extractStringId(data['conta']))
          : const Value.absent(),
      contaDestinoId: data.containsKey('contaDestino')
          ? Value(_extractStringId(data['contaDestino']))
          : const Value.absent(),
      cartaoCreditoId: data.containsKey('cartaoCredito')
          ? Value(_extractStringId(data['cartaoCredito']))
          : const Value.absent(),
      faturaId: data.containsKey('fatura')
          ? Value(_extractStringId(data['fatura']))
          : const Value.absent(),
      categoriaId: data.containsKey('categoria')
          ? Value(_extractStringId(data['categoria']))
          : const Value.absent(),
      devedorContatoId: data.containsKey('devedorContato')
          ? Value(_extractStringId(data['devedorContato']))
          : const Value.absent(),
      credorContatoId: data.containsKey('credorContato')
          ? Value(_extractStringId(data['credorContato']))
          : const Value.absent(),
      recorrencia: data.containsKey('recorrencia')
          ? (data['recorrencia'] is Map
              ? Value(TransacaoRecorrenciaModel.fromMap(
                  Map<String, dynamic>.from(data['recorrencia'] as Map),
                ))
              : (data['recorrencia'] is String && (data['recorrencia'] as String).isNotEmpty
                  ? Value(TransacaoRecorrenciaModel(
                      id: data['recorrencia'] as String,
                      tipoRecorrencia: 'mês',
                      frequencia: 1,
                    ))
                  : const Value(null)))
          : const Value.absent(),
    );
  }

  TransacaoModel _parseTransacaoModelFromData(
    String id,
    Map<String, dynamic> data,
  ) {
    final contaId = _extractStringId(data['conta']);
    final contaDestinoId = _extractStringId(data['contaDestino']);
    final cartaoId = _extractStringId(data['cartaoCredito']);
    final faturaId = _extractStringId(data['fatura']);
    final categoriaId = _extractStringId(data['categoria']);
    final devedorContatoId = _extractStringId(data['devedorContato']);
    final credorContatoId = _extractStringId(data['credorContato']);

    final DateTime? parsedDataCompra = data['dataCompra'] == null
        ? null
        : (data['dataCompra'] is DateTime
              ? (data['dataCompra'] as DateTime)
              : TransacaoModel.parseDateCompetencia(
                  data['dataCompra'].toString(),
                ));

    final String? recId = _extractStringId(data['recorrencia']);
    final TransacaoRecorrenciaModel? recorrenciaModel = data['recorrencia'] is Map
        ? TransacaoRecorrenciaModel.fromMap(
            Map<String, dynamic>.from(data['recorrencia'] as Map),
          )
        : (recId != null
            ? TransacaoRecorrenciaModel(
                id: recId,
                tipoRecorrencia: data['tipoRecorrencia'] as String? ?? 'mês',
                frequencia: (data['frequencia'] as num?)?.toInt() ?? 1,
              )
            : null);

    return TransacaoModel(
      id: id,
      descricao: data['descricao'] as String? ?? '',
      valor: (data['valor'] as num?)?.toDouble() ?? 0.0,
      tipo: data['tipo'] as String? ?? 'despesa',
      dataCompetencia: data['dataCompetencia'] != null
          ? (data['dataCompetencia'] is DateTime
                ? (data['dataCompetencia'] as DateTime)
                : TransacaoModel.parseDateCompetencia(
                    data['dataCompetencia'] as String,
                  ))
          : DateTime.now(),
      dataCompra: parsedDataCompra,
      consolidada: data['consolidada'] as bool? ?? false,
      conta: contaId != null
          ? ContaModel(id: contaId, name: '', saldoAtual: 0.0, userId: '')
          : null,
      contaDestino: contaDestinoId != null
          ? ContaModel(
              id: contaDestinoId,
              name: '',
              saldoAtual: 0.0,
              userId: '',
            )
          : null,
      cartaoCredito: cartaoId != null
          ? CartaoCreditoModel(id: cartaoId, userId: '', nome: '')
          : null,
      fatura: faturaId != null
          ? FaturaModel(
              id: faturaId,
              userId: '',
              cartaoId: cartaoId ?? '',
              ano: DateTime.now().year,
              mes: DateTime.now().month,
              dataFechamento: DateTime.now(),
              dataVencimento: DateTime.now(),
            )
          : null,
      categoria: CategoriaTransacaoModel(
        id: categoriaId ?? '',
        userId: '',
        name: '',
      ),
      devedorContato: devedorContatoId != null
          ? ContatoModel(id: devedorContatoId, ownerId: '', nome: '')
          : null,
      credorContato: credorContatoId != null
          ? ContatoModel(id: credorContatoId, ownerId: '', nome: '')
          : null,
      recorrencia: recorrenciaModel,
      divisoes: [],
    );
  }

  Future<Set<String>> _getPendingIds() async {
    final syncs = await _getPendingSyncs();
    final Set<String> ids = {};
    for (final item in syncs) {
      final actionType = item['actionType'] as String?;
      if (actionType == 'executeBatchOperations') {
        final opsStr = item['operations'] as String?;
        if (opsStr != null) {
          try {
            final ops = List<Map<String, dynamic>>.from(
              json.decode(opsStr) as List,
            );
            for (final op in ops) {
              final rowId = op['rowId'] as String?;
              if (rowId != null && rowId.isNotEmpty) ids.add(rowId);
            }
          } catch (_) {}
        }
      } else {
        final rowId = item['rowId'] as String? ?? item['id'] as String?;
        if (rowId != null && rowId.isNotEmpty) ids.add(rowId);
      }
    }
    return ids;
  }

  Future<void> handleRealtimeEvent({
    required String tableId,
    required String action,
    required Map<String, dynamic> payload,
  }) async {
    final String rowId =
        payload[r'$id'] as String? ?? payload['id'] as String? ?? '';
    if (rowId.isEmpty) return;

    await database.transaction(() async {
      if (action == 'delete') {
        if (tableId == Core.tableTransacoes) {
          await (database.delete(database.transacaos)
                ..where((t) => t.remoteId.equals(rowId)))
              .go();
        } else if (tableId == Core.tableContas) {
          await (database.delete(database.contas)
                ..where((c) => c.remoteId.equals(rowId)))
              .go();
        } else if (tableId == Core.tableCartoesCredito) {
          await (database.delete(database.cartoesCredito)
                ..where((c) => c.remoteId.equals(rowId)))
              .go();
        } else if (tableId == Core.tableFaturas) {
          await (database.delete(database.faturas)
                ..where((f) => f.remoteId.equals(rowId)))
              .go();
        } else if (tableId == Core.tableCategoriasTransacoes) {
          await (database.delete(database.categoriaTransacoes)
                ..where((c) => c.remoteId.equals(rowId)))
              .go();
        } else if (tableId == Core.tableContatos) {
          await (database.delete(database.contatos)
                ..where((c) => c.remoteId.equals(rowId)))
              .go();
        } else if (tableId == Core.tableDivisaoTransacoes) {
          final allTx = await database.select(database.transacaos).get();
          for (final tx in allTx) {
            if (tx.divisoes.any((d) => d.id == rowId)) {
              final updatedDivs = List<DivisaoTransacaoModel>.from(tx.divisoes)
                ..removeWhere((d) => d.id == rowId);
              await (database.update(database.transacaos)
                    ..where((t) => t.remoteId.equals(tx.remoteId)))
                  .write(TransacaosCompanion(divisoes: Value(updatedDivs)));
              break;
            }
          }
        }
      } else if (action == 'create' || action == 'update') {
        if (tableId == Core.tableTransacoes) {
          final model = TransacaoModel.fromMap(payload);
          final localContas = await database.select(database.contas).get();
          final localCartoes =
              await database.select(database.cartoesCredito).get();
          final userContaIds = localContas.map((c) => c.remoteId).toSet();
          final userCartaoIds = localCartoes.map((c) => c.remoteId).toSet();
          final bool isUserTx =
              (userContaIds.isEmpty && userCartaoIds.isEmpty) ||
              (model.conta != null &&
                  userContaIds.contains(model.conta!.id)) ||
              (model.contaDestino != null &&
                  userContaIds.contains(model.contaDestino!.id)) ||
              (model.cartaoCredito != null &&
                  userCartaoIds.contains(model.cartaoCredito!.id));
          if (isUserTx) {
            await _upsertTransacao(model);
          }
        } else if (tableId == Core.tableContas) {
          final model = ContaModel.fromMap(payload);
          final currentUserId = Core.maybeLoginController?.userid;
          if (currentUserId == null || model.userId == currentUserId) {
            await _upsertConta(model);
          }
        } else if (tableId == Core.tableCartoesCredito) {
          final model = CartaoCreditoModel.fromMap(payload);
          final currentUserId = Core.maybeLoginController?.userid;
          if (currentUserId == null || model.userId == currentUserId) {
            await _upsertCartao(model);
          }
        } else if (tableId == Core.tableFaturas) {
          final model = FaturaModel.fromMap(payload);
          final currentUserId = Core.maybeLoginController?.userid;
          if (currentUserId == null || model.userId == currentUserId) {
            await _upsertFatura(model);
          }
        } else if (tableId == Core.tableCategoriasTransacoes) {
          final model = CategoriaTransacaoModel.fromMap(payload);
          final currentUserId = Core.maybeLoginController?.userid;
          if (currentUserId == null || model.userId == currentUserId) {
            await _upsertCategoria(model);
          }
        } else if (tableId == Core.tableContatos) {
          final model = ContatoModel.fromMap(payload);
          final currentUserId = Core.maybeLoginController?.userid;
          if (currentUserId == null || model.ownerId == currentUserId) {
            await _upsertContato(model);
          }
        }
      }
    });
  }

  Future<void> _upsertTransacao(TransacaoModel model) async {
    await database
        .into(database.transacaos)
        .insert(toTransacaoCompanion(model), mode: InsertMode.insertOrReplace);
  }

  Future<void> _upsertConta(ContaModel model) async {
    await database
        .into(database.contas)
        .insert(toContaCompanion(model), mode: InsertMode.insertOrReplace);
  }

  Future<void> _upsertCartao(CartaoCreditoModel model) async {
    await database
        .into(database.cartoesCredito)
        .insert(toCartaoCompanion(model), mode: InsertMode.insertOrReplace);
  }

  Future<void> _upsertFatura(FaturaModel model) async {
    FaturaModel resolved = model;
    if (resolved.cartaoId.isEmpty && resolved.id.isNotEmpty) {
      final existing = await (database.select(
        database.faturas,
      )..where((f) => f.remoteId.equals(resolved.id))).getSingleOrNull();
      if (existing != null && existing.cartaoId.isNotEmpty) {
        resolved = resolved.copyWith(cartaoId: existing.cartaoId);
      } else {
        final linkedTx =
            await (database.select(database.transacaos)
                  ..where(
                    (t) =>
                        t.faturaId.equals(resolved.id) &
                        t.cartaoCreditoId.isNotNull(),
                  )
                  ..limit(1))
                .getSingleOrNull();
        final String? linkedCartaoId = linkedTx?.cartaoCreditoId;
        if (linkedCartaoId != null && linkedCartaoId.isNotEmpty) {
          resolved = resolved.copyWith(cartaoId: linkedCartaoId);
        }
      }
    }
    await database
        .into(database.faturas)
        .insert(
          toFaturaCompanion(resolved),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> _upsertCategoria(CategoriaTransacaoModel model) async {
    await database
        .into(database.categoriaTransacoes)
        .insert(toCategoriaCompanion(model), mode: InsertMode.insertOrReplace);
  }

  Future<void> _upsertContato(ContatoModel model) async {
    await database
        .into(database.contatos)
        .insert(toContatoCompanion(model), mode: InsertMode.insertOrReplace);
  }

  @override
  Future<void> saveSetting(String key, String value) =>
      database.setSetting(key, value);

  @override
  Future<String?> getSetting(String key) => database.getSetting(key);
}
