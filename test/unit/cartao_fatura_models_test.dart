import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';

void main() {
  group('Enums de Cartão e Fatura', () {
    test('TipoTransacao reconhece pagamento_fatura', () {
      final tipo = TipoTransacao.fromString('pagamento_fatura');
      expect(tipo, TipoTransacao.pagamentoFatura);
      expect(tipo.isPagamentoFatura, isTrue);
      expect(tipo.isDespesa, isFalse);
      expect(tipo.value, 'pagamento_fatura');
      expect(tipo.label, 'Pagamento de Fatura');
    });

    test('ModoFechamentoCartao faz parse seguro com fallback diasAntes', () {
      expect(
        ModoFechamentoCartao.fromString('dia_fixo'),
        ModoFechamentoCartao.diaFixo,
      );
      expect(
        ModoFechamentoCartao.fromString('  DIAS_ANTES  '),
        ModoFechamentoCartao.diasAntes,
      );
      expect(
        ModoFechamentoCartao.fromString(null),
        ModoFechamentoCartao.diasAntes,
      );
      expect(
        ModoFechamentoCartao.fromString('invalido'),
        ModoFechamentoCartao.diasAntes,
      );
      expect(ModoFechamentoCartao.diasAntes.isDiasAntes, isTrue);
      expect(ModoFechamentoCartao.diaFixo.isDiaFixo, isTrue);
    });

    test('StatusFatura faz parse seguro com fallback aberta', () {
      expect(StatusFatura.fromString('aberta').isAberta, isTrue);
      expect(StatusFatura.fromString('fechada').isFechada, isTrue);
      expect(StatusFatura.fromString('PARCIAL').isParcial, isTrue);
      expect(StatusFatura.fromString('paga').isPaga, isTrue);
      expect(StatusFatura.fromString(null), StatusFatura.aberta);
      expect(StatusFatura.fromString('desconhecido'), StatusFatura.aberta);
    });
  });

  group('CartaoCreditoModel', () {
    test('fromMap, toJson, fromJson, copyWith, equality e cor funcionam', () {
      final card = CartaoCreditoModel.fromMap({
        r'$id': 'card1',
        'userId': 'u1',
        'nome': 'Nubank',
        'modoFechamento': 'dias_antes',
        'diaFechamento': 7,
        'diaVencimento': 10,
        'limite': 5000.0,
        'contaPagamentoId': 'conta1',
        'corHex': '#7CB9A8',
        'arquivado': false,
      });

      expect(card.id, 'card1');
      expect(card.userId, 'u1');
      expect(card.nome, 'Nubank');
      expect(card.modoFechamentoEnum, ModoFechamentoCartao.diasAntes);
      expect(card.diaFechamento, 7);
      expect(card.diaVencimento, 10);
      expect(card.limite, 5000.0);
      expect(card.contaPagamentoId, 'conta1');
      expect(card.cor, const Color(0xFF7CB9A8));
      expect(card.arquivado, isFalse);

      final fromJson = CartaoCreditoModel.fromJson(card.toJson());
      expect(fromJson.nome, 'Nubank');
      expect(fromJson.limite, 5000.0);

      final copy = card.copyWith(nome: 'Nubank Violeta', arquivado: true);
      expect(copy.nome, 'Nubank Violeta');
      expect(copy.arquivado, isTrue);
      expect(copy, isNot(equals(card)));
      expect(card.toString(), contains('Nubank'));

      final same = card.copyWith();
      expect(same, equals(card));
      expect(same.hashCode, equals(card.hashCode));
    });

    test('aplica valores padrão e trata corHex sem # ou inválida', () {
      final cardDefaults = CartaoCreditoModel.fromMap({
        'id': 'card2',
        'nome': 'Inter',
      });

      expect(cardDefaults.id, 'card2');
      expect(cardDefaults.modoFechamento, 'dias_antes');
      expect(cardDefaults.diaFechamento, 7);
      expect(cardDefaults.diaVencimento, 10);
      expect(cardDefaults.arquivado, isFalse);
      expect(cardDefaults.cor, isNull);

      final hexNoHash = cardDefaults.copyWith(corHex: 'A8D5BA');
      expect(hexNoHash.cor, const Color(0xFFA8D5BA));

      final invalidHex = cardDefaults.copyWith(corHex: 'xyz');
      expect(invalidHex.cor, isNull);
    });
  });

  group('FaturaModel', () {
    test('fromMap com Map, String ou cartaoId e cálculo de valorRestante', () {
      final fat1 = FaturaModel.fromMap({
        r'$id': 'fat1',
        'userId': 'u1',
        'cartaoCredito': {r'$id': 'card1', 'nome': 'Nubank'},
        'ano': 2026,
        'mes': 3,
        'dataFechamento': '2026-02-26T00:00:00.000',
        'dataVencimento': '2026-03-05T00:00:00.000',
        'status': 'parcial',
        'valorTotal': 1200.0,
        'valorPago': 450.0,
      });

      expect(fat1.id, 'fat1');
      expect(fat1.cartaoId, 'card1');
      expect(fat1.competenciaKey, '2026-03');
      expect(fat1.statusEnum, StatusFatura.parcial);
      expect(fat1.valorRestante, closeTo(750.0, 0.001));
      expect(fat1.toMap()['cartaoCredito'], 'card1');

      final fat2 = FaturaModel.fromMap({
        'id': 'fat2',
        'userId': 'u1',
        'cartaoCredito': 'card2',
        'ano': 2026,
        'mes': 12,
        'dataFechamento': '2026-12-03',
        'dataVencimento': '2026-12-10',
        'status': 'paga',
        'valorTotal': 500.0,
        'valorPago': 600.0,
      });
      expect(fat2.cartaoId, 'card2');
      expect(fat2.valorRestante, 0.0);

      final fat3 = FaturaModel.fromJson(fat1.toJson());
      expect(fat3.cartaoId, 'card1');
      expect(fat3.ano, 2026);
      expect(fat3.mes, 3);

      final copy = fat1.copyWith(status: 'paga', valorPago: 1200.0);
      expect(copy.statusEnum, StatusFatura.paga);
      expect(copy.valorRestante, 0.0);
      expect(copy, isNot(equals(fat1)));
      expect(fat1.copyWith(), equals(fat1));
      expect(fat1.copyWith().hashCode, equals(fat1.hashCode));
      expect(fat1.toString(), contains('2026-03'));
    });
  });

  group('TransacaoModel com Cartão e Fatura', () {
    test('parseia cartaoCredito, fatura e dataCompra via Map e String ID', () {
      final txMap = TransacaoModel.fromMap({
        r'$id': 'tx1',
        'descricao': 'Mercado',
        'valor': 150.0,
        'tipo': 'despesa',
        'dataCompetencia': '2026-12-10T00:00:00.000',
        'dataCompra': '2026-11-28T00:00:00.000',
        'consolidada': false,
        'cartaoCredito': {
          r'$id': 'card1',
          'nome': 'Nubank',
          'userId': 'u1',
        },
        'fatura': {
          r'$id': 'fat1',
          'userId': 'u1',
          'cartaoCredito': 'card1',
          'ano': 2026,
          'mes': 12,
          'dataFechamento': '2026-12-03T00:00:00.000',
          'dataVencimento': '2026-12-10T00:00:00.000',
        },
      });

      expect(txMap.isCartaoCredito, isTrue);
      expect(txMap.isPagamentoFatura, isFalse);
      expect(txMap.cartaoCredito?.id, 'card1');
      expect(txMap.fatura?.id, 'fat1');
      expect(txMap.dataCompra, DateTime(2026, 11, 28));
      expect(txMap.toMap()['cartaoCredito'], 'card1');
      expect(txMap.toMap()['fatura'], 'fat1');
      expect(txMap.toMap()['dataCompra'], isNotNull);

      final txStringIds = TransacaoModel.fromMap({
        'id': 'tx2',
        'descricao': 'Pagamento Fatura',
        'valor': 150.0,
        'tipo': 'pagamento_fatura',
        'dataCompetencia': '2026-12-10T00:00:00.000',
        'consolidada': true,
        'cartaoCredito': 'card1',
        'fatura': 'fat1',
      });

      expect(txStringIds.isPagamentoFatura, isTrue);
      expect(txStringIds.isCartaoCredito, isFalse);
      expect(txStringIds.cartaoCredito?.id, 'card1');
      expect(txStringIds.fatura?.id, 'fat1');
      expect(txStringIds.dataCompra, isNull);

      final txCopy = txMap.copyWith(valor: 200.0);
      expect(txCopy.valor, 200.0);
      expect(txCopy.cartaoCredito?.id, 'card1');
      expect(txCopy, isNot(equals(txMap)));
      expect(txMap.copyWith(), equals(txMap));
      expect(txMap.copyWith().hashCode, equals(txMap.hashCode));
    });
  });
}
