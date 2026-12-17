import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:appwrite/appwrite.dart';
import 'package:mobx/mobx.dart' as mobx;
import 'package:ppvdigital/app/capacitacao/financas/services/cartao_fatura_service.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/recorrencia_service.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/categoria_transacao_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/contato_model.dart';
import 'package:ppvdigital/models/divisao_transacao_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/repositories/financas_repository.dart';

class MigracaoContaResultado {
  const MigracaoContaResultado({
    required this.sucesso,
    this.cartaoCriado,
    this.faturasCriadas = 0,
    this.transacoesMigradas = 0,
    this.erro,
  });

  final bool sucesso;
  final CartaoCreditoModel? cartaoCriado;
  final int faturasCriadas;
  final int transacoesMigradas;
  final String? erro;
}

class FinancasController {
  FinancasController(this.repository);
  final FinancasRepository repository;

  Map<String, dynamic>? _cachedFilters;
  Map<String, dynamic>? get cachedFilters => _cachedFilters;

  Future<void> saveFinancasFilters(Map<String, dynamic> filters) async {
    _cachedFilters = Map<String, dynamic>.from(filters);
    try {
      final jsonStr = json.encode(filters);
      await repository.saveSetting('financas_filters', jsonStr);
    } catch (e) {
      log('Error saving financas filters: $e');
    }
  }

  Future<Map<String, dynamic>?> loadFinancasFilters() async {
    try {
      final jsonStr = await repository.getSetting('financas_filters');
      if (jsonStr != null && jsonStr.isNotEmpty) {
        return _cachedFilters = json.decode(jsonStr) as Map<String, dynamic>;
      }
    } catch (e) {
      log('Error loading financas filters: $e');
    }
    return _cachedFilters;
  }

  DateTime _lastSelectedMonth = DateTime.now();
  DateTime get lastSelectedMonth => _lastSelectedMonth;

  final mobx.ObservableList<ContaModel> _contasList =
      mobx.ObservableList<ContaModel>(name: 'contasList');
  List<ContaModel> get contasList => _contasList;

  final mobx.ObservableList<CartaoCreditoModel> _cartoesList =
      mobx.ObservableList<CartaoCreditoModel>(name: 'cartoesList');
  List<CartaoCreditoModel> get cartoesList => _cartoesList;

  final mobx.ObservableList<FaturaModel> _faturasList =
      mobx.ObservableList<FaturaModel>(name: 'faturasList');
  List<FaturaModel> get faturasList => _faturasList;

  final mobx.ObservableList<CategoriaTransacaoModel> _categoriasList =
      mobx.ObservableList<CategoriaTransacaoModel>(name: 'categoriasList');
  List<CategoriaTransacaoModel> get categoriasList => _categoriasList;

  final mobx.ObservableList<ContatoModel> _contatosList =
      mobx.ObservableList<ContatoModel>(name: 'contatosList');
  List<ContatoModel> get contatosList => _contatosList;

  final mobx.ObservableList<TransacaoModel> _transacoesList =
      mobx.ObservableList<TransacaoModel>(name: 'transacoesList');
  List<TransacaoModel> get transacoesList => _transacoesList;

  final mobx.ObservableList<DivisaoTransacaoModel> _divisoesList =
      mobx.ObservableList<DivisaoTransacaoModel>(name: 'divisoesList');
  List<DivisaoTransacaoModel> get divisoesList => _divisoesList;

  static Future<void>? financasFuture;
  static DateTime? defaultDataCompetencia;

  StreamSubscription? _contatosSub;
  StreamSubscription? _contasSub;
  StreamSubscription? _cartoesSub;
  StreamSubscription? _faturasSub;
  StreamSubscription? _categoriasSub;
  StreamSubscription? _transacoesSub;
  DateTime? _subscribedMonth;
  final Map<String, Future<FaturaModel?>> _inFlightCreateFatura = {};

  Future<bool> loadDocuments({
    DateTime? selectedMonth,
    bool forceSync = false,
  }) async {
    final DateTime targetMonth = selectedMonth ?? _lastSelectedMonth;
    final bool isAlreadySubscribed =
        _contatosSub != null &&
        _subscribedMonth != null &&
        _subscribedMonth!.year == targetMonth.year &&
        _subscribedMonth!.month == targetMonth.month;

    _lastSelectedMonth = targetMonth;

    return await mobx.runInAction(() async {
      try {
        final loginCtrl = Core.maybeLoginController;
        if (loginCtrl != null && loginCtrl.currentUser == null) {
          try {
            await loginCtrl.loadUser();
          } catch (_) {}
        }
        final String user = loginCtrl?.currentUser?.$id ?? '';
        if (user.isNotEmpty) {
          Core.maybeRealtimeService?.startSubscription(userId: user);
        }

        // Only resubscribe to streams if month changed or streams aren't active yet
        if (!isAlreadySubscribed) {
          _subscribedMonth = targetMonth;
          await _subscribeToStreams(user, targetMonth);
        }

        // Start remote sync in background (non-blocking)
        _syncRemoteDataInBackground(user, targetMonth, forceSync: forceSync);

        return true;
      } catch (e) {
        log('Error loading finances: $e');
        return false;
      }
    }, name: 'loadDocuments');
  }

  /// Sincroniza transações e faturas de um mês específico sob demanda sem alterar
  /// o mês selecionado globalmente ou recriar streams ativos.
  Future<void> syncMonth(DateTime targetMonth) async {
    final String user = await _resolveCurrentUserId();
    await _syncRemoteDataInBackground(
      user,
      DateTime(targetMonth.year, targetMonth.month),
    );
  }

  Future<void> _subscribeToStreams(String user, DateTime targetMonth) async {
    _contatosSub?.cancel();
    _contatosSub = repository.watchContatos(usuarioId: user).listen((data) {
      mobx.runInAction(() {
        _contatosList.clear();
        _contatosList.addAll(data);
      });
    });

    _contasSub?.cancel();
    _contasSub = repository.watchContas(usuarioId: user).listen((data) {
      mobx.runInAction(() {
        _contasList.clear();
        _contasList.addAll(data);
      });
    });

    _cartoesSub?.cancel();
    _cartoesSub = repository.watchCartoes(usuarioId: user).listen((data) {
      mobx.runInAction(() {
        _cartoesList.clear();
        _cartoesList.addAll(data);
      });
    });

    _faturasSub?.cancel();
    _faturasSub = repository.watchFaturas(usuarioId: user).listen((data) {
      mobx.runInAction(() {
        _faturasList.clear();
        _faturasList.addAll(data);
      });
    });

    _categoriasSub?.cancel();
    _categoriasSub = repository.watchCategorias(usuarioId: user).listen((data) {
      mobx.runInAction(() {
        _categoriasList.clear();
        _categoriasList.addAll(data);
      });
    });

    _transacoesSub?.cancel();
    _transacoesSub = repository
        .watchTransacoes(usuarioId: user, contaIds: [])
        .listen((data) {
          mobx.runInAction(() {
            final firstDayOfMonth = DateTime(
              targetMonth.year,
              targetMonth.month,
            );
            final loadedTrans = data
                .where(
                  (t) => t.dataCompetencia.isAfter(
                    firstDayOfMonth.subtract(const Duration(seconds: 1)),
                  ),
                )
                .toList();
            final loadedPastTrans = data
                .where((t) => t.dataCompetencia.isBefore(firstDayOfMonth))
                .toList();

            _transacoesList.clear();
            _transacoesList.addAll(loadedTrans);
            _transacoesList.addAll(loadedPastTrans);
          });
        });
  }

  final mobx.Observable<bool> _isSyncing = mobx.Observable<bool>(
    false,
    name: 'isSyncing',
  );
  bool get isSyncing => _isSyncing.value;

  DateTime? _lastSyncTime;
  DateTime? _lastSyncMonth;
  final Set<String> _syncedMonths = {};

  Future<void> _syncRemoteDataInBackground(
    String user,
    DateTime targetMonth, {
    bool forceSync = false,
  }) async {
    final now = DateTime.now();
    final String monthKey = '${targetMonth.year}_${targetMonth.month}';
    final bool monthChanged =
        _lastSyncMonth == null ||
        _lastSyncMonth!.year != targetMonth.year ||
        _lastSyncMonth!.month != targetMonth.month;

    // Skip throttling if month changed, never synced, or forceSync requested
    final bool shouldSkipThrottle =
        forceSync || monthChanged || !_syncedMonths.contains(monthKey);

    if (!shouldSkipThrottle &&
        _lastSyncTime != null &&
        now.difference(_lastSyncTime!) < const Duration(minutes: 3)) {
      return;
    }

    _lastSyncMonth = targetMonth;

    mobx.runInAction(() {
      _isSyncing.value = true;
    });
    try {
      final String? lastSyncStr = await repository.getSetting(
        'last_financas_sync_time',
      );
      final DateTime? lastSyncedAt = lastSyncStr != null
          ? DateTime.tryParse(lastSyncStr)
          : null;

      // 0. Fetch and cache contatos incrementally
      final contatos = await repository.getContatos(
        usuarioId: user,
        lastSyncedAt: lastSyncedAt,
      );

      // Auto-create a contact for the current user if they don't have one
      final bool hasUserContato = contatos.any((c) => c.userId == user);
      if (!hasUserContato && user.isNotEmpty) {
        final loginCtrl = Core.maybeLoginController;
        final String currentUserName = loginCtrl?.currentUser?.name ?? 'Eu';
        final String currentUserEmail = loginCtrl?.currentUser?.email ?? '';
        try {
          await repository.createContato(
            ownerId: user,
            nome: currentUserName.isNotEmpty ? '$currentUserName (Eu)' : 'Eu',
            email: currentUserEmail.isNotEmpty ? currentUserEmail : null,
            userId: user,
          );
        } catch (e) {
          log('Error auto-creating user contact: $e');
        }
      }

      // 1. Fetch and cache contas incrementally
      final contas = await repository.getContas(
        usuarioId: user,
        lastSyncedAt: lastSyncedAt,
      );
      final List<String> contaIds = contas.map((c) => c.id).toList();

      // 1b. Fetch and cache cartoes & faturas incrementally
      final cartoes = await repository.getCartoes(
        usuarioId: user,
        lastSyncedAt: lastSyncedAt,
      );
      final List<String> cartaoIds = cartoes.map((c) => c.id).toList();
      final faturas = await repository.getFaturas(
        usuarioId: user,
        lastSyncedAt: lastSyncedAt,
      );
      mobx.runInAction(() {
        if (cartoes.isNotEmpty || lastSyncedAt == null) {
          _cartoesList.clear();
          _cartoesList.addAll(cartoes);
        }
        if (faturas.isNotEmpty || lastSyncedAt == null) {
          _faturasList.clear();
          _faturasList.addAll(faturas);
        }
      });

      // 2. Fetch and cache categorias incrementally
      await repository.getCategorias(
        usuarioId: user,
        lastSyncedAt: lastSyncedAt,
      );

      if (contaIds.isNotEmpty || cartaoIds.isNotEmpty) {
        final bool isMonthAlreadySynced =
            !forceSync && _syncedMonths.contains(monthKey);

        // 3. Fetch and cache transactions for targetMonth:
        await repository.getTransacoes(
          usuarioId: user,
          contaIds: contaIds,
          cartaoIds: cartaoIds,
          targetMonth: targetMonth,
          lastSyncedAt: isMonthAlreadySynced ? lastSyncedAt : null,
        );

        _syncedMonths.add(monthKey);
        await repository.saveSetting(
          'synced_month_$monthKey',
          now.toIso8601String(),
        );

        // 4. Fetch and cache past transactions (before targetMonth) for accumulated balance:
        final firstDayOfMonth = DateTime(targetMonth.year, targetMonth.month);
        final String? pastSyncedSetting = await repository.getSetting(
          'synced_past_financas',
        );
        final bool isPastAlreadySynced =
            !forceSync &&
            pastSyncedSetting != null &&
            _syncedMonths.contains('past');

        await repository.getTransacoes(
          usuarioId: user,
          contaIds: contaIds,
          cartaoIds: cartaoIds,
          beforeDate: firstDayOfMonth,
          lastSyncedAt: isPastAlreadySynced ? lastSyncedAt : null,
        );
        _syncedMonths.add('past');
        await repository.saveSetting(
          'synced_past_financas',
          now.toIso8601String(),
        );
      }

      _lastSyncTime = now;
      await repository.saveSetting(
        'last_financas_sync_time',
        now.toIso8601String(),
      );
    } catch (e) {
      log('Background sync failed: $e');
    } finally {
      mobx.runInAction(() {
        _isSyncing.value = false;
      });
    }
  }

