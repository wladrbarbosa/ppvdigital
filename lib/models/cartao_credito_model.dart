import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/models/enums.dart';

class CartaoCreditoModel {
  CartaoCreditoModel({
    required this.id,
    required this.userId,
    required this.nome,
    this.modoFechamento = 'dias_antes',
    this.diaFechamento = 7,
    this.diaVencimento = 10,
    this.limite,
    this.contaPagamentoId,
    this.corHex,
    this.arquivado = false,
  });

  factory CartaoCreditoModel.fromMap(Map<String, dynamic> map) {
    final String rawModo =
        (map['modoFechamento'] as String?)?.trim() ?? 'dias_antes';
    return CartaoCreditoModel(
      id: map[r'$id'] as String? ?? map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      nome: map['nome'] as String? ?? '',
      modoFechamento: rawModo.isNotEmpty ? rawModo : 'dias_antes',
      diaFechamento: (map['diaFechamento'] as num?)?.toInt() ?? 7,
      diaVencimento: (map['diaVencimento'] as num?)?.toInt() ?? 10,
      limite: (map['limite'] as num?)?.toDouble(),
      contaPagamentoId: map['contaPagamentoId'] as String?,
      corHex: map['corHex'] as String?,
      arquivado: map['arquivado'] as bool? ?? false,
    );
  }

  factory CartaoCreditoModel.fromJson(String source) =>
      CartaoCreditoModel.fromMap(json.decode(source) as Map<String, dynamic>);

  final String id;
  final String userId;
  final String nome;
  final String modoFechamento;
  final int diaFechamento;
  final int diaVencimento;
  final double? limite;
  final String? contaPagamentoId;
  final String? corHex;
  final bool arquivado;

  ModoFechamentoCartao get modoFechamentoEnum =>
      ModoFechamentoCartao.fromString(modoFechamento);

  Color? get cor {
    final hex = corHex;
    if (hex == null || hex.trim().isEmpty) return null;
    try {
      return HexColor.fromHex(hex.trim());
    } catch (_) {
      return null;
    }
  }

  CartaoCreditoModel copyWith({
    String? id,
    String? userId,
    String? nome,
    String? modoFechamento,
    int? diaFechamento,
    int? diaVencimento,
    double? limite,
    String? contaPagamentoId,
    String? corHex,
    bool? arquivado,
  }) {
    return CartaoCreditoModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nome: nome ?? this.nome,
      modoFechamento: modoFechamento ?? this.modoFechamento,
      diaFechamento: diaFechamento ?? this.diaFechamento,
      diaVencimento: diaVencimento ?? this.diaVencimento,
      limite: limite ?? this.limite,
      contaPagamentoId: contaPagamentoId ?? this.contaPagamentoId,
      corHex: corHex ?? this.corHex,
      arquivado: arquivado ?? this.arquivado,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'nome': nome,
      'modoFechamento': modoFechamento,
      'diaFechamento': diaFechamento,
      'diaVencimento': diaVencimento,
      'limite': limite,
      'contaPagamentoId': contaPagamentoId,
      'corHex': corHex,
      'arquivado': arquivado,
    };
  }

  String toJson() => json.encode(toMap());

  @override
  String toString() {
    return 'CartaoCreditoModel(id: $id, userId: $userId, nome: $nome, modoFechamento: $modoFechamento, diaFechamento: $diaFechamento, diaVencimento: $diaVencimento, limite: $limite, contaPagamentoId: $contaPagamentoId, corHex: $corHex, arquivado: $arquivado)';
  }

  @override
  bool operator ==(covariant CartaoCreditoModel other) {
    if (identical(this, other)) return true;
    return other.id == id &&
        other.userId == userId &&
        other.nome == nome &&
        other.modoFechamento == modoFechamento &&
        other.diaFechamento == diaFechamento &&
        other.diaVencimento == diaVencimento &&
        other.limite == limite &&
        other.contaPagamentoId == contaPagamentoId &&
        other.corHex == corHex &&
        other.arquivado == arquivado;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userId.hashCode ^
        nome.hashCode ^
        modoFechamento.hashCode ^
        diaFechamento.hashCode ^
        diaVencimento.hashCode ^
        limite.hashCode ^
        contaPagamentoId.hashCode ^
        corHex.hashCode ^
        arquivado.hashCode;
  }
}
