import 'package:flutter_test/flutter_test.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/cartao_fatura_service.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';

void main() {
  final cartaoDiasAntes = CartaoCreditoModel(
    id: 'c_dias',
    userId: 'u1',
    nome: 'Nubank',
    modoFechamento: ModoFechamentoCartao.diasAntes.value,
    diaVencimento: 5,
    limite: 3000.0,
  );

  final cartaoDiaFixoMesmoMes = CartaoCreditoModel(
    id: 'c_fixo_mesmo',
    userId: 'u1',
    nome: 'Inter',
    modoFechamento: ModoFechamentoCartao.diaFixo.value,
    diaFechamento: 3,
  );

  final cartaoDiaFixoMesAnterior = CartaoCreditoModel(
    id: 'c_fixo_ant',
    userId: 'u1',
    nome: 'Itaú',
    modoFechamento: ModoFechamentoCartao.diaFixo.value,
    diaFechamento: 25,
    diaVencimento: 5,
    limite: 5000.0,
  );

  group('CartaoFaturaService - Datas de Vencimento e Fechamento', () {
    test('calcularDataVencimento ajusta dias inválidos e normaliza mês', () {
      expect(
        CartaoFaturaService.calcularDataVencimento(2026, 2, 31),
        DateTime(2026, 2, 28),
      );
      expect(
        CartaoFaturaService.calcularDataVencimento(2024, 2, 31),
        DateTime(2024, 2, 29),
      );
      expect(
        CartaoFaturaService.calcularDataVencimento(2026, 4, 31),
        DateTime(2026, 4, 30),
      );
      expect(
        CartaoFaturaService.calcularDataVencimento(2026, 0, 10),
        DateTime(2025, 12, 10),
      );
      expect(
        CartaoFaturaService.calcularDataVencimento(2026, 13, 10),
        DateTime(2027, 1, 10),
      );
    });

    test('calcularDatasCiclo no modo dias_antes varia conforme dias do mês', () {
      final mar2026 = CartaoFaturaService.calcularDatasCiclo(
        cartao: cartaoDiasAntes,
        ano: 2026,
        mes: 3,
      );
      expect(mar2026.dataVencimento, DateTime(2026, 3, 5));
      expect(mar2026.dataFechamento, DateTime(2026, 2, 26));

      final abr2026 = CartaoFaturaService.calcularDatasCiclo(
        cartao: cartaoDiasAntes,
        ano: 2026,
        mes: 4,
      );
      expect(abr2026.dataVencimento, DateTime(2026, 4, 5));
      expect(abr2026.dataFechamento, DateTime(2026, 3, 29));

      final mai2026 = CartaoFaturaService.calcularDatasCiclo(
        cartao: cartaoDiasAntes,
        ano: 2026,
        mes: 5,
      );
      expect(mai2026.dataVencimento, DateTime(2026, 5, 5));
      expect(mai2026.dataFechamento, DateTime(2026, 4, 28));

      final jan2027 = CartaoFaturaService.calcularDatasCiclo(
        cartao: cartaoDiasAntes,
        ano: 2027,
        mes: 1,
      );
      expect(jan2027.dataVencimento, DateTime(2027, 1, 5));
      expect(jan2027.dataFechamento, DateTime(2026, 12, 29));
    });

    test('calcularDatasCiclo no modo dia_fixo (mesmo mês e mês anterior)', () {
      final mesmoMes = CartaoFaturaService.calcularDatasCiclo(
        cartao: cartaoDiaFixoMesmoMes,
        ano: 2026,
        mes: 12,
      );
      expect(mesmoMes.dataFechamento, DateTime(2026, 12, 3));
      expect(mesmoMes.dataVencimento, DateTime(2026, 12, 10));

      final mesAnterior = CartaoFaturaService.calcularDatasCiclo(
        cartao: cartaoDiaFixoMesAnterior,
        ano: 2027,
        mes: 1,
      );
      expect(mesAnterior.dataFechamento, DateTime(2026, 12, 25));
      expect(mesAnterior.dataVencimento, DateTime(2027, 1, 5));

      final fechamentoDia31EmFev = CartaoFaturaService.calcularDatasCiclo(
        cartao: cartaoDiaFixoMesAnterior.copyWith(diaFechamento: 31),
        ano: 2026,
        mes: 3,
      );
      expect(fechamentoDia31EmFev.dataFechamento, DateTime(2026, 2, 28));
      expect(fechamentoDia31EmFev.dataVencimento, DateTime(2026, 3, 5));
    });

    test('determinarCompetenciaParaCompra aloca corretamente antes e após fechamento', () {
      // Cartão dias_antes (vence 05/03, fecha 26/02)
      final antes = CartaoFaturaService.determinarCompetenciaParaCompra(
        cartao: cartaoDiasAntes,
        dataCompra: DateTime(2026, 2, 25),
      );
      expect(antes.ano, 2026);
      expect(antes.mes, 3);

      final noDia = CartaoFaturaService.determinarCompetenciaParaCompra(
        cartao: cartaoDiasAntes,
        dataCompra: DateTime(2026, 2, 26),
      );
      expect(noDia.ano, 2026);
      expect(noDia.mes, 4);

      // Cartão dia_fixo mesmo mês (fecha 03/12, vence 10/12)
      final fixoAntes = CartaoFaturaService.determinarCompetenciaParaCompra(
        cartao: cartaoDiaFixoMesmoMes,
        dataCompra: DateTime(2026, 12, 2),
      );
      expect(fixoAntes.ano, 2026);
      expect(fixoAntes.mes, 12);

      final fixoDepoisVirada = CartaoFaturaService.determinarCompetenciaParaCompra(
        cartao: cartaoDiaFixoMesmoMes,
        dataCompra: DateTime(2026, 12, 5),
      );
      expect(fixoDepoisVirada.ano, 2027);
      expect(fixoDepoisVirada.mes, 1);

      // Cartão dia_fixo mês anterior (fecha 25/12, vence 05/01/2027)
      final antAntes = CartaoFaturaService.determinarCompetenciaParaCompra(
        cartao: cartaoDiaFixoMesAnterior,
        dataCompra: DateTime(2026, 12, 24),
      );
      expect(antAntes.ano, 2027);
      expect(antAntes.mes, 1);

      final antNoDia = CartaoFaturaService.determinarCompetenciaParaCompra(
        cartao: cartaoDiaFixoMesAnterior,
        dataCompra: DateTime(2026, 12, 25),
      );
      expect(antNoDia.ano, 2027);
      expect(antNoDia.mes, 2);
    });

    test('listarCompetenciasProximas gera janela ordenada sem saltos', () {
      final ciclos = CartaoFaturaService.listarCompetenciasProximas(
        cartao: cartaoDiasAntes,
        referencia: DateTime(2026, 12),
        mesesAntes: 2,
        mesesDepois: 3,
      );
      expect(ciclos.length, 6);
      expect(ciclos.first.ano, 2026);
      expect(ciclos.first.mes, 10);
      expect(ciclos.last.ano, 2027);
      expect(ciclos.last.mes, 3);
    });
  });

  group('CartaoFaturaService - Recálculo de Fatura e Limite', () {
    final faturaBase = FaturaModel(
      id: 'f1',
      userId: 'u1',
      cartaoId: 'c_dias',
      ano: 2026,
      mes: 12,
      dataFechamento: DateTime(2026, 11, 28),
      dataVencimento: DateTime(2026, 12, 5),
    );

    TransacaoModel makeCompra(String id, double valor, {String tipo = 'despesa'}) {
      return TransacaoModel(
        id: id,
        descricao: 'Item $id',
        valor: valor,
        tipo: tipo,
        dataCompetencia: DateTime(2026, 12, 5),
        dataCompra: DateTime(2026, 11, 20),
        consolidada: false,
        cartaoCredito: cartaoDiasAntes,
        fatura: faturaBase,
        divisoes: const [],
      );
    }

    TransacaoModel makePagamento(String id, double valor, {bool consolidada = true}) {
      return TransacaoModel(
        id: id,
        descricao: 'Pagamento $id',
        valor: valor,
        tipo: TipoTransacao.pagamentoFatura.value,
        dataCompetencia: DateTime(2026, 12, 5),
        consolidada: consolidada,
        cartaoCredito: cartaoDiasAntes,
        fatura: faturaBase,
        divisoes: const [],
      );
    }

    test('recalcularFatura calcula total com estorno, pagamentos parciais e status', () {
      final aberta = CartaoFaturaService.recalcularFatura(
        fatura: faturaBase,
        transacoes: [
          makeCompra('1', 500.0),
          makeCompra('2', 120.0, tipo: 'receita'), // estorno
          makePagamento('p0', 100.0, consolidada: false), // ignorado
        ],
        hoje: DateTime(2026, 11, 25),
      );
      expect(aberta.valorTotal, closeTo(380.0, 0.001));
      expect(aberta.valorPago, 0.0);
      expect(aberta.statusEnum, StatusFatura.aberta);

      final fechada = CartaoFaturaService.recalcularFatura(
        fatura: faturaBase,
        transacoes: [makeCompra('1', 380.0)],
        hoje: DateTime(2026, 11, 28),
      );
      expect(fechada.statusEnum, StatusFatura.fechada);

      final parcial = CartaoFaturaService.recalcularFatura(
        fatura: faturaBase,
        transacoes: [
          makeCompra('1', 380.0),
          makePagamento('p1', 150.0),
        ],
        hoje: DateTime(2026, 12),
      );
      expect(parcial.valorPago, closeTo(150.0, 0.001));
      expect(parcial.statusEnum, StatusFatura.parcial);

      final paga = CartaoFaturaService.recalcularFatura(
        fatura: faturaBase,
        transacoes: [
          makeCompra('1', 380.0),
          makePagamento('p1', 150.0),
          makePagamento('p2', 230.0),
        ],
        hoje: DateTime(2026, 12, 5),
      );
      expect(paga.valorPago, closeTo(380.0, 0.001));
      expect(paga.statusEnum, StatusFatura.paga);

      final estornoMaior = CartaoFaturaService.recalcularFatura(
        fatura: faturaBase,
        transacoes: [makeCompra('1', 100.0, tipo: 'receita')],
        hoje: DateTime(2026, 11, 25),
      );
      expect(estornoMaior.valorTotal, 0.0);
    });

    test('calcularLimiteUtilizado e calcularLimiteDisponivel somam faturas em aberto', () {
      final fAberta = faturaBase.copyWith(
        id: 'f1',
        valorTotal: 1000.0,
        valorPago: 300.0,
        status: 'parcial',
      );
      final fFutura = faturaBase.copyWith(
        id: 'f2',
        mes: 1,
        ano: 2027,
        valorTotal: 500.0,
        valorPago: 0.0,
        status: 'aberta',
      );
      final fPaga = faturaBase.copyWith(
        id: 'f3',
        mes: 11,
        valorTotal: 800.0,
        valorPago: 800.0,
        status: 'paga',
      );

      final utilizado = CartaoFaturaService.calcularLimiteUtilizado(
        cartaoId: 'c_dias',
        faturas: [fAberta, fFutura, fPaga],
      );
      expect(utilizado, closeTo(1200.0, 0.001));

      final disponivel = CartaoFaturaService.calcularLimiteDisponivel(
        cartao: cartaoDiasAntes,
        faturas: [fAberta, fFutura, fPaga],
      );
      expect(disponivel, closeTo(1800.0, 0.001));

      expect(
        CartaoFaturaService.calcularLimiteDisponivel(
          cartao: cartaoDiaFixoMesmoMes,
          faturas: [fAberta],
        ),
        isNull,
      );
    });
  });

  group('CartaoFaturaService - Agrupamento Visual e Migração', () {
    test('agruparTransacoesDiaComFaturas agrupa faturas e oculta pagamento na visão global', () {
      final f1 = FaturaModel(
        id: 'f1',
        userId: 'u1',
        cartaoId: 'c_dias',
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 11, 28),
        dataVencimento: DateTime(2026, 12, 5),
        status: 'parcial',
        valorTotal: 300.0,
        valorPago: 100.0,
      );
      final t1 = TransacaoModel(
        id: 't1',
        descricao: 'Uber',
        valor: 50.0,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 12, 5),
        dataCompra: DateTime(2026, 11, 15),
        consolidada: false,
        cartaoCredito: cartaoDiasAntes,
        fatura: f1,
        divisoes: const [],
      );
      final t2 = TransacaoModel(
        id: 't2',
        descricao: 'Mercado',
        valor: 250.0,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 12, 5),
        dataCompra: DateTime(2026, 11, 18),
        consolidada: false,
        cartaoCredito: cartaoDiasAntes,
        fatura: f1,
        divisoes: const [],
      );
      final pag = TransacaoModel(
        id: 'p1',
        descricao: 'Pagamento Fatura Nubank',
        valor: 100.0,
        tipo: TipoTransacao.pagamentoFatura.value,
        dataCompetencia: DateTime(2026, 12, 5),
        conta: ContaModel(id: 'conta1', name: 'Itaú', userId: 'u1', saldoAtual: 1000),
        cartaoCredito: cartaoDiasAntes,
        fatura: f1,
        consolidada: true,
        divisoes: const [],
      );
      final avulsa = TransacaoModel(
        id: 'a1',
        descricao: 'Padaria',
        valor: 20.0,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 12, 5),
        conta: ContaModel(id: 'conta1', name: 'Itaú', userId: 'u1', saldoAtual: 1000),
        consolidada: true,
        divisoes: const [],
      );

      final global = CartaoFaturaService.agruparTransacoesDiaComFaturas(
        dayTransactions: [t1, t2, pag, avulsa],
        faturasById: {'f1': f1},
        cartoesById: {'c_dias': cartaoDiasAntes},
      );
      expect(global.gruposFatura.length, 1);
      expect(global.gruposFatura.first.transacoes.length, 2);
      expect(global.gruposFatura.first.totalExibido, closeTo(300.0, 0.001));
      expect(global.gruposFatura.first.autoExpandir, isFalse);
      expect(global.transacoesAvulsas.map((t) => t.id).toList(), ['a1']);

      final comBusca = CartaoFaturaService.agruparTransacoesDiaComFaturas(
        dayTransactions: [t1],
        faturasById: {'f1': f1},
        cartoesById: {'c_dias': cartaoDiasAntes},
        query: 'uber',
      );
      expect(comBusca.gruposFatura.first.autoExpandir, isTrue);

      final filtradoConta = CartaoFaturaService.agruparTransacoesDiaComFaturas(
        dayTransactions: [pag, avulsa],
        faturasById: {'f1': f1},
        cartoesById: {'c_dias': cartaoDiasAntes},
        selectedContaIds: {'conta1'},
      );
      expect(filtradoConta.transacoesAvulsas.map((t) => t.id).toList(), ['p1', 'a1']);
    });

    test('sugerirDiaVencimento e planejarMigracaoContaParaCartao processam histórico', () {
      final contaLegada = ContaModel(
        id: 'conta_nubank',
        name: 'Nubank Cartão',
        userId: 'u1',
        saldoAtual: -300.0,
      );
      final contaBanco = ContaModel(
        id: 'conta_itau',
        name: 'Itaú',
        userId: 'u1',
        saldoAtual: 2000.0,
      );

      final comprasEPagamentos = [
        TransacaoModel(
          id: 'c1',
          descricao: 'Supermercado',
          valor: 200.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 10, 10),
          conta: contaLegada,
          consolidada: true,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'c2',
          descricao: 'Farmácia',
          valor: 100.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 10, 10),
          conta: contaLegada,
          consolidada: true,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'est1',
          descricao: 'Cashback',
          valor: 20.0,
          tipo: 'receita',
          dataCompetencia: DateTime(2026, 10, 10),
          conta: contaLegada,
          consolidada: true,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'pag1',
          descricao: 'Pagamento Nubank',
          valor: 280.0,
          tipo: 'transferencia',
          dataCompetencia: DateTime(2026, 10, 10),
          conta: contaBanco,
          contaDestino: contaLegada,
          consolidada: true,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'exc1',
          descricao: 'Transferência saindo do cartão',
          valor: 50.0,
          tipo: 'transferencia',
          dataCompetencia: DateTime(2026, 10, 11),
          conta: contaLegada,
          contaDestino: contaBanco,
          consolidada: true,
          divisoes: const [],
        ),
      ];

      expect(
        CartaoFaturaService.sugerirDiaVencimento(comprasEPagamentos),
        10,
      );
      expect(CartaoFaturaService.sugerirDiaVencimento(const []), 10);

      final plano = CartaoFaturaService.planejarMigracaoContaParaCartao(
        contaOrigem: contaLegada,
        todasTransacoesDaConta: comprasEPagamentos,
        cartaoConfigurado: cartaoDiasAntes.copyWith(
          id: 'new_card',
          nome: contaLegada.name,
          diaVencimento: 10,
        ),
      );

      expect(plano.totalFaturas, 1);
      expect(plano.totalComprasMigraveis, 3);
      expect(plano.totalPagamentosMigraveis, 1);
      expect(plano.excecoes.length, 1);
      expect(plano.faturas.first.ano, 2026);
      expect(plano.faturas.first.mes, 10);
      expect(plano.faturas.first.valorTotal, closeTo(280.0, 0.001));
      expect(plano.faturas.first.valorPago, closeTo(280.0, 0.001));
      expect(plano.faturas.first.status, StatusFatura.paga.value);
    });

    test(
      'agruparTransacoesDiaComFaturas oculta pagamento_fatura avulso quando conta e cartão estão ambos selecionados',
      () {
        final fatura = FaturaModel(
          id: 'fat_combo',
          userId: 'u1',
          cartaoId: cartaoDiasAntes.id,
          ano: 2026,
          mes: 12,
          dataFechamento: DateTime(2026, 11, 28),
          dataVencimento: DateTime(2026, 12, 10),
          status: StatusFatura.paga.value,
          valorTotal: 300.0,
          valorPago: 300.0,
        );
        final contaBanco = ContaModel(
          id: 'acc_banco',
          name: 'Itaú',
          userId: 'u1',
          saldoAtual: 1000.0,
        );
        final dayTxs = [
          TransacaoModel(
            id: 'tx_comp',
            descricao: 'Supermercado',
            valor: 300.0,
            tipo: 'despesa',
            dataCompetencia: DateTime(2026, 12, 10),
            dataCompra: DateTime(2026, 11, 20),
            cartaoCredito: cartaoDiasAntes,
            fatura: fatura,
            consolidada: false,
            divisoes: const [],
          ),
          TransacaoModel(
            id: 'tx_pag_fat',
            descricao: 'Pagamento Fatura',
            valor: 300.0,
            tipo: TipoTransacao.pagamentoFatura.value,
            dataCompetencia: DateTime(2026, 12, 10),
            conta: contaBanco,
            cartaoCredito: cartaoDiasAntes,
            fatura: fatura,
            consolidada: true,
            divisoes: const [],
          ),
        ];

        // Conta + Cartão ambos selecionados -> pagamento avulso fica oculto
        final ambos = CartaoFaturaService.agruparTransacoesDiaComFaturas(
          dayTransactions: dayTxs,
          faturasById: {fatura.id: fatura},
          cartoesById: {cartaoDiasAntes.id: cartaoDiasAntes},
          selectedContaIds: {contaBanco.id},
          selectedCartaoIds: {cartaoDiasAntes.id},
        );
        expect(ambos.gruposFatura.length, 1);
        expect(ambos.transacoesAvulsas, isEmpty);

        // Apenas Conta selecionada (cartão não selecionado) -> pagamento visível no extrato
        final soConta = CartaoFaturaService.agruparTransacoesDiaComFaturas(
          dayTransactions: [dayTxs[1]],
          faturasById: {fatura.id: fatura},
          cartoesById: {cartaoDiasAntes.id: cartaoDiasAntes},
          selectedContaIds: {contaBanco.id},
        );
        expect(soConta.transacoesAvulsas.length, 1);

        // Filtro explícito por tipo Pagamento de Fatura -> pagamento visível mesmo com ambos selecionados
        final explicito = CartaoFaturaService.agruparTransacoesDiaComFaturas(
          dayTransactions: dayTxs,
          faturasById: {fatura.id: fatura},
          cartoesById: {cartaoDiasAntes.id: cartaoDiasAntes},
          selectedContaIds: {contaBanco.id},
          selectedCartaoIds: {cartaoDiasAntes.id},
          incluirPagamentosFatura: true,
        );
        expect(explicito.transacoesAvulsas.length, 1);
      },
    );
  });
}