  void reset() {
    _contatosSub?.cancel();
    _contasSub?.cancel();
    _cartoesSub?.cancel();
    _faturasSub?.cancel();
    _categoriasSub?.cancel();
    _transacoesSub?.cancel();
    _contatosSub = null;
    _contasSub = null;
    _cartoesSub = null;
    _faturasSub = null;
    _categoriasSub = null;
    _transacoesSub = null;

    _lastSyncTime = null;
    _lastSyncMonth = null;
    _syncedMonths.clear();
    _cachedFilters = null;
    _subscribedMonth = null;
    _lastSelectedMonth = DateTime.now();
    financasFuture = null;
    defaultDataCompetencia = null;
    _inFlightCreateFatura.clear();

    mobx.runInAction(() {
      _contasList.clear();
      _cartoesList.clear();
      _faturasList.clear();
      _categoriasList.clear();
      _contatosList.clear();
      _transacoesList.clear();
      _divisoesList.clear();
      _isSyncing.value = false;
    });
  }

  Future<void> updateAccountBalance(String contaId, double amountDiff) async {
    if (contaId.isEmpty) return;
    final int idx = _contasList.indexWhere((c) => c.id == contaId);
    if (idx != -1) {
      final account = _contasList[idx];
      final double newSaldo = account.saldoAtual + amountDiff;
      mobx.runInAction(() {
        _contasList[idx] = account.copyWith(saldoAtual: newSaldo);
      });
      await repository.updateAccountBalance(
        contaId: contaId,
        newSaldo: newSaldo,
      );
    }
  }

  Future<bool> createConta(String name, double saldoInicial) async {
    try {
      if (Core.loginController.currentUser == null) {
        await Core.loginController.loadUser();
      }
      final String user = Core.loginController.currentUser?.$id ?? '';

      await repository.createConta(
        name: name,
        saldoInicial: saldoInicial,
        usuarioId: user,
      );
      await loadDocuments();
      return true;
    } catch (e) {
      log('Error creating account: $e');
      return false;
    }
  }

  Future<bool> updateConta(String id, String name, double saldoAtual) async {
    try {
      await repository.updateConta(id: id, name: name, saldoAtual: saldoAtual);
      await loadDocuments();
      return true;
    } catch (e) {
      log('Error updating account: $e');
      return false;
    }
  }

  Future<bool> deleteConta(String id) async {
    try {
      await repository.deleteConta(id: id);
      await loadDocuments();
      return true;
    } catch (e) {
      log('Error deleting account: $e');
      return false;
    }
  }

  Future<bool> createCategoria(
    String name,
    String? icone,
    String hexColor,
  ) async {
    try {
      if (Core.loginController.currentUser == null) {
        await Core.loginController.loadUser();
      }
      final String user = Core.loginController.currentUser?.$id ?? '';

      await repository.createCategoria(
        name: name,
        icone: icone,
        hexColor: hexColor,
        usuarioId: user,
      );
      await loadDocuments();
      return true;
    } catch (e) {
      log('Error creating category: $e');
      return false;
    }
  }

  Future<bool> updateCategoria(
    String id,
    String name,
    String? icone,
    String hexColor,
  ) async {
    try {
      await repository.updateCategoria(
        id: id,
        name: name,
        icone: icone,
        hexColor: hexColor,
      );
      await loadDocuments();
      return true;
    } catch (e) {
      log('Error updating category: $e');
      return false;
    }
  }

  Future<bool> deleteCategoria(String id) async {
    try {
      await repository.deleteCategoria(id: id);
      await loadDocuments();
      return true;
    } catch (e) {
      log('Error deleting category: $e');
      return false;
    }
  }

  Future<String> _resolveCurrentUserId() async {
    final loginCtrl = Core.maybeLoginController;
    if (loginCtrl != null && loginCtrl.currentUser == null) {
      try {
        await loginCtrl.loadUser();
      } catch (_) {}
    }
    return loginCtrl?.currentUser?.$id ?? '';
  }

  Future<CartaoCreditoModel?> _findCartaoById(
    String cartaoId,
    String userId,
  ) async {
    final inMem = _cartoesList.where((c) => c.id == cartaoId);
    if (inMem.isNotEmpty) return inMem.first;
    final local = await repository.getCartoes(
      usuarioId: userId,
      forceLocal: true,
    );
    final matches = local.where((c) => c.id == cartaoId);
    return matches.isNotEmpty ? matches.first : null;
  }

  Future<FaturaModel?> _findFaturaById(String faturaId, String userId) async {
    final inMem = _faturasList.where((f) => f.id == faturaId);
    if (inMem.isNotEmpty) return inMem.first;
    final local = await repository.getFaturas(
      usuarioId: userId,
      forceLocal: true,
    );
    final matches = local.where((f) => f.id == faturaId);
    return matches.isNotEmpty ? matches.first : null;
  }

  Future<CartaoCreditoModel?> createCartao({
    required String nome,
    required String modoFechamento,
    required int diaFechamento,
    required int diaVencimento,
    double? limite,
    String? contaPagamentoId,
    String? corHex,
    bool arquivado = false,
  }) async {
    try {
      final String user = await _resolveCurrentUserId();
      final model = CartaoCreditoModel(
        id: ID.unique(),
        userId: user,
        nome: nome,
        modoFechamento: modoFechamento,
        diaFechamento: diaFechamento,
        diaVencimento: diaVencimento,
        limite: limite,
        contaPagamentoId: contaPagamentoId,
        corHex: corHex,
        arquivado: arquivado,
      );
      final created = await repository.createCartao(cartao: model);
      if (created != null) {
        mobx.runInAction(() {
          if (!_cartoesList.any((c) => c.id == created.id)) {
            _cartoesList.add(created);
          }
        });
        await loadDocuments();
      }
      return created;
    } catch (e) {
      log('Error creating credit card: $e');
      return null;
    }
  }

  Future<bool> updateCartao(CartaoCreditoModel cartao) async {
    try {
      final ok = await repository.updateCartao(cartao: cartao);
      if (ok) {
        mobx.runInAction(() {
          final idx = _cartoesList.indexWhere((c) => c.id == cartao.id);
          if (idx != -1) {
            _cartoesList[idx] = cartao;
          } else {
            _cartoesList.add(cartao);
          }
        });
        await loadDocuments();
      }
      return ok;
    } catch (e) {
      log('Error updating credit card: $e');
      return false;
    }
  }

  Future<bool> deleteCartao(String id) async {
    try {
      final ok = await repository.deleteCartao(id: id);
      if (ok) {
        mobx.runInAction(() {
          _cartoesList.removeWhere((c) => c.id == id);
          _faturasList.removeWhere((f) => f.cartaoId == id);
        });
        await loadDocuments();
      }
      return ok;
    } catch (e) {
      log('Error deleting credit card: $e');
      return false;
    }
  }

  Future<FaturaModel?> obterOuCriarFatura({
    required CartaoCreditoModel cartao,
    required int ano,
    required int mes,
  }) async {
    final norm = DateTime(ano, mes);
    final String dedupKey = '${cartao.id}_${norm.year}_${norm.month}';
    final inFlight = _inFlightCreateFatura[dedupKey];
    if (inFlight != null) {
      return await inFlight;
    }

    final future = _obterOuCriarFaturaInternal(
      cartao: cartao,
      ano: norm.year,
      mes: norm.month,
    );
    _inFlightCreateFatura[dedupKey] = future;
    try {
      return await future;
    } finally {
      if (identical(_inFlightCreateFatura[dedupKey], future)) {
        _inFlightCreateFatura.remove(dedupKey);
      }
    }
  }

  void _syncFaturasInMemory(List<FaturaModel> items) {
    if (items.isEmpty) return;
    mobx.runInAction(() {
      for (final item in items) {
        final idx = _faturasList.indexWhere((f) => f.id == item.id);
        if (idx != -1) {
          _faturasList[idx] = item;
        } else {
          _faturasList.add(item);
        }
      }
    });
  }

  Future<FaturaModel?> _obterOuCriarFaturaInternal({
    required CartaoCreditoModel cartao,
    required int ano,
    required int mes,
  }) async {
    final String user = cartao.userId.isNotEmpty
        ? cartao.userId
        : await _resolveCurrentUserId();

    final existingInMem = _faturasList.where(
      (f) => f.cartaoId == cartao.id && f.ano == ano && f.mes == mes,
    );
    if (existingInMem.isNotEmpty) {
      return existingInMem.first;
    }

    final localFaturas = await repository.getFaturas(
      usuarioId: user,
      cartaoId: cartao.id,
      forceLocal: true,
    );
    final existingLocal = localFaturas.where(
      (f) => f.ano == ano && f.mes == mes,
    );
    if (existingLocal.isNotEmpty) {
      final found = existingLocal.first;
      _syncFaturasInMemory([found]);
      return found;
    }

    // Antes de criar uma nova fatura, consulta o remoto para evitar duplicatas
    // caso o cache local esteja vazio ou com cartaoId ausente.
    try {
      final remoteFaturas = await repository.getFaturas(
        usuarioId: user,
        cartaoId: cartao.id,
      );
      _syncFaturasInMemory(remoteFaturas);
      final existingRemote = remoteFaturas.where(
        (f) => f.ano == ano && f.mes == mes,
      );
      if (existingRemote.isNotEmpty) {
        return existingRemote.first;
      }
    } catch (e) {
      log('Remote fatura lookup fallback: $e');
    }

    final ciclo = CartaoFaturaService.calcularDatasCiclo(
      cartao: cartao,
      ano: ano,
      mes: mes,
    );
    final nova = FaturaModel(
      id: ID.unique(),
      userId: user,
      cartaoId: cartao.id,
      ano: ciclo.ano,
      mes: ciclo.mes,
      dataFechamento: ciclo.dataFechamento,
      dataVencimento: ciclo.dataVencimento,
    );
    final created = await repository.createFatura(fatura: nova);
    if (created != null) {
      final resolved = created.cartaoId.isNotEmpty
          ? created
          : created.copyWith(cartaoId: cartao.id);
      _syncFaturasInMemory([resolved]);
      return resolved;
    }
    return null;
  }

