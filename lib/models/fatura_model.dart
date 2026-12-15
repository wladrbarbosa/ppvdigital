import 'dart:convert';

import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/transacao_model.dart';

class FaturaModel {
  FaturaModel({
    required this.id,
    required this.userId,
    required this.cartaoId,
    required this.ano,
    required this.mes,
    required this.dataFechamento,
    required this.dataVencimento,
    this.status = 'aberta',
    this.valorTotal = 0.0,
    this.valorPago = 0.0,
  });

  factory FaturaModel.fromMap(Map<String, dynamic> map) {
    String parsedCartaoId = '';
    final dynamic rawCartao = map['cartaoCredito'];
    if (rawCartao is Map) {
      parsedCartaoId =
          rawCartao[r'$id'] as String? ?? rawCartao['id'] as String? ?? '';
    } else if (rawCartao is String) {
      parsedCartaoId = rawCartao;
    }
    if (parsedCartaoId.isEmpty) {
      parsedCartaoId = map['cartaoId'] as String? ?? '';
    }

    final String rawStatus = (map['status'] as String?)?.trim() ?? 'aberta';

    return FaturaModel(
      id: map[r'$id'] as String? ?? map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      cartaoId: parsedCartaoId,
      ano: (map['ano'] as num?)?.toInt() ?? DateTime.now().year,
      mes: (map['mes'] as num?)?.toInt() ?? DateTime.now().month,
      dataFechamento: TransacaoModel.parseDateCompetencia(
        map['dataFechamento'] as String? ?? '',
      ),
      dataVencimento: TransacaoModel.parseDateCompetencia(
        map['dataVencimento'] as String? ?? '',
      ),
      status: rawStatus.isNotEmpty ? rawStatus : 'aberta',
      valorTotal: (map['valorTotal'] as num?)?.toDouble() ?? 0.0,
      valorPago: (map['valorPago'] as num?)?.toDouble() ?? 0.0,
    );
  }

  factory FaturaModel.fromJson(String source) =>
      FaturaModel.fromMap(json.decode(source) as Map<String, dynamic>);

  final String id;
  final String userId;
  final String cartaoId;
  final int ano;
  final int mes;
  final DateTime dataFechamento;
  final DateTime dataVencimento;
  final String status;
  final double valorTotal;
  final double valorPago;

  StatusFatura get statusEnum => StatusFatura.fromString(status);

  String get competenciaKey => '$ano-${mes.toString().padLeft(2, '0')}';

  double get valorRestante => (valorTotal - valorPago).clamp(0.0, double.infinity);

  FaturaModel copyWith({
    String? id,
    String? userId,
    String? cartaoId,
    int? ano,
    int? mes,
    DateTime? dataFechamento,
    DateTime? dataVencimento,
    String? status,
    double? valorTotal,
    double? valorPago,
  }) {
    return FaturaModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      cartaoId: cartaoId ?? this.cartaoId,
      ano: ano ?? this.ano,
      mes: mes ?? this.mes,
      dataFechamento: dataFechamento ?? this.dataFechamento,
      dataVencimento: dataVencimento ?? this.dataVencimento,
      status: status ?? this.status,
      valorTotal: valorTotal ?? this.valorTotal,
      valorPago: valorPago ?? this.valorPago,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'cartaoCredito': cartaoId,
      'ano': ano,
      'mes': mes,
      'dataFechamento': dataFechamento.toIso8601String(),
      'dataVencimento': dataVencimento.toIso8601String(),
      'status': status,
      'valorTotal': valorTotal,
      'valorPago': valorPago,
    };
  }

  String toJson() => json.encode(toMap());

  @override
  String toString() {
    return 'FaturaModel(id: $id, userId: $userId, cartaoId: $cartaoId, competencia: $competenciaKey, dataFechamento: $dataFechamento, dataVencimento: $dataVencimento, status: $status, valorTotal: $valorTotal, valorPago: $valorPago)';
  }

  @override
  bool operator ==(covariant FaturaModel other) {
    if (identical(this, other)) return true;
    return other.id == id &&
        other.userId == userId &&
        other.cartaoId == cartaoId &&
        other.ano == ano &&
        other.mes == mes &&
        other.dataFechamento == dataFechamento &&
        other.dataVencimento == dataVencimento &&
        other.status == status &&
        other.valorTotal == valorTotal &&
        other.valorPago == valorPago;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userId.hashCode ^
        cartaoId.hashCode ^
        ano.hashCode ^
        mes.hashCode ^
        dataFechamento.hashCode ^
        dataVencimento.hashCode ^
        status.hashCode ^
        valorTotal.hashCode ^
        valorPago.hashCode;
  }
}
