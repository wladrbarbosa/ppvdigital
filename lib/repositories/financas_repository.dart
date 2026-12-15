import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/categoria_transacao_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/contato_model.dart';
import 'package:ppvdigital/models/divisao_transacao_model.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';

abstract class FinancasRepository {
  Future<List<ContatoModel>> getContatos({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  });

  Future<ContatoModel> createContato({
    required String ownerId,
    required String nome,
    String? email,
    String? userId,
  });

  Future<List<ContaModel>> getContas({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  });

  Future<bool> createConta({
    required String name,
    required double saldoInicial,
    required String usuarioId,
  });

  Future<bool> updateConta({
    required String id,
    required String name,
    required double saldoAtual,
  });

  Future<bool> deleteConta({required String id});

  Future<List<CartaoCreditoModel>> getCartoes({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  });

  Future<CartaoCreditoModel?> createCartao({
    required CartaoCreditoModel cartao,
  });

  Future<bool> updateCartao({required CartaoCreditoModel cartao});

  Future<bool> deleteCartao({required String id});

  Future<List<FaturaModel>> getFaturas({
    required String usuarioId,
    String? cartaoId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  });

  Future<FaturaModel?> createFatura({required FaturaModel fatura});

  Future<bool> updateFatura({required FaturaModel fatura});

  Future<bool> deleteFatura({required String id});

  Future<List<CategoriaTransacaoModel>> getCategorias({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  });

  Future<bool> createCategoria({
    required String name,
    String? icone,
    required String hexColor,
    required String usuarioId,
  });

  Future<bool> updateCategoria({
    required String id,
    required String name,
    String? icone,
    required String hexColor,
  });

  Future<bool> deleteCategoria({required String id});

  Future<List<TransacaoModel>> getTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  });

  Future<Set<String>> getActiveTransacaoIdsInMonth({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
  });

  Future<List<TransacaoModel>> getRecurrenceSeries({
    required String recurrenceId,
  });

  Future<List<DivisaoTransacaoModel>> getDivisoes({
    required List<String> contatoResponsavelIds,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  });

  Future<String> createRecorrenciaRow({
    required String tipoRecorrencia,
    required int frequencia,
    int? totalParcelas,
    int? parcelaInicio,
    DateTime? fimRecorrencia,
  });

  Future<void> updateAccountBalance({
    required String contaId,
    required double newSaldo,
  });

  Future<void> deleteRow({required String tableId, required String rowId});

  Future<void> updateRow({
    required String tableId,
    required String rowId,
    required Map<String, dynamic> data,
  });

  Future<void> executeBatchOperations(List<Map<String, dynamic>> operations);

  Stream<List<ContatoModel>> watchContatos({required String usuarioId});

  Stream<List<ContaModel>> watchContas({required String usuarioId});

  Stream<List<CartaoCreditoModel>> watchCartoes({required String usuarioId});

  Stream<List<FaturaModel>> watchFaturas({
    required String usuarioId,
    String? cartaoId,
  });

  Stream<List<CategoriaTransacaoModel>> watchCategorias({
    required String usuarioId,
  });

  Stream<List<TransacaoModel>> watchTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
  });

  Future<void> saveSetting(String key, String value);

  Future<String?> getSetting(String key);
}