  Future<void> _recalcularESalvarFaturas(Set<String> faturaIds) async {
    if (faturaIds.isEmpty) return;
    final String user = await _resolveCurrentUserId();
    final localTxs = await repository.getTransacoes(
      usuarioId: user,
      contaIds: const [],
      forceLocal: true,
    );
    final List<TransacaoModel> allTxs = localTxs.isNotEmpty
        ? localTxs
        : _transacoesList.toList();
    final localFaturas = await repository.getFaturas(
      usuarioId: user,
      forceLocal: true,
    );

    for (final fid in faturaIds) {
      if (fid.isEmpty) continue;
      FaturaModel? fatura;
      final memMatch = _faturasList.where((f) => f.id == fid);
      if (memMatch.isNotEmpty) {
        fatura = memMatch.first;
      } else {
        final locMatch = localFaturas.where((f) => f.id == fid);
        if (locMatch.isNotEmpty) fatura = locMatch.first;
      }
      if (fatura == null) continue;
      if (fatura.cartaoId.isEmpty) {
        final txCardMatch = allTxs.where(
          (t) =>
              t.fatura?.id == fid &&
              t.cartaoCredito != null &&
              t.cartaoCredito!.id.isNotEmpty,
        );
        if (txCardMatch.isNotEmpty) {
          fatura = fatura.copyWith(
            cartaoId: txCardMatch.first.cartaoCredito!.id,
          );
        }
      }

      final updated = CartaoFaturaService.recalcularFatura(
        fatura: fatura,
        transacoes: allTxs,
      );
      await repository.updateFatura(fatura: updated);
      mobx.runInAction(() {
        final idx = _faturasList.indexWhere((f) => f.id == updated.id);
        if (idx != -1) {
          _faturasList[idx] = updated;
        } else {
          _faturasList.add(updated);
        }
      });
    }
  }

  Future<bool> atualizarDatasFatura({
    required String faturaId,
    required DateTime novaDataFechamento,
    required DateTime novaDataVencimento,
  }) async {
    try {
      final String user = await _resolveCurrentUserId();
      final FaturaModel? fatura = await _findFaturaById(faturaId, user);
      if (fatura == null) return false;

      final localTxs = await repository.getTransacoes(
        usuarioId: user,
        contaIds: const [],
        forceLocal: true,
      );
      final List<TransacaoModel> allTxs = localTxs.isNotEmpty
          ? localTxs
          : _transacoesList.toList();

      final FaturaModel updatedFatura = CartaoFaturaService.recalcularFatura(
        fatura: fatura.copyWith(
          dataFechamento: novaDataFechamento,
          dataVencimento: novaDataVencimento,
        ),
        transacoes: allTxs,
      );

      await repository.updateFatura(fatura: updatedFatura);
      mobx.runInAction(() {
        final idx = _faturasList.indexWhere((f) => f.id == updatedFatura.id);
        if (idx != -1) {
          _faturasList[idx] = updatedFatura;
        }
      });

      final List<Map<String, dynamic>> ops = [];
      for (final t in allTxs) {
        if (t.fatura?.id == faturaId && !t.isPagamentoFatura) {
          ops.add({
            'action': 'update',
            'databaseId': Core.databaseId,
            'tableId': Core.tableTransacoes,
            'rowId': t.id,
            'data': {
              'dataCompetencia': novaDataVencimento.toIso8601String(),
            },
          });
        }
      }
      if (ops.isNotEmpty) {
        await repository.executeBatchOperations(ops);
      }
      await loadDocuments();
      return true;
    } catch (e) {
      log('Error updating invoice dates: $e');
      return false;
    }
  }

  Future<bool> registrarPagamentoFatura({
    required String faturaId,
    required String contaOrigemId,
    required double valor,
    DateTime? dataPagamento,
    bool consolidada = true,
    bool abaterSaldoConta = true,
    String? cartaoId,
    String? descricao,
  }) async {
    if (valor <= 0) return false;
    try {
      final String user = await _resolveCurrentUserId();
      FaturaModel? fatura = await _findFaturaById(faturaId, user);
      if (fatura == null) return false;
      final String resolvedCartaoId = fatura.cartaoId.isNotEmpty
          ? fatura.cartaoId
          : (cartaoId ?? '');
      if (fatura.cartaoId.isEmpty && resolvedCartaoId.isNotEmpty) {
        final healedFatura = fatura.copyWith(cartaoId: resolvedCartaoId);
        fatura = healedFatura;
        await repository.updateFatura(fatura: healedFatura);
        mobx.runInAction(() {
          final idx = _faturasList.indexWhere((f) => f.id == healedFatura.id);
          if (idx != -1) {
            _faturasList[idx] = healedFatura;
          } else {
            _faturasList.add(healedFatura);
          }
        });
      }
      final CartaoCreditoModel? cartao = resolvedCartaoId.isNotEmpty
          ? await _findCartaoById(resolvedCartaoId, user)
          : null;

      final DateTime effectiveDate = dataPagamento ?? DateTime.now();
      final String desc =
          (descricao != null && descricao.trim().isNotEmpty)
          ? descricao.trim()
          : 'Pagamento Fatura ${cartao?.nome ?? 'Cartão'} (${fatura.mes.toString().padLeft(2, '0')}/${fatura.ano})';

      final List<Map<String, dynamic>> ops = [
        {
          'action': 'create',
          'databaseId': Core.databaseId,
          'tableId': Core.tableTransacoes,
          'rowId': ID.unique(),
          'data': {
            'descricao': desc,
            'valor': valor,
            'tipo': TipoTransacao.pagamentoFatura.value,
            'dataCompetencia': effectiveDate.toIso8601String(),
            'conta': contaOrigemId,
            if (resolvedCartaoId.isNotEmpty) 'cartaoCredito': resolvedCartaoId,
            'fatura': fatura.id,
            'consolidada': consolidada,
          },
        },
      ];

      if (consolidada && abaterSaldoConta) {
        await updateAccountBalance(contaOrigemId, -valor);
      }
      await repository.executeBatchOperations(ops);
      await _recalcularESalvarFaturas({fatura.id});
      await loadDocuments();
      return true;
    } catch (e) {
      log('Error registering invoice payment: $e');
      return false;
    }
  }

  Future<bool> excluirPagamentoFatura(TransacaoModel pagamento) {
    return deleteTransaction(
      transacao: pagamento,
      deleteOption: 'only_current',
    );
  }

  Future<MigracaoContaResultado> migrarContaParaCartao({
    required ContaModel contaOrigem,
    required List<TransacaoModel> todasTransacoesDaConta,
    required CartaoCreditoModel cartaoConfigurado,
    bool excluirContaAntiga = true,
    Set<String> faturasPassadasComoPagas = const {},
  }) async {
    try {
      final String user = cartaoConfigurado.userId.isNotEmpty
          ? cartaoConfigurado.userId
          : await _resolveCurrentUserId();
      final CartaoCreditoModel cardToUse = cartaoConfigurado.copyWith(
        id: cartaoConfigurado.id.isNotEmpty
            ? cartaoConfigurado.id
            : ID.unique(),
        userId: user,
      );

      // Idempotência: verifica se o cartão já existe
      final existingCards = await repository.getCartoes(usuarioId: user);
      CartaoCreditoModel? savedCard;
      final cardMatch = existingCards.where((c) => c.id == cardToUse.id);
      if (cardMatch.isNotEmpty) {
        savedCard = cardMatch.first;
      } else {
        savedCard = await repository.createCartao(cartao: cardToUse);
      }
      if (savedCard == null) {
        return const MigracaoContaResultado(
          sucesso: false,
          erro: 'Não foi possível criar o cartão de crédito.',
        );
      }

      final plano = CartaoFaturaService.planejarMigracaoContaParaCartao(
        contaOrigem: contaOrigem,
        todasTransacoesDaConta: todasTransacoesDaConta,
        cartaoConfigurado: savedCard,
      );

      final existingFaturas = await repository.getFaturas(
        usuarioId: user,
        cartaoId: savedCard.id,
      );
      final Map<String, FaturaModel> faturasByKey = {
        for (final f in existingFaturas) f.competenciaKey: f,
      };

      int faturasCriadas = 0;
      int transacoesMigradas = 0;
      final List<Map<String, dynamic>> ops = [];
      final Set<String> faturaIdsToRecalculate = {};
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      for (final fPreview in plano.faturas) {
        final vencDateOnly = DateTime(
          fPreview.dataVencimento.year,
          fPreview.dataVencimento.month,
          fPreview.dataVencimento.day,
        );
        final bool isPastDue = vencDateOnly.isBefore(today);
        final bool marcarPassadaComoPaga =
            isPastDue &&
            faturasPassadasComoPagas.contains(fPreview.competenciaKey);

        FaturaModel? fatura = faturasByKey[fPreview.competenciaKey];
        if (fatura == null) {
          final double initialValorPago = marcarPassadaComoPaga
              ? fPreview.valorTotal
              : fPreview.valorPago;
          final String initialStatus =
              (marcarPassadaComoPaga && fPreview.valorTotal > 0)
              ? StatusFatura.paga.value
              : fPreview.status;
          final created = await repository.createFatura(
            fatura: FaturaModel(
              id: ID.unique(),
              userId: user,
              cartaoId: savedCard.id,
              ano: fPreview.ano,
              mes: fPreview.mes,
              dataFechamento: fPreview.dataFechamento,
              dataVencimento: fPreview.dataVencimento,
              status: initialStatus,
              valorTotal: fPreview.valorTotal,
              valorPago: initialValorPago,
            ),
          );
          if (created != null) {
            fatura = created.cartaoId.isNotEmpty
                ? created
                : created.copyWith(cartaoId: savedCard.id);
            faturasCriadas++;
            faturasByKey[fPreview.competenciaKey] = fatura;
          }
        } else if (fatura.cartaoId.isEmpty) {
          fatura = fatura.copyWith(cartaoId: savedCard.id);
        }
        if (fatura == null) continue;
        final resolvedFatura = fatura;
        mobx.runInAction(() {
          final idx = _faturasList.indexWhere((f) => f.id == resolvedFatura.id);
          if (idx != -1) {
            _faturasList[idx] = resolvedFatura;
          } else {
            _faturasList.add(resolvedFatura);
          }
        });
        faturaIdsToRecalculate.add(resolvedFatura.id);

        for (final compra in fPreview.compras) {
          ops.add({
            'action': 'update',
            'databaseId': Core.databaseId,
            'tableId': Core.tableTransacoes,
            'rowId': compra.id,
            'data': {
              'conta': null,
              'contaDestino': null,
              'cartaoCredito': savedCard.id,
              'fatura': resolvedFatura.id,
              'dataCompra': (compra.dataCompra ?? compra.dataCompetencia)
                  .toIso8601String(),
              'dataCompetencia': resolvedFatura.dataVencimento
                  .toIso8601String(),
              'consolidada': false,
            },
          });
          transacoesMigradas++;
        }

        for (final pag in fPreview.pagamentos) {
          ops.add({
            'action': 'update',
            'databaseId': Core.databaseId,
            'tableId': Core.tableTransacoes,
            'rowId': pag.id,
            'data': {
              'tipo': TipoTransacao.pagamentoFatura.value,
              'contaDestino': null,
              'cartaoCredito': savedCard.id,
              'fatura': resolvedFatura.id,
              'dataCompetencia': pag.dataCompetencia.toIso8601String(),
            },
          });
          transacoesMigradas++;
        }

        if (marcarPassadaComoPaga) {
          final double restante = fPreview.valorTotal - fPreview.valorPago;
          if (restante > 0.009) {
            final Map<String, dynamic> pagData = {
              'descricao':
                  'Pagamento Fatura ${savedCard.nome} (${resolvedFatura.mes.toString().padLeft(2, '0')}/${resolvedFatura.ano})',
              'valor': restante,
              'tipo': TipoTransacao.pagamentoFatura.value,
              'dataCompetencia': resolvedFatura.dataVencimento
                  .toIso8601String(),
              'cartaoCredito': savedCard.id,
              'fatura': resolvedFatura.id,
              'consolidada': true,
            };
            if (savedCard.contaPagamentoId != null &&
                savedCard.contaPagamentoId!.isNotEmpty) {
              pagData['conta'] = savedCard.contaPagamentoId;
            }
            // Registra baixa histórica sem alterar o saldo atual de contas bancárias.
            ops.add({
              'action': 'create',
              'databaseId': Core.databaseId,
              'tableId': Core.tableTransacoes,
              'rowId': ID.unique(),
              'data': pagData,
            });
          }
        }
      }

      // Executa em lotes de 50 operações
      for (int i = 0; i < ops.length; i += 50) {
        final chunk = ops.sublist(i, i + 50 > ops.length ? ops.length : i + 50);
        await repository.executeBatchOperations(chunk);
      }

      if (excluirContaAntiga) {
        await repository.deleteConta(id: contaOrigem.id);
      } else {
        await repository.updateConta(
          id: contaOrigem.id,
          name: contaOrigem.name,
          saldoAtual: 0.0,
        );
      }

      await loadDocuments(forceSync: true);
      await _recalcularESalvarFaturas(faturaIdsToRecalculate);

      return MigracaoContaResultado(
        sucesso: true,
        cartaoCriado: savedCard,
        faturasCriadas: faturasCriadas,
        transacoesMigradas: transacoesMigradas,
      );
    } catch (e) {
      log('Error migrating account to credit card: $e');
      return MigracaoContaResultado(
        sucesso: false,
        erro: e.toString(),
      );
    }
  }

