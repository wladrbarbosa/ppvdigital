import 'dart:async';

import 'package:appwrite/models.dart' as models;
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/app/login/login_controller.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/categoria_transacao_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/contato_model.dart';
import 'package:ppvdigital/models/divisao_transacao_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/models/transacao_recorrencia_model.dart';
import 'package:ppvdigital/repositories/financas_repository.dart';

class _InMemoryFinancasRepo implements FinancasRepository {
  final Map<String, String> settings = {};
  final List<ContaModel> contas = [];
  final List<CartaoCreditoModel> cartoes = [];
  final List<FaturaModel> faturas = [];
  final List<CategoriaTransacaoModel> categorias = [];
  final List<ContatoModel> contatos = [];
  final List<TransacaoModel> transacoes = [];
  final List<Map<String, dynamic>> executedBatches = [];
  final List<List<Map<String, dynamic>>> batchCalls = [];
  final List<String> lastRequestedCartaoIds = [];
  final List<DateTime?> lastRequestedTargetMonths = [];
  bool simulateEmptyCartaoIdOnCreateFatura = false;
  List<FaturaModel>? remoteOnlyFaturas;
  int createFaturaCalls = 0;
  Duration? createFaturaDelay;

  final _cartoesCtrl = StreamController<List<CartaoCreditoModel>>.broadcast();
  final _faturasCtrl = StreamController<List<FaturaModel>>.broadcast();
  final _transacoesCtrl = StreamController<List<TransacaoModel>>.broadcast();

  void dispose() {
    _cartoesCtrl.close();
    _faturasCtrl.close();
    _transacoesCtrl.close();
  }

  @override
  Future<String?> getSetting(String key) async => settings[key];

  @override
  Future<void> saveSetting(String key, String value) async {
    settings[key] = value;
  }

