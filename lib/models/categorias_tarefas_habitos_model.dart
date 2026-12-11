import 'dart:convert';
import 'dart:ui';

import 'package:ppvdigital/core.dart';

class CategoriasTarefasHabitosModel {
  CategoriasTarefasHabitosModel({
    required this.id,
    required this.nome,
    this.pai,
    required this.cor,
    this.icone,
    required this.usuario,
  });

  factory CategoriasTarefasHabitosModel.fromMap(Map<String, dynamic> map) {
    return CategoriasTarefasHabitosModel(
      id: (map['id'] ?? map[r'$id'] ?? '') as String,
      nome: (map['nome'] as String?) ?? '',
      pai: map['pai'] as String?,
      cor: HexColor.fromHex((map['cor'] as String?) ?? '#000000'),
      icone: map['icone'] as String?,
      usuario: (map['usuario'] as String?) ?? '',
    );
  }

  factory CategoriasTarefasHabitosModel.fromJson(String source) =>
      CategoriasTarefasHabitosModel.fromMap(
        json.decode(source) as Map<String, dynamic>,
      );

  final String id;
  final String nome;
  final String? pai;
  final Color cor;
  final String? icone;
  final String usuario;

  CategoriasTarefasHabitosModel copyWith({
    String? id,
    String? nome,
    String? pai,
    Color? cor,
    String? icone,
    bool clearIcone = false,
    String? usuario,
  }) {
    return CategoriasTarefasHabitosModel(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      pai: pai ?? this.pai,
      cor: cor ?? this.cor,
      icone: clearIcone ? null : (icone ?? this.icone),
      usuario: usuario ?? this.usuario,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'nome': nome,
      'pai': pai,
      'cor': cor.toHex(leadingHashSign: false),
      'icone': icone,
      'usuario': usuario,
    };
  }

  String toJson() => json.encode(toMap());

  @override
  String toString() {
    return 'CategoriasTarefasHabitosModel(id: $id, nome: $nome, pai: $pai, cor: ${cor.toHex(leadingHashSign: false)}, icone: $icone, usuario: $usuario)';
  }

  @override
  bool operator ==(covariant CategoriasTarefasHabitosModel other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.nome == nome &&
        other.pai == pai &&
        other.cor == cor &&
        other.icone == icone &&
        other.usuario == usuario;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        nome.hashCode ^
        pai.hashCode ^
        cor.hashCode ^
        icone.hashCode ^
        usuario.hashCode;
  }
}