  Future<bool> createTransacao({
    required String descricao,
    required double valor,
    required String tipo,
    required DateTime dataCompetencia,
    required String? contaId,
    required String? contaDestinoId,
    required bool consolidada,
    required String? categoriaId,
    required bool recorrente,
    required bool recorrenciaIndeterminada,
    required String tipoRecorrencia,
    int frequencia = 1,
    int totalParcelas = 1,
    int parcelaInicio = 1,
    DateTime? fimRecorrencia,
    List<Map<String, dynamic>> divisao =
        const [], // List of {contatoResponsavel, peso}
    String? devedorContatoId,
    String? credorContatoId,
    String? pagadorRecebedorId,
    String? cartaoCreditoId,
    String? faturaId,
    DateTime? dataCompra,
  }) async {
    try {
      final String user = await _resolveCurrentUserId();
      final bool isCardFlow =
          cartaoCreditoId != null &&
          cartaoCreditoId.isNotEmpty &&
          tipo != TipoTransacao.transferencia.value &&
          tipo != TipoTransacao.pagamentoFatura.value;

      CartaoCreditoModel? targetCartao;
      FaturaModel? baseFatura;
      final DateTime baseDataCompra = dataCompra ?? dataCompetencia;
      final bool effectiveConsolidada = !isCardFlow && consolidada;
      final String? effectiveContaId = isCardFlow ? null : contaId;
      final String? effectiveContaDestinoId = isCardFlow
          ? null
          : contaDestinoId;
      final Set<String> touchedFaturaIds = {};

      if (isCardFlow) {
        targetCartao = await _findCartaoById(cartaoCreditoId, user);
        if (targetCartao == null) return false;
        if (faturaId != null && faturaId.isNotEmpty) {
          baseFatura = await _findFaturaById(faturaId, user);
        }
        if (baseFatura == null) {
          final ciclo = CartaoFaturaService.determinarCompetenciaParaCompra(
            cartao: targetCartao,
            dataCompra: baseDataCompra,
          );
          baseFatura = await obterOuCriarFatura(
            cartao: targetCartao,
            ano: ciclo.ano,
            mes: ciclo.mes,
          );
        }
        if (baseFatura == null) return false;
      }

      final userContato = _contatosList.firstWhere(
        (c) => c.userId == user,
        orElse: () => ContatoModel(id: '', ownerId: '', nome: ''),
      );
      final String userContatoId = userContato.id;
      final String effectiveUserContatoId = userContatoId.isNotEmpty
          ? userContatoId
          : '__self__';
      final String effectivePagadorId =
          (pagadorRecebedorId == null || pagadorRecebedorId.isEmpty)
          ? effectiveUserContatoId
          : pagadorRecebedorId;
      final bool isUserPayer =
          effectivePagadorId == userContatoId ||
          effectivePagadorId == '__self__';

      final double totalWeights = divisao.fold(
        0.0,
        (sum, item) => sum + ((item['peso'] as num?)?.toDouble() ?? 0.0),
      );
      final bool hasOtherContactsInDivisao = divisao.any((item) {
        final String rContato = (item['contatoResponsavel'] as String?) ?? '';
        final double rPeso = (item['peso'] as num?)?.toDouble() ?? 0.0;
        return rContato.isNotEmpty &&
            rContato != userContatoId &&
            rContato != '__self__' &&
            rPeso > 0;
      });
      final bool isDivisionFlow =
          (tipo == 'despesa' || tipo == 'receita') &&
          totalWeights > 0 &&
          ((isUserPayer && hasOtherContactsInDivisao) ||
              (!isUserPayer &&
                  pagadorRecebedorId != null &&
                  pagadorRecebedorId.isNotEmpty));

      final List<Map<String, dynamic>> ops = [];
      final Map<String, double> accountDeltas = {};
      void addAccountDelta(String? id, double delta) {
        if (id == null || id.isEmpty || delta == 0.0) return;
        accountDeltas[id] = (accountDeltas[id] ?? 0.0) + delta;
      }

      void applyConsolidationDelta(
        String txTipo,
        double txValor,
        String? srcConta,
        String? dstConta,
      ) {
        if (!effectiveConsolidada) return;
        if (txTipo == 'despesa' && srcConta != null) {
          addAccountDelta(srcConta, -txValor);
        } else if (txTipo == 'receita' && srcConta != null) {
          addAccountDelta(srcConta, txValor);
        } else if (txTipo == 'transferencia' &&
            srcConta != null &&
            dstConta != null) {
          addAccountDelta(srcConta, -txValor);
          addAccountDelta(dstConta, txValor);
        }
      }

      void stageDivisionOps(String txRowId, List<Map<String, dynamic>> divs) {
        for (final divItem in divs) {
          final String rawContato =
              (divItem['contatoResponsavel'] as String?) ?? '';
          final String resolvedContato = rawContato == '__self__'
              ? userContatoId
              : rawContato;
          if (resolvedContato.isEmpty) continue;
          final double rPeso = (divItem['peso'] as num?)?.toDouble() ?? 1.0;
          ops.add({
            'action': 'create',
            'databaseId': Core.databaseId,
            'tableId': Core.tableDivisaoTransacoes,
            'rowId': ID.unique(),
            'data': {
              'transacao': txRowId,
              'contatoResponsavel': resolvedContato,
              'peso': rPeso,
            },
          });
        }
      }

      void stageSelfDivisionOp(String txRowId) {
        if (userContatoId.isEmpty) return;
        ops.add({
          'action': 'create',
          'databaseId': Core.databaseId,
          'tableId': Core.tableDivisaoTransacoes,
          'rowId': ID.unique(),
          'data': {
            'transacao': txRowId,
            'contatoResponsavel': userContatoId,
            'peso': 1.0,
          },
        });
      }

      final List<
        ({
          String descricao,
          DateTime dataCompetencia,
          DateTime? dataCompra,
          String? faturaId,
        })
      >
      entries = [];
      DateTime? effectiveFimRecorrencia;
      final DateTime baseInputDate = isCardFlow
          ? baseDataCompra
          : dataCompetencia;

      if (recorrente) {
        final parcelas = RecorrenciaService.gerarParcelas(
          descricao: descricao,
          dataCompetencia: baseInputDate,
          recorrente: recorrente,
          recorrenciaIndeterminada: recorrenciaIndeterminada,
          tipoRecorrencia: tipoRecorrencia,
          frequencia: frequencia,
          totalParcelas: totalParcelas,
          parcelaInicio: parcelaInicio,
        );
        for (int i = 0; i < parcelas.length; i++) {
          final p = parcelas[i];
          if (isCardFlow && targetCartao != null && baseFatura != null) {
            final FaturaModel? parcelaFatura;
            if (i == 0) {
              parcelaFatura = baseFatura;
            } else if (TipoRecorrencia.fromString(tipoRecorrencia) ==
                TipoRecorrencia.mes) {
              parcelaFatura = await obterOuCriarFatura(
                cartao: targetCartao,
                ano: baseFatura.ano,
                mes: baseFatura.mes + (i * frequencia),
              );
            } else {
              final ciclo = CartaoFaturaService.determinarCompetenciaParaCompra(
                cartao: targetCartao,
                dataCompra: p.dataCompetencia,
              );
              parcelaFatura = await obterOuCriarFatura(
                cartao: targetCartao,
                ano: ciclo.ano,
                mes: ciclo.mes,
              );
            }
            if (parcelaFatura != null) {
              touchedFaturaIds.add(parcelaFatura.id);
              entries.add((
                descricao: p.descricao,
                dataCompetencia: parcelaFatura.dataVencimento,
                dataCompra: p.dataCompetencia,
                faturaId: parcelaFatura.id,
              ));
            }
          } else {
            entries.add((
              descricao: p.descricao,
              dataCompetencia: p.dataCompetencia,
              dataCompra: null,
              faturaId: null,
            ));
          }
        }
        effectiveFimRecorrencia =
            fimRecorrencia ??
            (entries.isNotEmpty ? entries.last.dataCompetencia : null);
      } else {
        if (isCardFlow && baseFatura != null) {
          touchedFaturaIds.add(baseFatura.id);
          entries.add((
            descricao: descricao,
            dataCompetencia: baseFatura.dataVencimento,
            dataCompra: baseDataCompra,
            faturaId: baseFatura.id,
          ));
        } else {
          entries.add((
            descricao: descricao,
            dataCompetencia: dataCompetencia,
            dataCompra: null,
            faturaId: null,
          ));
        }
      }

      Future<String?> maybeCreateRecorrencia() async {
        if (!recorrente) return null;
        return await repository.createRecorrenciaRow(
          tipoRecorrencia: tipoRecorrencia,
          frequencia: frequencia,
          totalParcelas: recorrenciaIndeterminada ? null : totalParcelas,
          parcelaInicio: recorrenciaIndeterminada ? null : parcelaInicio,
          fimRecorrencia: effectiveFimRecorrencia,
        );
      }

      if (isDivisionFlow && !isUserPayer) {
        // Case B: Another contact paid/received; create only user's share ('Partilha: ...')
        final userDiv = divisao.firstWhere(
          (d) =>
              d['contatoResponsavel'] == userContatoId ||
              d['contatoResponsavel'] == '__self__',
          orElse: () => {},
        );
        final double userWeight = userDiv.isNotEmpty
            ? ((userDiv['peso'] as num?)?.toDouble() ?? 0.0)
            : 0.0;
        final double userShareValue = valor * (userWeight / totalWeights);
        final String? refDevedor = tipo == 'receita'
            ? pagadorRecebedorId
            : null;
        final String? refCredor = tipo == 'despesa' ? pagadorRecebedorId : null;
        final String? recId = await maybeCreateRecorrencia();

        for (final entry in entries) {
          final String tRowId = ID.unique();
          ops.add({
            'action': 'create',
            'databaseId': Core.databaseId,
            'tableId': Core.tableTransacoes,
            'rowId': tRowId,
            'data': {
              'descricao': 'Partilha: ${entry.descricao}',
              'valor': userShareValue,
              'tipo': tipo,
              'dataCompetencia': entry.dataCompetencia.toIso8601String(),
              if (entry.dataCompra != null)
                'dataCompra': entry.dataCompra!.toIso8601String(),
              'conta': effectiveContaId,
              if (isCardFlow) 'cartaoCredito': targetCartao?.id,
              if (entry.faturaId != null) 'fatura': entry.faturaId,
              'consolidada': effectiveConsolidada,
              'categoria': categoriaId,
              'recorrencia': ?recId,
              'devedorContato': refDevedor,
              'credorContato': refCredor,
            },
          });
          applyConsolidationDelta(tipo, userShareValue, effectiveContaId, null);
          stageSelfDivisionOp(tRowId);
        }
      } else {
        // Normal transaction OR Case A (user paid/received for third parties)
        final String? recId = await maybeCreateRecorrencia();
        for (final entry in entries) {
          final String tRowId = ID.unique();
          ops.add({
            'action': 'create',
            'databaseId': Core.databaseId,
            'tableId': Core.tableTransacoes,
            'rowId': tRowId,
            'data': {
              'descricao': entry.descricao,
              'valor': valor,
              'tipo': tipo,
              'dataCompetencia': entry.dataCompetencia.toIso8601String(),
              if (entry.dataCompra != null)
                'dataCompra': entry.dataCompra!.toIso8601String(),
              'conta': effectiveContaId,
              'contaDestino': effectiveContaDestinoId,
              if (isCardFlow) 'cartaoCredito': targetCartao?.id,
              if (entry.faturaId != null) 'fatura': entry.faturaId,
              'consolidada': effectiveConsolidada,
              'categoria': categoriaId,
              'recorrencia': ?recId,
              'devedorContato': devedorContatoId,
              'credorContato': credorContatoId,
            },
          });
          applyConsolidationDelta(
            tipo,
            valor,
            effectiveContaId,
            effectiveContaDestinoId,
          );
          stageDivisionOps(tRowId, divisao);
        }

        if (isDivisionFlow && isUserPayer) {
          // Generate always-pending ('consolidada: false') refund transactions per external participant
          for (final divItem in divisao) {
            final String rContato =
                (divItem['contatoResponsavel'] as String?) ?? '';
            if (rContato.isEmpty ||
                rContato == userContatoId ||
                rContato == '__self__') {
              continue;
            }
            final double rPeso = (divItem['peso'] as num?)?.toDouble() ?? 0.0;
            if (rPeso <= 0) continue;

            final double shareValue = valor * (rPeso / totalWeights);
            final String refundType = tipo == 'despesa' ? 'receita' : 'despesa';
            final String? refDevedor = refundType == 'receita'
                ? rContato
                : null;
            final String? refCredor = refundType == 'despesa' ? rContato : null;
            final String? refundRecId = await maybeCreateRecorrencia();

            for (final entry in entries) {
              final String rRowId = ID.unique();
              ops.add({
                'action': 'create',
                'databaseId': Core.databaseId,
                'tableId': Core.tableTransacoes,
                'rowId': rRowId,
                'data': {
                  'descricao': 'Reembolso: ${entry.descricao}',
                  'valor': shareValue,
                  'tipo': refundType,
                  'dataCompetencia': entry.dataCompetencia.toIso8601String(),
                  'conta': effectiveContaId,
                  'consolidada': false,
                  'categoria': categoriaId,
                  'recorrencia': ?refundRecId,
                  'devedorContato': refDevedor,
                  'credorContato': refCredor,
                },
              });
              stageSelfDivisionOp(rRowId);
            }
          }
        }
      }

      for (final entry in accountDeltas.entries) {
        if (entry.value != 0.0) {
          await updateAccountBalance(entry.key, entry.value);
        }
      }

      if (ops.isNotEmpty) {
        await repository.executeBatchOperations(ops);
      }

      if (touchedFaturaIds.isNotEmpty) {
        await _recalcularESalvarFaturas(touchedFaturaIds);
      }

      FinancasController.defaultDataCompetencia = entries.isNotEmpty
          ? entries.first.dataCompetencia
          : dataCompetencia;
      await loadDocuments();
      return true;
    } catch (e) {
      log('Error creating transaction: $e');
      return false;
    }
  }