  @override
  Future<List<ContaModel>> getContas({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => List.from(contas);

  @override
  Future<bool> createConta({
    required String name,
    required double saldoInicial,
    required String usuarioId,
  }) async {
    contas.add(
      ContaModel(
        id: 'conta_${contas.length + 1}',
        name: name,
        userId: usuarioId,
        saldoAtual: saldoInicial,
      ),
    );
    return true;
  }

  @override
  Future<bool> updateConta({
    required String id,
    required String name,
    required double saldoAtual,
  }) async {
    final idx = contas.indexWhere((c) => c.id == id);
    if (idx != -1) {
      contas[idx] = contas[idx].copyWith(name: name, saldoAtual: saldoAtual);
      return true;
    }
    return false;
  }

  @override
  Future<bool> deleteConta({required String id}) async {
    contas.removeWhere((c) => c.id == id);
    return true;
  }

  @override
  Future<void> updateAccountBalance({
    required String contaId,
    required double newSaldo,
  }) async {
    final idx = contas.indexWhere((c) => c.id == contaId);
    if (idx != -1) {
      contas[idx] = contas[idx].copyWith(saldoAtual: newSaldo);
    }
  }

  @override
  Future<List<CartaoCreditoModel>> getCartoes({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => List.from(cartoes);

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
    if (idx != -1) {
      cartoes[idx] = cartao;
      return true;
    }
    return false;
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
    final source = (!forceLocal && remoteOnlyFaturas != null)
        ? remoteOnlyFaturas!
        : faturas;
    if (cartaoId != null && cartaoId.isNotEmpty) {
      return source.where((f) => f.cartaoId == cartaoId).toList();
    }
    return List.from(source);
  }

  @override
  Future<FaturaModel?> createFatura({required FaturaModel fatura}) async {
    createFaturaCalls++;
    if (createFaturaDelay != null) {
      await Future<void>.delayed(createFaturaDelay!);
    }
    final created = fatura.copyWith(
      id: fatura.id.isNotEmpty ? fatura.id : 'fat_${faturas.length + 1}',
      cartaoId: simulateEmptyCartaoIdOnCreateFatura ? '' : fatura.cartaoId,
    );
    faturas.add(created);
    return created;
  }

  @override
  Future<bool> updateFatura({required FaturaModel fatura}) async {
    final idx = faturas.indexWhere((f) => f.id == fatura.id);
    if (idx != -1) {
      faturas[idx] = fatura;
      return true;
    }
    return false;
  }

  @override
  Future<bool> deleteFatura({required String id}) async {
    faturas.removeWhere((f) => f.id == id);
    return true;
  }

  @override
  Future<List<CategoriaTransacaoModel>> getCategorias({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => List.from(categorias);

  @override
  Future<bool> createCategoria({
    required String name,
    String? icone,
    required String hexColor,
    required String usuarioId,
  }) async => true;

  @override
  Future<bool> updateCategoria({
    required String id,
    required String name,
    String? icone,
    required String hexColor,
  }) async => true;

  @override
  Future<bool> deleteCategoria({required String id}) async => true;

  @override
  Future<List<ContatoModel>> getContatos({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => List.from(contatos);

  @override
  Future<ContatoModel> createContato({
    required String ownerId,
    required String nome,
    String? email,
    String? userId,
  }) async {
    final c = ContatoModel(
      id: 'ct_${contatos.length + 1}',
      ownerId: ownerId,
      nome: nome,
      email: email,
      userId: userId,
    );
    contatos.add(c);
    return c;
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
    lastRequestedCartaoIds
      ..clear()
      ..addAll(cartaoIds);
    lastRequestedTargetMonths.add(targetMonth);
    return List.from(transacoes);
  }

  @override
  Future<Set<String>> getActiveTransacaoIdsInMonth({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
  }) async => transacoes.map((t) => t.id).toSet();

  @override
  Future<List<TransacaoModel>> getRecurrenceSeries({
    required String recurrenceId,
  }) async =>
      transacoes.where((t) => t.recorrencia?.id == recurrenceId).toList();

  @override
  Future<List<DivisaoTransacaoModel>> getDivisoes({
    required List<String> contatoResponsavelIds,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => [];

  @override
  Future<String> createRecorrenciaRow({
    required String tipoRecorrencia,
    required int frequencia,
    int? totalParcelas,
    int? parcelaInicio,
    DateTime? fimRecorrencia,
  }) async => 'rec_${executedBatches.length + 1}';

  @override
  Future<void> deleteRow({required String tableId, required String rowId}) async {}

  @override
  Future<void> updateRow({
    required String tableId,
    required String rowId,
    required Map<String, dynamic> data,
  }) async {}

  @override
  Future<void> executeBatchOperations(
    List<Map<String, dynamic>> operations,
  ) async {
    batchCalls.add(operations);
    executedBatches.addAll(operations);

    for (final op in operations) {
      final action = op['action'] as String;
      final tableId = op['tableId'] as String;
      final rowId = op['rowId'] as String;
      final data = op['data'] as Map<String, dynamic>?;

      if (tableId == Core.tableTransacoes) {
        if (action == 'delete') {
          transacoes.removeWhere((t) => t.id == rowId);
        } else if (action == 'create' && data != null) {
          final map = Map<String, dynamic>.from(data)..[r'$id'] = rowId;
          transacoes.add(_hydrateTransacaoFromMap(map));
        } else if (action == 'update' && data != null) {
          final idx = transacoes.indexWhere((t) => t.id == rowId);
          if (idx != -1) {
            final cur = transacoes[idx];
            final merged = cur.toMap()..addAll(data)..[r'$id'] = rowId;
            transacoes[idx] = _hydrateTransacaoFromMap(
              merged,
              divisoes: cur.divisoes,
              recorrencia: cur.recorrencia,
            );
          }
        }
      } else if (tableId == Core.tableFaturas) {
        if (action == 'create' && data != null) {
          final map = Map<String, dynamic>.from(data)..[r'$id'] = rowId;
          faturas.add(FaturaModel.fromMap(map));
        } else if (action == 'update' && data != null) {
          final idx = faturas.indexWhere((f) => f.id == rowId);
          if (idx != -1) {
            final merged = faturas[idx].toMap()..addAll(data)..[r'$id'] = rowId;
            faturas[idx] = FaturaModel.fromMap(merged);
          }
        } else if (action == 'delete') {
          faturas.removeWhere((f) => f.id == rowId);
        }
      }
    }

    _cartoesCtrl.add(List.from(cartoes));
    _faturasCtrl.add(List.from(faturas));
    _transacoesCtrl.add(List.from(transacoes));
  }

  TransacaoModel _hydrateTransacaoFromMap(
    Map<String, dynamic> map, {
    List<DivisaoTransacaoModel> divisoes = const [],
    TransacaoRecorrenciaModel? recorrencia,
  }) {
    final raw = TransacaoModel.fromMap(map);
    final contaId = map['conta'] as String?;
    final contaDestId = map['contaDestino'] as String?;
    final cartaoId = map['cartaoCredito'] as String?;
    final faturaId = map['fatura'] as String?;

    final conta = contaId == null
        ? null
        : contas.cast<ContaModel?>().firstWhere(
            (c) => c?.id == contaId,
            orElse: () => raw.conta,
          );
    final contaDestino = contaDestId == null
        ? null
        : contas.cast<ContaModel?>().firstWhere(
            (c) => c?.id == contaDestId,
            orElse: () => raw.contaDestino,
          );
    final cartao = cartaoId == null
        ? null
        : cartoes.cast<CartaoCreditoModel?>().firstWhere(
            (c) => c?.id == cartaoId,
            orElse: () => raw.cartaoCredito,
          );
    final fatura = faturaId == null
        ? null
        : faturas.cast<FaturaModel?>().firstWhere(
            (f) => f?.id == faturaId,
            orElse: () => raw.fatura,
          );

    return raw.copyWith(
      conta: conta,
      contaDestino: contaDestino,
      cartaoCredito: cartao,
      fatura: fatura,
      divisoes: divisoes,
      recorrencia: recorrencia ?? raw.recorrencia,
    );
  }

  @override
  Stream<List<ContaModel>> watchContas({required String usuarioId}) =>
      Stream.value(List.from(contas));

  @override
  Stream<List<CartaoCreditoModel>> watchCartoes({required String usuarioId}) async* {
    yield List.from(cartoes);
    yield* _cartoesCtrl.stream;
  }

  @override
  Stream<List<FaturaModel>> watchFaturas({
    required String usuarioId,
    String? cartaoId,
  }) async* {
    yield cartaoId != null
        ? faturas.where((f) => f.cartaoId == cartaoId).toList()
        : List.from(faturas);
    yield* _faturasCtrl.stream;
  }

  @override
  Stream<List<CategoriaTransacaoModel>> watchCategorias({
    required String usuarioId,
  }) => Stream.value(List.from(categorias));

  @override
  Stream<List<ContatoModel>> watchContatos({required String usuarioId}) =>
      Stream.value(List.from(contatos));

  @override
  Stream<List<TransacaoModel>> watchTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
  }) async* {
    yield List.from(transacoes);
    yield* _transacoesCtrl.stream;
  }
}

class _FakeLoginController extends LoginController {
  @override
  void init() {}

  @override
  Future<void> loadUser() async {}

  @override
  models.User? get currentUser => models.User.fromMap({
        r'$id': 'u1',
        r'$createdAt': '2026-01-01',
        r'$updatedAt': '2026-01-01',
        'name': 'Usuario Teste',
        'registration': '2026-01-01',
        'status': true,
        'passwordUpdate': '2026-01-01',
        'email': 'u1@test.com',
        'phone': '',
        'emailVerification': true,
        'phoneVerification': false,
        'mfa': false,
        'prefs': {'data': <String, dynamic>{}},
        'targets': <dynamic>[],
        'accessedAt': '2026-01-01',
      });

  @override
  String? get userid => 'u1';
}

void main() {
  late _InMemoryFinancasRepo repo;
  late FinancasController controller;

  setUp(() async {
    await GetIt.I.reset();
    GetIt.I.registerSingleton<LoginController>(_FakeLoginController());
    repo = _InMemoryFinancasRepo();
    repo.contatos.add(
      ContatoModel(id: 'ct_self', ownerId: 'u1', nome: 'Eu', userId: 'u1'),
    );
    repo.contas.add(
      ContaModel(id: 'conta_itau', name: 'Itaú', userId: 'u1', saldoAtual: 2000.0),
    );
    controller = FinancasController(repo);
  });

  tearDown(() async {
    controller.reset();
    repo.dispose();
    await GetIt.I.reset();
  });

  group('FinancasController - Cartões, Faturas, Pagamento Parcial e Migração', () {
    test('loadDocuments carrega cartoesList/faturasList, envia cartaoIds e reset limpa tudo', () async {
      final card = CartaoCreditoModel(
        id: 'card_1',
        userId: 'u1',
        nome: 'Nubank',
        diaVencimento: 5,
      );
      final fat = FaturaModel(
        id: 'fat_1',
        userId: 'u1',
        cartaoId: 'card_1',
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 11, 28),
        dataVencimento: DateTime(2026, 12, 5),
      );
      repo.cartoes.add(card);
      repo.faturas.add(fat);

      await controller.loadDocuments(selectedMonth: DateTime(2026, 12));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(controller.cartoesList.length, 1);
      expect(controller.faturasList.length, 1);
      expect(repo.lastRequestedCartaoIds, contains('card_1'));

      controller.reset();
      expect(controller.cartoesList, isEmpty);
      expect(controller.faturasList, isEmpty);
    });

    test('createCartao, updateCartao e deleteCartao gerenciam cartões corretamente', () async {
      final created = await controller.createCartao(
        nome: 'Inter',
        modoFechamento: ModoFechamentoCartao.diasAntes.value,
        diaFechamento: 7,
        diaVencimento: 15,
        limite: 3500.0,
        contaPagamentoId: 'conta_itau',
        corHex: '#7CB9A8',
      );

      expect(created, isNotNull);
      expect(created!.nome, 'Inter');
      expect(controller.cartoesList.length, 1);

      final updated = await controller.updateCartao(
        created.copyWith(nome: 'Inter Black', limite: 6000.0),
      );
      expect(updated, isTrue);
      expect(controller.cartoesList.first.nome, 'Inter Black');

      final deleted = await controller.deleteCartao(created.id);
      expect(deleted, isTrue);
      expect(controller.cartoesList, isEmpty);
    });

    test('obterOuCriarFatura cria lazy e atualizarDatasFatura propaga vencimento às compras', () async {
      final card = CartaoCreditoModel(
        id: 'card_1',
        userId: 'u1',
        nome: 'Nubank',
        diaVencimento: 5,
      );
      repo.cartoes.add(card);
      await controller.loadDocuments(selectedMonth: DateTime(2026, 12));

      final f1 = await controller.obterOuCriarFatura(
        cartao: card,
        ano: 2026,
        mes: 12,
      );
      expect(f1, isNotNull);
      expect(f1!.dataFechamento, DateTime(2026, 11, 28));
      expect(f1.dataVencimento, DateTime(2026, 12, 5));

      final f1Reused = await controller.obterOuCriarFatura(
        cartao: card,
        ano: 2026,
        mes: 12,
      );
      expect(f1Reused?.id, f1.id);

      // Compra e pagamento vinculados à fatura
      repo.transacoes.addAll([
        TransacaoModel(
          id: 'tx_c1',
          descricao: 'Farmácia',
          valor: 80.0,
          tipo: 'despesa',
          dataCompetencia: f1.dataVencimento,
          dataCompra: DateTime(2026, 11, 20),
          consolidada: false,
          cartaoCredito: card,
          fatura: f1,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx_p1',
          descricao: 'Pagamento Fatura',
          valor: 80.0,
          tipo: TipoTransacao.pagamentoFatura.value,
          dataCompetencia: DateTime(2026, 12, 4),
          conta: repo.contas.first,
          cartaoCredito: card,
          fatura: f1,
          consolidada: true,
          divisoes: const [],
        ),
      ]);
      await controller.loadDocuments(
        selectedMonth: DateTime(2026, 12),
        forceSync: true,
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final novoVenc = DateTime(2026, 12, 7);
      final novoFech = DateTime(2026, 11, 30);
      final ok = await controller.atualizarDatasFatura(
        faturaId: f1.id,
        novaDataFechamento: novoFech,
        novaDataVencimento: novoVenc,
      );
      expect(ok, isTrue);

      final compraAtualizada = repo.transacoes.firstWhere((t) => t.id == 'tx_c1');
      final pagamento = repo.transacoes.firstWhere((t) => t.id == 'tx_p1');
      expect(compraAtualizada.dataCompetencia, novoVenc);
      expect(pagamento.dataCompetencia, DateTime(2026, 12, 4)); // preservado
    });

    test('createTransacao no cartão cria compra e parcelas sem consolidar e atualiza faturas', () async {
      final card = CartaoCreditoModel(
        id: 'card_1',
        userId: 'u1',
        nome: 'Nubank',
        diaVencimento: 5,
      );
      repo.cartoes.add(card);
      await controller.loadDocuments(selectedMonth: DateTime(2026, 12));

      final ok = await controller.createTransacao(
        descricao: 'Notebook',
        valor: 1000.0,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 12, 5),
        dataCompra: DateTime(2026, 11, 20),
        contaId: null,
        contaDestinoId: null,
        cartaoCreditoId: 'card_1',
        consolidada: true, // deve ser forçada para false no cartão
        categoriaId: null,
        recorrente: true,
        recorrenciaIndeterminada: false,
        tipoRecorrencia: 'mês',
        totalParcelas: 3,
      );

      expect(ok, isTrue);
      // Saldo da conta bancária não deve ser tocado
      expect(repo.contas.first.saldoAtual, 2000.0);
      // 3 parcelas criadas em 3 faturas consecutivas (12/2026, 01/2027, 02/2027)
      expect(repo.transacoes.length, 3);
      expect(repo.transacoes.every((t) => t.consolidada == false), isTrue);
      expect(repo.transacoes.every((t) => t.isCartaoCredito), isTrue);
      expect(repo.faturas.length, 3);
      expect(repo.faturas.map((f) => f.competenciaKey).toList(), [
        '2026-12',
        '2027-01',
        '2027-02',
      ]);
      expect(repo.faturas.every((f) => (f.valorTotal - 1000.0).abs() < 0.01), isTrue);
    });

    test('registrarPagamentoFatura parcial/total e excluirPagamentoFatura atualizam saldo e status', () async {
      final card = CartaoCreditoModel(
        id: 'card_1',
        userId: 'u1',
        nome: 'Nubank',
        diaVencimento: 5,
      );
      final fat = FaturaModel(
        id: 'fat_1',
        userId: 'u1',
        cartaoId: 'card_1',
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 11, 28),
        dataVencimento: DateTime(2026, 12, 5),
        valorTotal: 500.0,
      );
      repo.cartoes.add(card);
      repo.faturas.add(fat);
      repo.transacoes.add(
        TransacaoModel(
          id: 'tx_compra',
          descricao: 'Compras',
          valor: 500.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 5),
          dataCompra: DateTime(2026, 11, 20),
          consolidada: false,
          cartaoCredito: card,
          fatura: fat,
          divisoes: const [],
        ),
      );
      await controller.loadDocuments(selectedMonth: DateTime(2026, 12));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // 1º pagamento parcial: R$ 200
      final ok1 = await controller.registrarPagamentoFatura(
        faturaId: 'fat_1',
        contaOrigemId: 'conta_itau',
        valor: 200.0,
        dataPagamento: DateTime(2026, 12, 5),
      );
      expect(ok1, isTrue);
      expect(repo.contas.first.saldoAtual, closeTo(1800.0, 0.01));
      expect(repo.faturas.first.valorPago, closeTo(200.0, 0.01));
      expect(repo.faturas.first.statusEnum, StatusFatura.parcial);

      // 2º pagamento parcial quitando os R$ 300 restantes
      final ok2 = await controller.registrarPagamentoFatura(
        faturaId: 'fat_1',
        contaOrigemId: 'conta_itau',
        valor: 300.0,
        dataPagamento: DateTime(2026, 12, 6),
      );
      expect(ok2, isTrue);
      expect(repo.contas.first.saldoAtual, closeTo(1500.0, 0.01));
      expect(repo.faturas.first.valorPago, closeTo(500.0, 0.01));
      expect(repo.faturas.first.statusEnum, StatusFatura.paga);

      // Excluir o 2º pagamento estorna saldo bancário e volta status para parcial
      final pag2 = repo.transacoes.lastWhere((t) => t.isPagamentoFatura);
      final delOk = await controller.excluirPagamentoFatura(pag2);
      expect(delOk, isTrue);
      expect(repo.contas.first.saldoAtual, closeTo(1800.0, 0.01));
      expect(repo.faturas.first.valorPago, closeTo(200.0, 0.01));
      expect(repo.faturas.first.statusEnum, StatusFatura.parcial);
    });

    test('batchUpdateTransactions respeita regras de cartão (ignora consolidar, data altera dataCompra, cartao recalcula faturas)', () async {
      final card1 = CartaoCreditoModel(
        id: 'card_1',
        userId: 'u1',
        nome: 'Nubank',
        diaVencimento: 5,
      );
      final card2 = CartaoCreditoModel(
        id: 'card_2',
        userId: 'u1',
        nome: 'Inter',
        diaVencimento: 15,
      );
      final fat1 = FaturaModel(
        id: 'fat_1',
        userId: 'u1',
        cartaoId: 'card_1',
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 11, 28),
        dataVencimento: DateTime(2026, 12, 5),
        valorTotal: 150.0,
      );
      repo.cartoes.addAll([card1, card2]);
      repo.faturas.add(fat1);
      repo.transacoes.addAll([
        TransacaoModel(
          id: 'tx_card',
          descricao: 'Uber',
          valor: 150.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 5),
          dataCompra: DateTime(2026, 11, 20),
          consolidada: false,
          cartaoCredito: card1,
          fatura: fat1,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx_conta',
          descricao: 'Luz',
          valor: 100.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 5),
          conta: repo.contas.first,
          consolidada: false,
          divisoes: const [],
        ),
      ]);
      await controller.loadDocuments(selectedMonth: DateTime(2026, 12));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // 1. Consolidar em lote ignora tx_card e consolida apenas tx_conta
      await controller.batchUpdateTransactions(
        transIds: ['tx_card', 'tx_conta'],
        action: 'consolidar',
        newValue: true,
        recurrenceOption: 'only_current',
      );
      expect(repo.transacoes.firstWhere((t) => t.id == 'tx_card').consolidada, isFalse);
      expect(repo.transacoes.firstWhere((t) => t.id == 'tx_conta').consolidada, isTrue);

      // 2. Trocar data em tx_card altera dataCompra e move para fatura 01/2027 (pois 29/11 >= fechamento 28/11)
      await controller.batchUpdateTransactions(
        transIds: ['tx_card'],
        action: 'dataCompetencia',
        newValue: DateTime(2026, 11, 29),
        recurrenceOption: 'only_current',
      );
      final movedDateTx = repo.transacoes.firstWhere((t) => t.id == 'tx_card');
      expect(movedDateTx.dataCompra, DateTime(2026, 11, 29));
      expect(movedDateTx.dataCompetencia, DateTime(2027, 1, 5));
      expect(repo.faturas.firstWhere((f) => f.id == 'fat_1').valorTotal, 0.0);

      // 3. Trocar cartão move para card_2 e recalcula faturas
      await controller.batchUpdateTransactions(
        transIds: ['tx_card'],
        action: 'cartao',
        newValue: 'card_2',
        recurrenceOption: 'only_current',
      );
      final movedCardTx = repo.transacoes.firstWhere((t) => t.id == 'tx_card');
      expect(movedCardTx.cartaoCredito?.id, 'card_2');
      // 29/11 < fechamento 08/12 do card_2 => fatura 12/2026 (venc. 15/12/2026)
      expect(movedCardTx.dataCompetencia, DateTime(2026, 12, 15));
    });

    test('migrarContaParaCartao executa migração em lotes de forma idempotente e preserva IDs', () async {
      final contaLegada = ContaModel(
        id: 'conta_legada',
        name: 'Nubank Antigo',
        userId: 'u1',
        saldoAtual: -400.0,
      );
      repo.contas.add(contaLegada);
      repo.transacoes.addAll([
        TransacaoModel(
          id: 'tx_leg_1',
          descricao: 'Mercado',
          valor: 400.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 11, 10),
          conta: contaLegada,
          consolidada: true,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx_leg_pag',
          descricao: 'Pago Nubank',
          valor: 400.0,
          tipo: 'transferencia',
          dataCompetencia: DateTime(2026, 11, 10),
          conta: repo.contas.first,
          contaDestino: contaLegada,
          consolidada: true,
          divisoes: const [],
        ),
      ]);

      final config = CartaoCreditoModel(
        id: 'card_migrado',
        userId: 'u1',
        nome: 'Nubank Migrado',
      );

      final result = await controller.migrarContaParaCartao(
        contaOrigem: contaLegada,
        todasTransacoesDaConta: List.from(repo.transacoes),
        cartaoConfigurado: config,
      );

      expect(result.sucesso, isTrue);
      expect(result.faturasCriadas, 1);
      expect(result.transacoesMigradas, 2);
      expect(repo.contas.any((c) => c.id == 'conta_legada'), isFalse);

      final migCompra = repo.transacoes.firstWhere((t) => t.id == 'tx_leg_1');
      expect(migCompra.conta, isNull);
      expect(migCompra.cartaoCredito?.id, 'card_migrado');
      expect(migCompra.consolidada, isFalse);
      expect(migCompra.dataCompra, DateTime(2026, 11, 10));

      final migPag = repo.transacoes.firstWhere((t) => t.id == 'tx_leg_pag');
      expect(migPag.tipo, TipoTransacao.pagamentoFatura.value);
      expect(migPag.conta?.id, 'conta_itau');
      expect(migPag.contaDestino, isNull);
      expect(migPag.cartaoCredito?.id, 'card_migrado');

      // Reexecução idempotente não duplica cartão nem fatura
      final result2 = await controller.migrarContaParaCartao(
        contaOrigem: contaLegada,
        todasTransacoesDaConta: List.from(repo.transacoes),
        cartaoConfigurado: config,
        excluirContaAntiga: false,
      );
      expect(result2.sucesso, isTrue);
      expect(repo.cartoes.where((c) => c.id == 'card_migrado').length, 1);
      expect(repo.faturas.length, 1);
    });

    test(
      'migrarContaParaCartao preserva cartaoId mesmo se createFatura retornar cartaoId vazio',
      () async {
        repo.simulateEmptyCartaoIdOnCreateFatura = true;
        final contaLegada = ContaModel(
          id: 'conta_legada_empty_id',
          name: 'Cartão Legado',
          userId: 'u1',
          saldoAtual: -300.0,
        );
        repo.contas.add(contaLegada);
        repo.transacoes.add(
          TransacaoModel(
            id: 'tx_leg_empty_1',
            descricao: 'Farmácia',
            valor: 300.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 11, 10),
            conta: contaLegada,
            consolidada: true,
            divisoes: const [],
          ),
        );

        final config = CartaoCreditoModel(
          id: 'card_healed',
          userId: 'u1',
          nome: 'Cartão Healed',
        );

        final result = await controller.migrarContaParaCartao(
          contaOrigem: contaLegada,
          todasTransacoesDaConta: List.from(repo.transacoes),
          cartaoConfigurado: config,
        );

        expect(result.sucesso, isTrue);
        expect(repo.faturas.length, 1);
        expect(repo.faturas.first.cartaoId, 'card_healed');
        expect(repo.faturas.first.valorTotal, closeTo(300.0, 0.001));
        expect(
          controller.faturasList.any(
            (f) => f.cartaoId == 'card_healed' && f.valorTotal == 300.0,
          ),
          isTrue,
        );
      },
    );

    test(
      'migrarContaParaCartao marca faturasPassadasComoPagas como paga sem alterar saldo de conta bancária',
      () async {
        final contaBancariaInicial = repo.contas.first;
        final saldoInicialBanco = contaBancariaInicial.saldoAtual;
        final contaLegada = ContaModel(
          id: 'conta_legada_passada',
          name: 'Cartão Antigo',
          userId: 'u1',
          saldoAtual: -650.0,
        );
        repo.contas.add(contaLegada);
        repo.transacoes.addAll([
          TransacaoModel(
            id: 'tx_past_oct',
            descricao: 'Compra Outubro',
            valor: 400.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2024, 10, 10),
            conta: contaLegada,
            consolidada: true,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'tx_past_nov',
            descricao: 'Compra Novembro',
            valor: 250.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2024, 11, 10),
            conta: contaLegada,
            consolidada: true,
            divisoes: const [],
          ),
        ]);

        final config = CartaoCreditoModel(
          id: 'card_passado',
          userId: 'u1',
          nome: 'Cartão Histórico',
          contaPagamentoId: contaBancariaInicial.id,
        );

        final result = await controller.migrarContaParaCartao(
          contaOrigem: contaLegada,
          todasTransacoesDaConta: List.from(repo.transacoes),
          cartaoConfigurado: config,
          faturasPassadasComoPagas: {'2024-10'},
        );

        expect(result.sucesso, isTrue);

        final fatOut = repo.faturas.firstWhere(
          (f) => f.cartaoId == 'card_passado' && f.competenciaKey == '2024-10',
        );
        final fatNov = repo.faturas.firstWhere(
          (f) => f.cartaoId == 'card_passado' && f.competenciaKey == '2024-11',
        );

        expect(fatOut.status, StatusFatura.paga.value);
        expect(fatOut.valorTotal, closeTo(400.0, 0.001));
        expect(fatOut.valorPago, closeTo(400.0, 0.001));
        expect(fatNov.status, StatusFatura.fechada.value);
        expect(fatNov.valorPago, closeTo(0.0, 0.001));

        // Saldo da conta bancária não deve ser debitado pela baixa histórica
        final bancoDepois = repo.contas.firstWhere(
          (c) => c.id == contaBancariaInicial.id,
        );
        expect(bancoDepois.saldoAtual, closeTo(saldoInicialBanco, 0.001));
      },
    );

    test(
      'syncMonth sincroniza mês futuro de cartões e faturas sob demanda',
      () async {
        final futureMonth = DateTime(2027, 3);
        repo.cartoes.add(
          CartaoCreditoModel(
            id: 'card_fut',
            userId: 'u1',
            nome: 'Cartão Futuro',
          ),
        );
        repo.faturas.add(
          FaturaModel(
            id: 'fat_fut_mar',
            userId: 'u1',
            cartaoId: 'card_fut',
            ano: 2027,
            mes: 3,
            dataFechamento: DateTime(2027, 3, 3),
            dataVencimento: DateTime(2027, 3, 10),
            valorTotal: 550.0,
          ),
        );
        repo.transacoes.add(
          TransacaoModel(
            id: 'tx_fut_mar',
            descricao: 'Compra Março 2027',
            valor: 550.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2027, 3, 10),
            dataCompra: DateTime(2027, 2, 20),
            cartaoCredito: repo.cartoes.first,
            fatura: repo.faturas.first,
            consolidada: false,
            divisoes: const [],
          ),
        );

        await controller.loadDocuments(selectedMonth: DateTime(2026, 12));
        repo.lastRequestedTargetMonths.clear();

        await controller.syncMonth(futureMonth);

        expect(
          repo.lastRequestedTargetMonths.any(
            (m) => m != null && m.year == 2027 && m.month == 3,
          ),
          isTrue,
        );
        expect(repo.lastRequestedCartaoIds, contains('card_fut'));
        expect(
          controller.transacoesList.any((t) => t.id == 'tx_fut_mar'),
          isTrue,
        );
        expect(
          controller.faturasList.any((f) => f.id == 'fat_fut_mar'),
          isTrue,
        );
      },
    );

    test(
      'registrarPagamentoFatura com abaterSaldoConta false quita fatura como paga sem alterar saldo bancário e aplica fallback cartaoId',
      () async {
        final saldoInicial = repo.contas.first.saldoAtual;
        final card = CartaoCreditoModel(
          id: 'card_pag_no_deduct',
          userId: 'u1',
          nome: 'Cartão Sem Débito',
        );
        final faturaSemCartaoId = FaturaModel(
          id: 'fat_sem_cartao',
          userId: 'u1',
          cartaoId: '',
          ano: 2026,
          mes: 10,
          dataFechamento: DateTime(2026, 9, 28),
          dataVencimento: DateTime(2026, 10, 10),
          status: StatusFatura.fechada.value,
          valorTotal: 350.0,
        );
        repo.cartoes.add(card);
        repo.faturas.add(faturaSemCartaoId);
        repo.transacoes.add(
          TransacaoModel(
            id: 'tx_c_sem_deduct',
            descricao: 'Compra Outubro',
            valor: 350.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 10, 10),
            dataCompra: DateTime(2026, 9, 20),
            cartaoCredito: card,
            fatura: faturaSemCartaoId,
            consolidada: false,
            divisoes: const [],
          ),
        );
        await controller.loadDocuments(selectedMonth: DateTime(2026, 10));

        final ok = await controller.registrarPagamentoFatura(
          faturaId: faturaSemCartaoId.id,
          contaOrigemId: repo.contas.first.id,
          valor: 350.0,
          abaterSaldoConta: false,
          cartaoId: card.id,
        );

        expect(ok, isTrue);

        final fatAtualizada = repo.faturas.firstWhere(
          (f) => f.id == faturaSemCartaoId.id,
        );
        expect(fatAtualizada.status, StatusFatura.paga.value);
        expect(fatAtualizada.valorPago, closeTo(350.0, 0.001));
        expect(fatAtualizada.cartaoId, card.id);

        final pagTx = repo.transacoes.firstWhere((t) => t.isPagamentoFatura);
        expect(pagTx.consolidada, isTrue);
        expect(pagTx.cartaoCredito?.id, card.id);

        // Saldo bancário não deve ser debitado
        final contaDepois = repo.contas.first;
        expect(contaDepois.saldoAtual, closeTo(saldoInicial, 0.001));
      },
    );

    test(
      'obterOuCriarFatura consulta remoto antes de criar e reutiliza fatura existente sem duplicar',
      () async {
        final card = CartaoCreditoModel(
          id: 'card_remote_reuse',
          userId: 'u1',
          nome: 'Cartão Dourado',
        );
        repo.cartoes.add(card);
        await controller.loadDocuments(selectedMonth: DateTime(2026, 12));

        // Simula fatura com cartaoId vazio no cache local, mas íntegra no remoto
        final corruptedLocal = FaturaModel(
          id: 'fat_existing_remote',
          userId: 'u1',
          cartaoId: '',
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 11, 28),
          dataVencimento: DateTime(2026, 12, 10),
          valorTotal: 5650.26,
          valorPago: 6328.59,
          status: StatusFatura.paga.value,
        );
        final remoteHealthy = corruptedLocal.copyWith(cartaoId: card.id);
        repo.faturas.add(corruptedLocal);
        repo.remoteOnlyFaturas = [remoteHealthy];

        final resolved = await controller.obterOuCriarFatura(
          cartao: card,
          ano: 2026,
          mes: 12,
        );

        expect(resolved, isNotNull);
        expect(resolved!.id, 'fat_existing_remote');
        expect(resolved.cartaoId, card.id);
        expect(repo.createFaturaCalls, 0);
        expect(
          controller.faturasList
              .where((f) => f.id == 'fat_existing_remote')
              .single
              .cartaoId,
          card.id,
        );
      },
    );

    test(
      'obterOuCriarFatura deduplica chamadas concorrentes para o mesmo cartao/mes/ano',
      () async {
        final card = CartaoCreditoModel(
          id: 'card_concurrent',
          userId: 'u1',
          nome: 'Cartão Concorrente',
        );
        repo.cartoes.add(card);
        repo.createFaturaDelay = const Duration(milliseconds: 30);
        await controller.loadDocuments(selectedMonth: DateTime(2026, 12));

        final results = await Future.wait([
          controller.obterOuCriarFatura(cartao: card, ano: 2026, mes: 12),
          controller.obterOuCriarFatura(cartao: card, ano: 2026, mes: 12),
        ]);

        expect(results[0], isNotNull);
        expect(results[1], isNotNull);
        expect(results[0]!.id, results[1]!.id);
        expect(repo.createFaturaCalls, 1);
        expect(
          controller.faturasList
              .where(
                (f) => f.cartaoId == card.id && f.ano == 2026 && f.mes == 12,
              )
              .length,
          1,
        );
      },
    );
  });
}