  void _accumulateBalanceRevert(
    TransacaoModel t,
    void Function(String? id, double delta) addAccountDelta,
  ) {
    if (!t.consolidada) return;
    if ((t.tipo == 'despesa' || t.isPagamentoFatura) && t.conta != null) {
      addAccountDelta(t.conta!.id, t.valor);
    } else if (t.tipo == 'receita' && t.conta != null) {
      addAccountDelta(t.conta!.id, -t.valor);
    } else if (t.tipo == 'transferencia' &&
        t.conta != null &&
        t.contaDestino != null) {
      addAccountDelta(t.conta!.id, t.valor);
      addAccountDelta(t.contaDestino!.id, -t.valor);
    }
  }

  void _accumulateBalanceApply(
    String tipo,
    double valor,
    bool consolidada,
    String? contaId,
    String? contaDestinoId,
    void Function(String? id, double delta) addAccountDelta,
  ) {
    if (!consolidada) return;
    if ((tipo == 'despesa' || tipo == TipoTransacao.pagamentoFatura.value) &&
        contaId != null) {
      addAccountDelta(contaId, -valor);
    } else if (tipo == 'receita' && contaId != null) {
      addAccountDelta(contaId, valor);
    } else if (tipo == 'transferencia' &&
        contaId != null &&
        contaDestinoId != null) {
      addAccountDelta(contaId, -valor);
      addAccountDelta(contaDestinoId, valor);
    }
  }

  Future<bool> updateTransacao({
    required String id,
    required String descricao,
    required double valor,
    required String tipo,
    required DateTime dataCompetencia,
    required String? contaId,
    required String? contaDestinoId,
    required bool consolidada,
    required String? categoriaId,
    required List<Map<String, dynamic>>
    divisao, // List of {contatoResponsavel, peso}
    String? optionRecorrencia, // 'only_current', 'current_and_future', 'all'
    String? devedorContatoId,
    String? credorContatoId,
    int? parcelaInicio,
    String? tipoRecorrencia,
    int? frequencia,
    int? totalParcelas,
    String? cartaoCreditoId,
    String? faturaId,
    DateTime? dataCompra,
  }) async {
    try {
      final String user = await _resolveCurrentUserId();
      final List<Map<String, dynamic>> ops = [];
      final Map<String, double> accountDeltas = {};
      void addAccountDelta(String? cId, double amount) {
        if (cId != null && cId.isNotEmpty && amount != 0.0) {
          accountDeltas[cId] = (accountDeltas[cId] ?? 0.0) + amount;
        }
      }

      // Find original transaction to check if consolidated state or amount changed
      final original = transacoesList.firstWhere((t) => t.id == id);
      final Set<String> touchedFaturaIds = {};
      if (original.fatura != null && original.fatura!.id.isNotEmpty) {
        touchedFaturaIds.add(original.fatura!.id);
      }

      // 1. Revert original balance effects if it was consolidated
      _accumulateBalanceRevert(original, addAccountDelta);

      final bool isCardFlow =
          cartaoCreditoId != null &&
          cartaoCreditoId.isNotEmpty &&
          tipo != TipoTransacao.transferencia.value &&
          tipo != TipoTransacao.pagamentoFatura.value;

      CartaoCreditoModel? targetCartao;
      FaturaModel? mainFatura;
      final bool effectiveConsolidada = !isCardFlow && consolidada;
      final String? effectiveContaId = isCardFlow ? null : contaId;
      final String? effectiveContaDestinoId = isCardFlow
          ? null
          : contaDestinoId;
      final DateTime? effectiveDataCompra = isCardFlow
          ? (dataCompra ?? original.dataCompra ?? dataCompetencia)
          : null;
      DateTime effectiveDataCompetencia = dataCompetencia;

      if (isCardFlow) {
        targetCartao = await _findCartaoById(cartaoCreditoId, user);
        if (targetCartao == null) return false;
        if (faturaId != null && faturaId.isNotEmpty) {
          mainFatura = await _findFaturaById(faturaId, user);
        }
        if (mainFatura == null) {
          final ciclo = CartaoFaturaService.determinarCompetenciaParaCompra(
            cartao: targetCartao,
            dataCompra: effectiveDataCompra!,
          );
          mainFatura = await obterOuCriarFatura(
            cartao: targetCartao,
            ano: ciclo.ano,
            mes: ciclo.mes,
          );
        }
        if (mainFatura == null) return false;
        touchedFaturaIds.add(mainFatura.id);
        effectiveDataCompetencia = mainFatura.dataVencimento;
      }

      Future<({DateTime dataCompetencia, DateTime? dataCompra, String? faturaId})>
      resolveStepDates(
        DateTime baseInput,
        String stepTipoRec,
        int stepFreq,
        int stepOffset,
      ) async {
        final DateTime stepped = RecorrenciaService.calcularDataParcela(
          dataBase: baseInput,
          tipoRecorrencia: stepTipoRec,
          frequencia: stepFreq,
          stepIndex: stepOffset,
        );
        if (!isCardFlow || targetCartao == null || mainFatura == null) {
          return (
            dataCompetencia: stepped,
            dataCompra: null,
            faturaId: null,
          );
        }
        final FaturaModel? stepFatura;
        if (stepOffset == 0) {
          stepFatura = mainFatura;
        } else if (TipoRecorrencia.fromString(stepTipoRec) ==
            TipoRecorrencia.mes) {
          stepFatura = await obterOuCriarFatura(
            cartao: targetCartao,
            ano: mainFatura.ano,
            mes: mainFatura.mes + (stepOffset * stepFreq),
          );
        } else {
          final ciclo = CartaoFaturaService.determinarCompetenciaParaCompra(
            cartao: targetCartao,
            dataCompra: stepped,
          );
          stepFatura = await obterOuCriarFatura(
            cartao: targetCartao,
            ano: ciclo.ano,
            mes: ciclo.mes,
          );
        }
        if (stepFatura != null) {
          touchedFaturaIds.add(stepFatura.id);
        }
        return (
          dataCompetencia: stepFatura?.dataVencimento ?? effectiveDataCompetencia,
          dataCompra: stepped,
          faturaId: stepFatura?.id,
        );
      }

      String? updatedRecId = original.recorrencia?.id;
      String newMainDesc = descricao;

      if (optionRecorrencia == 'new_recurrence') {
        final String newRecId = await repository.createRecorrenciaRow(
          tipoRecorrencia: tipoRecorrencia ?? 'mês',
          frequencia: frequencia ?? 1,
          totalParcelas: totalParcelas,
          parcelaInicio: parcelaInicio ?? 1,
        );
        updatedRecId = newRecId;

        String baseDesc = descricao;
        final matchClean = RegExp(r'^(.*?)\s*\(Parcela\s+\d+/\d+\)$')
            .firstMatch(descricao);
        if (matchClean != null) {
          baseDesc = matchClean.group(1)!;
        }

        final int startParcel = parcelaInicio ?? 1;
        newMainDesc = totalParcelas == null
            ? baseDesc
            : '$baseDesc (Parcela $startParcel/$totalParcelas)';

        final int remainingParcels = totalParcelas != null
            ? (totalParcelas - startParcel + 1)
            : 1;
        final int loopLimit = totalParcelas == null ? 24 : remainingParcels;
        final DateTime baseInput = isCardFlow
            ? effectiveDataCompra!
            : effectiveDataCompetencia;

        for (int i = 2; i <= loopLimit; i++) {
          final stepDates = await resolveStepDates(
            baseInput,
            tipoRecorrencia ?? 'mês',
            frequencia ?? 1,
            i - 1,
          );
          final int nextParcel = startParcel + i - 1;
          final String descFinal = totalParcelas == null
              ? baseDesc
              : '$baseDesc (Parcela $nextParcel/$totalParcelas)';
          final String newTxId = ID.unique();

          ops.add({
            'action': 'create',
            'databaseId': Core.databaseId,
            'tableId': Core.tableTransacoes,
            'rowId': newTxId,
            'data': {
              'descricao': descFinal,
              'valor': valor,
              'tipo': tipo,
              'dataCompetencia': stepDates.dataCompetencia.toIso8601String(),
              if (stepDates.dataCompra != null)
                'dataCompra': stepDates.dataCompra!.toIso8601String(),
              'conta': effectiveContaId,
              'contaDestino': effectiveContaDestinoId,
              if (isCardFlow) 'cartaoCredito': targetCartao?.id,
              if (stepDates.faturaId != null) 'fatura': stepDates.faturaId,
              'consolidada': false,
              'categoria': categoriaId,
              'recorrencia': newRecId,
              'devedorContato': devedorContatoId,
              'credorContato': credorContatoId,
            },
          });

          for (final divItem in divisao) {
            final String rContato = divItem['contatoResponsavel'] as String;
            final double rPeso = (divItem['peso'] as num).toDouble();
            ops.add({
              'action': 'create',
              'databaseId': Core.databaseId,
              'tableId': Core.tableDivisaoTransacoes,
              'rowId': ID.unique(),
              'data': {
                'transacao': newTxId,
                'contatoResponsavel': rContato,
                'peso': rPeso,
              },
            });
          }
        }
      } else if (original.recorrencia != null && optionRecorrencia != null) {
        if (optionRecorrencia == 'only_current') {
          final parcelSuffixRegex = RegExp(
            r'^(.*?)\s*(\(Parcela\s+\d+/\d+\))$',
          );
          final trimmedDesc = descricao.trim();

          // Check if ONLY consolidada status was changed
          String cleanDesc(String d) {
            final m = parcelSuffixRegex.firstMatch(d.trim());
            return m != null ? m.group(1)!.trim() : d.trim();
          }

          final bool isOnlyConsolidationChanged =
              cleanDesc(trimmedDesc) == cleanDesc(original.descricao) &&
              (valor - original.valor).abs() < 0.001 &&
              tipo == original.tipo &&
              effectiveDataCompetencia.isAtSameMomentAs(
                original.dataCompetencia,
              ) &&
              effectiveContaId == original.conta?.id &&
              effectiveContaDestinoId == original.contaDestino?.id &&
              (isCardFlow ? targetCartao?.id : null) ==
                  original.cartaoCredito?.id &&
              (isCardFlow ? mainFatura?.id : null) == original.fatura?.id &&
              categoriaId == original.categoria?.id &&
              devedorContatoId == original.devedorContato?.id &&
              credorContatoId == original.credorContato?.id;

          if (isOnlyConsolidationChanged) {
            updatedRecId = original.recorrencia?.id;
          } else {
            updatedRecId = null;
          }

          final origSuffixMatch = parcelSuffixRegex.firstMatch(
            original.descricao.trim(),
          );
          final String? originalParcelSuffix = origSuffixMatch?.group(2);
          final bool inputHasParcelSuffix = parcelSuffixRegex.hasMatch(
            trimmedDesc,
          );

          if (originalParcelSuffix != null && !inputHasParcelSuffix) {
            newMainDesc = trimmedDesc.isEmpty
                ? originalParcelSuffix
                : '$trimmedDesc $originalParcelSuffix';
          } else {
            newMainDesc = trimmedDesc;
          }
        } else {
          final allRecTrans = await repository.getRecurrenceSeries(
            recurrenceId: original.recorrencia!.id,
          );

          if (optionRecorrencia == 'current_and_future') {
            final originalRec = original.recorrencia!;

            // Rebuild description base without (Parcela X/Y)
            String baseDesc = descricao;
            final matchDescClean = RegExp(r'^(.*?)\s*\(Parcela\s+\d+/\d+\)$')
                .firstMatch(descricao);
            if (matchDescClean != null) {
              baseDesc = matchDescClean.group(1)!;
            }

            // Detect current installment number
            final matchOrigDesc = RegExp(r'\(Parcela\s+(\d+)/(\d+)\)')
                .firstMatch(original.descricao);
            final int? origParcelFromDesc = matchOrigDesc != null
                ? int.tryParse(matchOrigDesc.group(1)!)
                : null;
            final int currentParcel =
                parcelaInicio ??
                origParcelFromDesc ??
                originalRec.parcelaInicio ??
                1;

            final String finalPeriod =
                tipoRecorrencia ?? originalRec.tipoRecorrencia;
            final int finalFreq = frequencia ?? originalRec.frequencia ?? 1;

            // Sort past and future transactions chronologically
            final pastTrans =
                allRecTrans
                    .where(
                      (t) =>
                          t.id != original.id &&
                          t.dataCompetencia.isBefore(original.dataCompetencia),
                    )
                    .toList()
                  ..sort(
                    (a, b) => a.dataCompetencia.compareTo(b.dataCompetencia),
                  );

            final futureTrans = allRecTrans
                .where(
                  (t) =>
                      t.id != original.id &&
                      t.dataCompetencia.isAfter(original.dataCompetencia),
                )
                .toList();
            futureTrans.sort(
              (a, b) => a.dataCompetencia.compareTo(b.dataCompetencia),
            );

            newMainDesc = totalParcelas == null
                ? baseDesc
                : '$baseDesc (Parcela $currentParcel/$totalParcelas)';

            final int neededFutureCount;
            if (totalParcelas != null) {
              neededFutureCount = (totalParcelas - currentParcel).clamp(0, 999);
            } else {
              neededFutureCount = futureTrans.isNotEmpty
                  ? futureTrans.length
                  : 23;
            }

            final DateTime newSeriesFimRecorrencia =
                RecorrenciaService.calcularDataParcela(
                  dataBase: effectiveDataCompetencia,
                  tipoRecorrencia: finalPeriod,
                  frequencia: finalFreq,
                  stepIndex: neededFutureCount,
                );

            // Create new recurrence row for current and future
            final newRecId = await repository.createRecorrenciaRow(
              tipoRecorrencia: finalPeriod,
              frequencia: finalFreq,
              totalParcelas: totalParcelas,
              parcelaInicio: currentParcel,
              fimRecorrencia: newSeriesFimRecorrencia,
            );
            updatedRecId = newRecId;

            // Terminate or delete original recurrence rule so it never spawns duplicate future transactions
            if (pastTrans.isEmpty) {
              ops.add({
                'action': 'delete',
                'databaseId': Core.databaseId,
                'tableId': Core.tableTransacaoRecorrencias,
                'rowId': originalRec.id,
              });
            } else {
              final int origStartParcel = originalRec.parcelaInicio ?? 1;
              final int oldSeriesTotalParcelas =
                  origStartParcel + pastTrans.length - 1;
              final DateTime lastPastDate = pastTrans.last.dataCompetencia;
              ops.add({
                'action': 'update',
                'databaseId': Core.databaseId,
                'tableId': Core.tableTransacaoRecorrencias,
                'rowId': originalRec.id,
                'data': {
                  'totalParcelas': oldSeriesTotalParcelas,
                  'fimRecorrencia': lastPastDate.toIso8601String(),
                },
              });
            }

            final int existingCount = futureTrans.length;
            final int updateCount = existingCount < neededFutureCount
                ? existingCount
                : neededFutureCount;
            final DateTime baseInput = isCardFlow
                ? effectiveDataCompra!
                : effectiveDataCompetencia;

            // 1. Update existing future transactions up to updateCount
            for (int j = 0; j < updateCount; j++) {
              final t = futureTrans[j];
              if (t.fatura != null && t.fatura!.id.isNotEmpty) {
                touchedFaturaIds.add(t.fatura!.id);
              }
              _accumulateBalanceRevert(t, addAccountDelta);

              final stepDates = await resolveStepDates(
                baseInput,
                finalPeriod,
                finalFreq,
                j + 1,
              );

              final int nextParcel = currentParcel + j + 1;
              final String newDesc = totalParcelas == null
                  ? baseDesc
                  : '$baseDesc (Parcela $nextParcel/$totalParcelas)';

              ops.add({
                'action': 'update',
                'databaseId': Core.databaseId,
                'tableId': Core.tableTransacoes,
                'rowId': t.id,
                'data': {
                  'descricao': newDesc,
                  'valor': valor,
                  'tipo': tipo,
                  'dataCompetencia': stepDates.dataCompetencia.toIso8601String(),
                  'dataCompra': stepDates.dataCompra?.toIso8601String(),
                  'conta': effectiveContaId,
                  'contaDestino': effectiveContaDestinoId,
                  'cartaoCredito': isCardFlow ? targetCartao?.id : null,
                  'fatura': stepDates.faturaId,
                  'consolidada': effectiveConsolidada,
                  'categoria': categoriaId,
                  'recorrencia': updatedRecId,
                  'devedorContato': devedorContatoId,
                  'credorContato': credorContatoId,
                },
              });

              _accumulateBalanceApply(
                tipo,
                valor,
                effectiveConsolidada,
                effectiveContaId,
                effectiveContaDestinoId,
                addAccountDelta,
              );

              // Stage division deletes and creates
              for (final oldDiv in t.divisoes) {
                ops.add({
                  'action': 'delete',
                  'databaseId': Core.databaseId,
                  'tableId': Core.tableDivisaoTransacoes,
                  'rowId': oldDiv.id,
                });
              }
              for (final divItem in divisao) {
                final String rContato = divItem['contatoResponsavel'] as String;
                final double rPeso = (divItem['peso'] as num).toDouble();
                ops.add({
                  'action': 'create',
                  'databaseId': Core.databaseId,
                  'tableId': Core.tableDivisaoTransacoes,
                  'rowId': ID.unique(),
                  'data': {
                    'transacao': t.id,
                    'contatoResponsavel': rContato,
                    'peso': rPeso,
                  },
                });
              }
            }

            // 2. Delete excess future transactions if needed
            for (int j = neededFutureCount; j < existingCount; j++) {
              final t = futureTrans[j];
              if (t.fatura != null && t.fatura!.id.isNotEmpty) {
                touchedFaturaIds.add(t.fatura!.id);
              }
              _accumulateBalanceRevert(t, addAccountDelta);

              for (final oldDiv in t.divisoes) {
                ops.add({
                  'action': 'delete',
                  'databaseId': Core.databaseId,
                  'tableId': Core.tableDivisaoTransacoes,
                  'rowId': oldDiv.id,
                });
              }

              ops.add({
                'action': 'delete',
                'databaseId': Core.databaseId,
                'tableId': Core.tableTransacoes,
                'rowId': t.id,
              });
            }

            // 3. Create missing future transactions if needed
            for (int j = existingCount; j < neededFutureCount; j++) {
              final stepDates = await resolveStepDates(
                baseInput,
                finalPeriod,
                finalFreq,
                j + 1,
              );

              final int nextParcel = currentParcel + j + 1;
              final String newDesc = totalParcelas == null
                  ? baseDesc
                  : '$baseDesc (Parcela $nextParcel/$totalParcelas)';
              final String newTxId = ID.unique();

              ops.add({
                'action': 'create',
                'databaseId': Core.databaseId,
                'tableId': Core.tableTransacoes,
                'rowId': newTxId,
                'data': {
                  'descricao': newDesc,
                  'valor': valor,
                  'tipo': tipo,
                  'dataCompetencia': stepDates.dataCompetencia.toIso8601String(),
                  if (stepDates.dataCompra != null)
                    'dataCompra': stepDates.dataCompra!.toIso8601String(),
                  'conta': effectiveContaId,
                  'contaDestino': effectiveContaDestinoId,
                  if (isCardFlow) 'cartaoCredito': targetCartao?.id,
                  if (stepDates.faturaId != null) 'fatura': stepDates.faturaId,
                  'consolidada': false,
                  'categoria': categoriaId,
                  'recorrencia': updatedRecId,
                  'devedorContato': devedorContatoId,
                  'credorContato': credorContatoId,
                },
              });

              for (final divItem in divisao) {
                final String rContato = divItem['contatoResponsavel'] as String;
                final double rPeso = (divItem['peso'] as num).toDouble();
                ops.add({
                  'action': 'create',
                  'databaseId': Core.databaseId,
                  'tableId': Core.tableDivisaoTransacoes,
                  'rowId': ID.unique(),
                  'data': {
                    'transacao': newTxId,
                    'contatoResponsavel': rContato,
                    'peso': rPeso,
                  },
                });
              }
            }
          } else if (optionRecorrencia == 'all') {
            final allSeriesTrans = List<TransacaoModel>.from(allRecTrans);
            if (!allSeriesTrans.any((t) => t.id == original.id)) {
              allSeriesTrans.add(original);
            }
            allSeriesTrans.sort(
              (a, b) => a.dataCompetencia.compareTo(b.dataCompetencia),
            );

            final int idxEdit = allSeriesTrans.indexWhere(
              (t) => t.id == original.id,
            );

            final String finalPeriod =
                tipoRecorrencia ?? original.recorrencia!.tipoRecorrencia;
            final int finalFreq =
                frequencia ?? original.recorrencia!.frequencia ?? 1;

            // Rebuild base description
            String baseDesc = descricao;
            final matchClean = RegExp(r'^(.*?)\s*\(Parcela\s+\d+/\d+\)$')
                .firstMatch(descricao);
            if (matchClean != null) {
              baseDesc = matchClean.group(1)!;
            }

            // Identify start parcel of the series
            final matchFirst = RegExp(r'\(Parcela\s+(\d+)/(\d+)\)')
                .firstMatch(allSeriesTrans.first.descricao);
            final int? firstDescParcel = matchFirst != null
                ? int.tryParse(matchFirst.group(1)!)
                : null;

            final int startParcel;
            if (firstDescParcel != null) {
              startParcel = firstDescParcel;
            } else if (parcelaInicio != null && idxEdit != -1) {
              startParcel = (parcelaInicio - idxEdit).clamp(1, 999);
            } else {
              startParcel = original.recorrencia?.parcelaInicio ?? 1;
            }

            // Update recurrence row
            await repository.updateRow(
              tableId: Core.tableTransacaoRecorrencias,
              rowId: original.recorrencia!.id,
              data: {
                'tipoRecorrencia': ?tipoRecorrencia,
                'frequencia': ?frequencia,
                'totalParcelas': totalParcelas,
                'parcelaInicio': startParcel,
              },
            );

            final int neededTotalCount;
            if (totalParcelas != null) {
              neededTotalCount = (totalParcelas - startParcel + 1).clamp(
                1,
                999,
              );
            } else {
              neededTotalCount = allSeriesTrans.isNotEmpty
                  ? allSeriesTrans.length
                  : 24;
            }

            final int existingCount = allSeriesTrans.length;
            final int updateCount = existingCount < neededTotalCount
                ? existingCount
                : neededTotalCount;

            final int currentParcel =
                startParcel + (idxEdit != -1 ? idxEdit : 0);
            newMainDesc = totalParcelas == null
                ? baseDesc
                : '$baseDesc (Parcela $currentParcel/$totalParcelas)';
            final DateTime baseInput = isCardFlow
                ? effectiveDataCompra!
                : effectiveDataCompetencia;

            // 1. Update existing transactions
            for (int j = 0; j < updateCount; j++) {
              final t = allSeriesTrans[j];
              if (t.id == original.id) continue;
              if (t.fatura != null && t.fatura!.id.isNotEmpty) {
                touchedFaturaIds.add(t.fatura!.id);
              }
              _accumulateBalanceRevert(t, addAccountDelta);

              final int offset = j - idxEdit;
              final stepDates = await resolveStepDates(
                baseInput,
                finalPeriod,
                finalFreq,
                offset,
              );

              final int nextParcel = startParcel + j;
              final String newDesc = totalParcelas == null
                  ? baseDesc
                  : '$baseDesc (Parcela $nextParcel/$totalParcelas)';

              ops.add({
                'action': 'update',
                'databaseId': Core.databaseId,
                'tableId': Core.tableTransacoes,
                'rowId': t.id,
                'data': {
                  'descricao': newDesc,
                  'valor': valor,
                  'tipo': tipo,
                  'dataCompetencia': stepDates.dataCompetencia.toIso8601String(),
                  'dataCompra': stepDates.dataCompra?.toIso8601String(),
                  'conta': effectiveContaId,
                  'contaDestino': effectiveContaDestinoId,
                  'cartaoCredito': isCardFlow ? targetCartao?.id : null,
                  'fatura': stepDates.faturaId,
                  'consolidada': effectiveConsolidada,
                  'categoria': categoriaId,
                  'devedorContato': devedorContatoId,
                  'credorContato': credorContatoId,
                },
              });

              _accumulateBalanceApply(
                tipo,
                valor,
                effectiveConsolidada,
                effectiveContaId,
                effectiveContaDestinoId,
                addAccountDelta,
              );

              for (final oldDiv in t.divisoes) {
                ops.add({
                  'action': 'delete',
                  'databaseId': Core.databaseId,
                  'tableId': Core.tableDivisaoTransacoes,
                  'rowId': oldDiv.id,
                });
              }
              for (final divItem in divisao) {
                final String rContato = divItem['contatoResponsavel'] as String;
                final double rPeso = (divItem['peso'] as num).toDouble();
                ops.add({
                  'action': 'create',
                  'databaseId': Core.databaseId,
                  'tableId': Core.tableDivisaoTransacoes,
                  'rowId': ID.unique(),
                  'data': {
                    'transacao': t.id,
                    'contatoResponsavel': rContato,
                    'peso': rPeso,
                  },
                });
              }
            }

            // 2. Delete excess transactions if series was shortened
            for (int j = neededTotalCount; j < existingCount; j++) {
              final t = allSeriesTrans[j];
              if (t.id == original.id) continue;
              if (t.fatura != null && t.fatura!.id.isNotEmpty) {
                touchedFaturaIds.add(t.fatura!.id);
              }
              _accumulateBalanceRevert(t, addAccountDelta);

              for (final oldDiv in t.divisoes) {
                ops.add({
                  'action': 'delete',
                  'databaseId': Core.databaseId,
                  'tableId': Core.tableDivisaoTransacoes,
                  'rowId': oldDiv.id,
                });
              }

              ops.add({
                'action': 'delete',
                'databaseId': Core.databaseId,
                'tableId': Core.tableTransacoes,
                'rowId': t.id,
              });
            }

            // 3. Create missing transactions if series was expanded
            for (int j = existingCount; j < neededTotalCount; j++) {
              final int offset = j - idxEdit;
              final stepDates = await resolveStepDates(
                baseInput,
                finalPeriod,
                finalFreq,
                offset,
              );

              final int nextParcel = startParcel + j;
              final String newDesc = totalParcelas == null
                  ? baseDesc
                  : '$baseDesc (Parcela $nextParcel/$totalParcelas)';
              final String newTxId = ID.unique();

              ops.add({
                'action': 'create',
                'databaseId': Core.databaseId,
                'tableId': Core.tableTransacoes,
                'rowId': newTxId,
                'data': {
                  'descricao': newDesc,
                  'valor': valor,
                  'tipo': tipo,
                  'dataCompetencia': stepDates.dataCompetencia.toIso8601String(),
                  if (stepDates.dataCompra != null)
                    'dataCompra': stepDates.dataCompra!.toIso8601String(),
                  'conta': effectiveContaId,
                  'contaDestino': effectiveContaDestinoId,
                  if (isCardFlow) 'cartaoCredito': targetCartao?.id,
                  if (stepDates.faturaId != null) 'fatura': stepDates.faturaId,
                  'consolidada': false,
                  'categoria': categoriaId,
                  'recorrencia': original.recorrencia!.id,
                  'devedorContato': devedorContatoId,
                  'credorContato': credorContatoId,
                },
              });

              for (final divItem in divisao) {
                final String rContato = divItem['contatoResponsavel'] as String;
                final double rPeso = (divItem['peso'] as num).toDouble();
                ops.add({
                  'action': 'create',
                  'databaseId': Core.databaseId,
                  'tableId': Core.tableDivisaoTransacoes,
                  'rowId': ID.unique(),
                  'data': {
                    'transacao': newTxId,
                    'contatoResponsavel': rContato,
                    'peso': rPeso,
                  },
                });
              }
            }
          }
        }
      }

      // 2. Stage current transaction update
      ops.add({
        'action': 'update',
        'databaseId': Core.databaseId,
        'tableId': Core.tableTransacoes, // transacoes
        'rowId': id,
        'data': {
          'descricao': newMainDesc,
          'valor': valor,
          'tipo': tipo,
          'dataCompetencia': effectiveDataCompetencia.toIso8601String(),
          'dataCompra': effectiveDataCompra?.toIso8601String(),
          'conta': effectiveContaId,
          'contaDestino': effectiveContaDestinoId,
          'cartaoCredito': isCardFlow ? targetCartao?.id : null,
          'fatura': isCardFlow ? mainFatura?.id : null,
          'consolidada': effectiveConsolidada,
          'categoria': categoriaId,
          'recorrencia': updatedRecId,
          'devedorContato': devedorContatoId,
          'credorContato': credorContatoId,
        },
      });

      // Apply new balance effects if consolidated
      _accumulateBalanceApply(
        tipo,
        valor,
        effectiveConsolidada,
        effectiveContaId,
        effectiveContaDestinoId,
        addAccountDelta,
      );

      // 4. Stage division rows (delete old and write new)
      for (final oldDiv in original.divisoes) {
        ops.add({
          'action': 'delete',
          'databaseId': Core.databaseId,
          'tableId': Core.tableDivisaoTransacoes,
          'rowId': oldDiv.id,
        });
      }

      for (final divItem in divisao) {
        final String rContato = divItem['contatoResponsavel'] as String;
        final double rPeso = (divItem['peso'] as num).toDouble();
        ops.add({
          'action': 'create',
          'databaseId': Core.databaseId,
          'tableId': Core.tableDivisaoTransacoes,
          'rowId': ID.unique(),
          'data': {
            'transacao': id,
            'contatoResponsavel': rContato,
            'peso': rPeso,
          },
        });
      }

      // Apply net account balance updates once
      for (final entry in accountDeltas.entries) {
        if (entry.value != 0.0) {
          await updateAccountBalance(entry.key, entry.value);
        }
      }

      if (ops.isNotEmpty) {
        await repository.executeBatchOperations(ops);
      }

      if (touchedFaturaIds.isNotEmpty) {
        await _recalcularESalvarFaturas(touchedFaturaIds);
      }

      await loadDocuments();
      return true;
    } catch (e) {
      log('Error updating transaction: $e');
      return false;
    }
  }

  Future<bool> batchUpdateTransactions({
    required List<String> transIds,
    required String action, // 'consolidar' | 'dataCompetencia' | 'conta' | 'cartao'
    required dynamic newValue, // bool | DateTime | String
    required String
    recurrenceOption, // 'only_current' | 'current_and_future' | 'all'
  }) async {
    try {
      final String user = await _resolveCurrentUserId();
      final List<Map<String, dynamic>> ops = [];
      final List<TransacaoModel> targetTransactions = [];
      final Set<String> touchedFaturaIds = {};

      for (final id in transIds) {
        final matches = transacoesList.where((t) => t.id == id);
        if (matches.isEmpty) continue;
        final original = matches.first;

        List<TransacaoModel> seriesToUpdate = [];
        if (original.recorrencia != null &&
            original.recorrencia!.id.isNotEmpty &&
            recurrenceOption != 'only_current') {
          final allRecTrans = await repository.getRecurrenceSeries(
            recurrenceId: original.recorrencia!.id,
          );

          if (recurrenceOption == 'all') {
            seriesToUpdate = allRecTrans;
          } else if (recurrenceOption == 'current_and_future') {
            seriesToUpdate = allRecTrans
                .where(
                  (t) =>
                      t.dataCompetencia.isAtSameMomentAs(
                        original.dataCompetencia,
                      ) ||
                      t.dataCompetencia.isAfter(original.dataCompetencia),
                )
                .toList();
          }
        } else {
          seriesToUpdate = [original];
        }

        for (final t in seriesToUpdate) {
          if (!targetTransactions.any((item) => item.id == t.id)) {
            targetTransactions.add(t);
          }
        }
      }

      if (action == 'consolidar') {
        targetTransactions.removeWhere((t) => t.isCartaoCredito);
        if (targetTransactions.isEmpty) {
          return true;
        }
      }

      final Map<String, double> accountDeltas = {};
      void addAccountDelta(String? id, double delta) {
        if (id == null || id.isEmpty) return;
        accountDeltas[id] = (accountDeltas[id] ?? 0.0) + delta;
      }

      // Revert account balances for target transactions that are currently consolidated
      for (final t in targetTransactions) {
        _accumulateBalanceRevert(t, addAccountDelta);
      }

      // Prepare updates
      for (final t in targetTransactions) {
        final Map<String, dynamic> updateData = {};
        if (t.fatura != null && t.fatura!.id.isNotEmpty) {
          touchedFaturaIds.add(t.fatura!.id);
        }

        if (action == 'consolidar') {
          updateData['consolidada'] = newValue as bool;
        } else if (action == 'dataCompetencia') {
          final DateTime newDate = newValue as DateTime;
          DateTime effectiveNewDate = newDate;
          if (!transIds.contains(t.id)) {
            TransacaoModel? originalForT;
            for (final origId in transIds) {
              final matchesOrig = transacoesList.where((o) => o.id == origId);
              if (matchesOrig.isEmpty) continue;
              final orig = matchesOrig.first;
              if (t.recorrencia != null &&
                  t.recorrencia!.id.isNotEmpty &&
                  orig.recorrencia != null &&
                  orig.recorrencia!.id.isNotEmpty &&
                  t.recorrencia!.id == orig.recorrencia!.id) {
                if (orig.dataCompetencia.isBefore(t.dataCompetencia)) {
                  if (originalForT == null ||
                      orig.dataCompetencia.isAfter(
                        originalForT.dataCompetencia,
                      )) {
                    originalForT = orig;
                  }
                }
              }
            }

            if (originalForT != null) {
              final DateTime origRef = originalForT.isCartaoCredito
                  ? (originalForT.dataCompra ?? originalForT.dataCompetencia)
                  : originalForT.dataCompetencia;
              final DateTime tRef = t.isCartaoCredito
                  ? (t.dataCompra ?? t.dataCompetencia)
                  : t.dataCompetencia;
              final delta = newDate.difference(origRef);
              effectiveNewDate = tRef.add(delta);
            }
          }

          if (t.isCartaoCredito && t.cartaoCredito != null) {
            final cartao =
                await _findCartaoById(t.cartaoCredito!.id, user) ??
                t.cartaoCredito!;
            final ciclo = CartaoFaturaService.determinarCompetenciaParaCompra(
              cartao: cartao,
              dataCompra: effectiveNewDate,
            );
            final targetFatura = await obterOuCriarFatura(
              cartao: cartao,
              ano: ciclo.ano,
              mes: ciclo.mes,
            );
            updateData['dataCompra'] = effectiveNewDate.toIso8601String();
            if (targetFatura != null) {
              touchedFaturaIds.add(targetFatura.id);
              updateData['fatura'] = targetFatura.id;
              updateData['dataCompetencia'] = targetFatura.dataVencimento
                  .toIso8601String();
            }
          } else {
            updateData['dataCompetencia'] = effectiveNewDate.toIso8601String();
          }
        } else if (action == 'conta') {
          updateData['conta'] = newValue as String;
          if (t.isCartaoCredito) {
            updateData['cartaoCredito'] = null;
            updateData['fatura'] = null;
            updateData['dataCompra'] = null;
          }
        } else if (action == 'cartao') {
          final String targetCartaoId = newValue as String;
          final cartao = await _findCartaoById(targetCartaoId, user);
          final DateTime compraDate = t.dataCompra ?? t.dataCompetencia;
          updateData['cartaoCredito'] = targetCartaoId;
          updateData['conta'] = null;
          updateData['contaDestino'] = null;
          updateData['consolidada'] = false;
          updateData['dataCompra'] = compraDate.toIso8601String();
          if (cartao != null) {
            final ciclo = CartaoFaturaService.determinarCompetenciaParaCompra(
              cartao: cartao,
              dataCompra: compraDate,
            );
            final targetFatura = await obterOuCriarFatura(
              cartao: cartao,
              ano: ciclo.ano,
              mes: ciclo.mes,
            );
            if (targetFatura != null) {
              touchedFaturaIds.add(targetFatura.id);
              updateData['fatura'] = targetFatura.id;
              updateData['dataCompetencia'] = targetFatura.dataVencimento
                  .toIso8601String();
            }
          }
        }

        ops.add({
          'action': 'update',
          'databaseId': Core.databaseId,
          'tableId': Core.tableTransacoes,
          'rowId': t.id,
          'data': updateData,
        });

        final bool nextConsolidada = updateData.containsKey('consolidada')
            ? (updateData['consolidada'] as bool)
            : t.consolidada;
        final String? nextContaId = updateData.containsKey('conta')
            ? (updateData['conta'] as String?)
            : t.conta?.id;
        final String? nextContaDestId = updateData.containsKey('contaDestino')
            ? (updateData['contaDestino'] as String?)
            : t.contaDestino?.id;

        _accumulateBalanceApply(
          t.tipo,
          t.valor,
          nextConsolidada,
          nextContaId,
          nextContaDestId,
          addAccountDelta,
        );
      }

      for (final entry in accountDeltas.entries) {
        if (entry.value != 0.0) {
          await updateAccountBalance(entry.key, entry.value);
        }
      }

      if (ops.isNotEmpty) {
        await repository.executeBatchOperations(ops);
      }

      if (touchedFaturaIds.isNotEmpty) {
        await _recalcularESalvarFaturas(touchedFaturaIds);
      }

      await loadDocuments();
      return true;
    } catch (e, stackTrace) {
      log('Error during batch update: $e', error: e, stackTrace: stackTrace);
      return false;
    }
  }

  Future<bool> deleteTransaction({
    required TransacaoModel transacao,
    required String deleteOption, // 'only_current', 'all', 'current_and_future'
  }) async {
    try {
      List<TransacaoModel> toDelete = [];
      List<TransacaoModel> remainingRecTrans = [];

      if (deleteOption == 'only_current' ||
          transacao.recorrencia == null ||
          transacao.recorrencia!.id.isEmpty) {
        toDelete = [transacao];
      } else {
        final recId = transacao.recorrencia!.id;
        final allRecTrans = await repository.getRecurrenceSeries(
          recurrenceId: recId,
        );

        if (deleteOption == 'all') {
          toDelete = allRecTrans;
        } else if (deleteOption == 'current_and_future') {
          toDelete = allRecTrans
              .where(
                (t) =>
                    t.dataCompetencia.isAtSameMomentAs(
                      transacao.dataCompetencia,
                    ) ||
                    t.dataCompetencia.isAfter(transacao.dataCompetencia),
              )
              .toList();
          remainingRecTrans =
              allRecTrans
                  .where(
                    (t) =>
                        t.dataCompetencia.isBefore(transacao.dataCompetencia),
                  )
                  .toList()
                ..sort(
                  (a, b) => a.dataCompetencia.compareTo(b.dataCompetencia),
                );
        }
      }

      final List<Map<String, dynamic>> ops = [];
      final Map<String, double> accountDeltas = {};
      final Set<String> touchedFaturaIds = {};
      void addAccountDelta(String? id, double delta) {
        if (id == null || id.isEmpty) return;
        accountDeltas[id] = (accountDeltas[id] ?? 0.0) + delta;
      }

      for (final t in toDelete) {
        if (t.fatura != null && t.fatura!.id.isNotEmpty) {
          touchedFaturaIds.add(t.fatura!.id);
        }
        // Stage delete all division records
        for (final div in t.divisoes) {
          ops.add({
            'action': 'delete',
            'databaseId': Core.databaseId,
            'tableId': Core.tableDivisaoTransacoes,
            'rowId': div.id,
          });
        }

        // Accumulate balance back if it was consolidated
        _accumulateBalanceRevert(t, addAccountDelta);

        // Stage the transaction itself
        ops.add({
          'action': 'delete',
          'databaseId': Core.databaseId,
          'tableId': Core.tableTransacoes, // transacoes
          'rowId': t.id,
        });
      }

      for (final entry in accountDeltas.entries) {
        if (entry.value != 0.0) {
          await updateAccountBalance(entry.key, entry.value);
        }
      }

      if (transacao.recorrencia != null &&
          transacao.recorrencia!.id.isNotEmpty) {
        if (deleteOption == 'all') {
          ops.add({
            'action': 'delete',
            'databaseId': Core.databaseId,
            'tableId': Core.tableTransacaoRecorrencias,
            'rowId': transacao.recorrencia!.id,
          });
        } else if (deleteOption == 'current_and_future') {
          if (remainingRecTrans.isEmpty) {
            ops.add({
              'action': 'delete',
              'databaseId': Core.databaseId,
              'tableId': Core.tableTransacaoRecorrencias,
              'rowId': transacao.recorrencia!.id,
            });
          } else {
            final int origStartParcel =
                transacao.recorrencia!.parcelaInicio ?? 1;
            final int newTotalParcelas =
                origStartParcel + remainingRecTrans.length - 1;
            final DateTime lastRemainingDate =
                remainingRecTrans.last.dataCompetencia;
            ops.add({
              'action': 'update',
              'databaseId': Core.databaseId,
              'tableId': Core.tableTransacaoRecorrencias,
              'rowId': transacao.recorrencia!.id,
              'data': {
                'totalParcelas': newTotalParcelas,
                'fimRecorrencia': lastRemainingDate.toIso8601String(),
              },
            });
          }
        }
      }

      if (ops.isNotEmpty) {
        await repository.executeBatchOperations(ops);
      }

      if (touchedFaturaIds.isNotEmpty) {
        await _recalcularESalvarFaturas(touchedFaturaIds);
      }

      await loadDocuments();
      return true;
    } catch (e) {
      log('Error deleting transaction: $e');
      return false;
    }
  }

  Future<bool> createContato({
    required String nome,
    String? telefone,
    String? email,
    String? userId,
  }) async {
    try {
      if (Core.loginController.currentUser == null) {
        await Core.loginController.loadUser();
      }
      final String user = Core.loginController.currentUser?.$id ?? '';

      await repository.createContato(
        ownerId: user,
        nome: nome,
        email: email,
        userId: userId,
      );
      await loadDocuments();
      return true;
    } catch (e) {
      log('Error creating contact: $e');
      return false;
    }
  }

  Future<bool> updateContato({
    required String id,
    required String nome,
    String? telefone,
    String? email,
    String? userId,
  }) async {
    try {
      await repository.updateRow(
        tableId: Core.tableContatos,
        rowId: id,
        data: {
          'nome': nome,
          'telefone': telefone,
          'email': email,
          'userId': userId,
        },
      );
      await loadDocuments();
      return true;
    } catch (e) {
      log('Error updating contact: $e');
      return false;
    }
  }

  Future<bool> deleteContato(String id) async {
    try {
      await repository.deleteRow(tableId: Core.tableContatos, rowId: id);
      await loadDocuments();
      return true;
    } catch (e) {
      log('Error deleting contact: $e');
      return false;
    }
  }
}
