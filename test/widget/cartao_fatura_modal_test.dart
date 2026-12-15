import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart' as mobx;
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/cartao_fatura_modal.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/categoria_transacao_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';

class _FakeFaturaModalController implements FinancasController {
  _FakeFaturaModalController({
    required List<CartaoCreditoModel> cartoes,
    required List<FaturaModel> faturas,
    required List<TransacaoModel> transacoes,
    required List<ContaModel> contas,
    this.isSyncing = false,
  }) {
    mobx.runInAction(() {
      _cartoes.addAll(cartoes);
      _faturas.addAll(faturas);
      _transacoes.addAll(transacoes);
      _contas.addAll(contas);
    });
  }

  final mobx.ObservableList<CartaoCreditoModel> _cartoes =
      mobx.ObservableList<CartaoCreditoModel>();
  final mobx.ObservableList<FaturaModel> _faturas =
      mobx.ObservableList<FaturaModel>();
  final mobx.ObservableList<TransacaoModel> _transacoes =
      mobx.ObservableList<TransacaoModel>();
  final mobx.ObservableList<ContaModel> _contas =
      mobx.ObservableList<ContaModel>();
  @override
  final bool isSyncing;
  final List<DateTime> syncedMonths = [];

  String? lastPaidFaturaId;
  String? lastPaidContaId;
  double? lastPaidValor;
  bool? lastPaidConsolidada;
  bool? lastPaidAbaterSaldoConta;
  String? lastPaidCartaoId;
  String? updatedDatesFaturaId;
  DateTime? updatedFechamento;
  DateTime? updatedVencimento;
  TransacaoModel? estornadoPagamento;

  @override
  List<CartaoCreditoModel> get cartoesList => _cartoes;

  @override
  List<FaturaModel> get faturasList => _faturas;

  @override
  List<TransacaoModel> get transacoesList => _transacoes;

  @override
  List<ContaModel> get contasList => _contas;

  @override
  Future<void> syncMonth(DateTime targetMonth) async {
    syncedMonths.add(DateTime(targetMonth.year, targetMonth.month));
  }

  @override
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
    lastPaidFaturaId = faturaId;
    lastPaidContaId = contaOrigemId;
    lastPaidValor = valor;
    lastPaidConsolidada = consolidada;
    lastPaidAbaterSaldoConta = abaterSaldoConta;
    lastPaidCartaoId = cartaoId;
    return true;
  }

  @override
  Future<bool> atualizarDatasFatura({
    required String faturaId,
    required DateTime novaDataFechamento,
    required DateTime novaDataVencimento,
  }) async {
    updatedDatesFaturaId = faturaId;
    updatedFechamento = novaDataFechamento;
    updatedVencimento = novaDataVencimento;
    return true;
  }

  @override
  Future<bool> excluirPagamentoFatura(TransacaoModel pagamento) async {
    estornadoPagamento = pagamento;
    return true;
  }

  @override
  Future<FaturaModel?> obterOuCriarFatura({
    required CartaoCreditoModel cartao,
    required int ano,
    required int mes,
  }) async {
    final existing = _faturas.where(
      (f) => f.cartaoId == cartao.id && f.ano == ano && f.mes == mes,
    );
    if (existing.isNotEmpty) return existing.first;
    final created = FaturaModel(
      id: 'fat_${ano}_$mes',
      userId: cartao.userId,
      cartaoId: cartao.id,
      ano: ano,
      mes: mes,
      dataFechamento: DateTime(ano, mes, 3),
      dataVencimento: DateTime(ano, mes, cartao.diaVencimento),
    );
    mobx.runInAction(() => _faturas.add(created));
    return created;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  final contaNu = ContaModel(
    id: 'acc-1',
    name: 'Nubank Conta',
    userId: 'user-1',
    saldoAtual: 3500.0,
  );

  final cartao = CartaoCreditoModel(
    id: 'card-1',
    userId: 'user-1',
    nome: 'Nubank UV',
    limite: 5000.0,
    contaPagamentoId: contaNu.id,
    corHex: AppColors.customizablePastelColors[9].toHex(),
  );

  final fatNov = FaturaModel(
    id: 'fat-nov',
    userId: 'user-1',
    cartaoId: cartao.id,
    ano: 2026,
    mes: 11,
    dataFechamento: DateTime(2026, 11, 3),
    dataVencimento: DateTime(2026, 11, 10),
    status: StatusFatura.paga.value,
    valorTotal: 250.0,
    valorPago: 250.0,
  );

  final fatDez = FaturaModel(
    id: 'fat-dez',
    userId: 'user-1',
    cartaoId: cartao.id,
    ano: 2026,
    mes: 12,
    dataFechamento: DateTime(2026, 12, 3),
    dataVencimento: DateTime(2026, 12, 10),
    status: StatusFatura.parcial.value,
    valorTotal: 600.0,
    valorPago: 200.0,
  );

  final catFood = CategoriaTransacaoModel(
    id: 'cat-1',
    userId: 'user-1',
    name: 'Alimentação',
    icone: 'restaurant',
    cor: AppColors.pastelWarning,
  );

  final txDezCompra = TransacaoModel(
    id: 'tx-1',
    descricao: 'Supermercado Dezembro',
    valor: 600.0,
    tipo: 'despesa',
    dataCompetencia: DateTime(2026, 12, 10),
    dataCompra: DateTime(2026, 12, 2),
    cartaoCredito: cartao,
    fatura: fatDez,
    categoria: catFood,
    consolidada: false,
    divisoes: const [],
  );

  final txDezPagamento = TransacaoModel(
    id: 'tx-pag-1',
    descricao: 'Pagamento Parcial Fatura',
    valor: 200.0,
    tipo: TipoTransacao.pagamentoFatura.value,
    dataCompetencia: DateTime(2026, 12, 6),
    conta: contaNu,
    cartaoCredito: cartao,
    fatura: fatDez,
    consolidada: true,
    divisoes: const [],
  );

  final txNovCompra = TransacaoModel(
    id: 'tx-nov',
    descricao: 'Cinema Novembro',
    valor: 250.0,
    tipo: 'despesa',
    dataCompetencia: DateTime(2026, 11, 10),
    dataCompra: DateTime(2026, 10, 29),
    cartaoCredito: cartao,
    fatura: fatNov,
    consolidada: false,
    divisoes: const [],
  );

  Widget buildModalApp({
    required _FakeFaturaModalController controller,
    Size viewport = const Size(1280, 800),
  }) {
    return MediaQuery(
      data: MediaQueryData(size: viewport),
      child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: CartaoFaturaModal(
              cartao: cartao,
              controller: controller,
              initialMonth: DateTime(2026, 12),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'Exibe seletor < Mês/Ano >, datas, resumo de pagamento parcial, barra de progresso e lista de transações/pagamentos',
    (tester) async {
      final controller = _FakeFaturaModalController(
        cartoes: [cartao],
        faturas: [fatNov, fatDez],
        transacoes: [txDezCompra, txDezPagamento, txNovCompra],
        contas: [contaNu],
      );

      await tester.pumpWidget(buildModalApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('Nubank UV'), findsOneWidget);
      expect(find.text('Parcial'), findsOneWidget);
      expect(find.textContaining('03/12/2026'), findsOneWidget);
      expect(find.textContaining('10/12/2026'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsAtLeastNWidgets(1));
      expect(find.text('Supermercado Dezembro'), findsOneWidget);
      expect(find.text('Pagamento Parcial Fatura'), findsOneWidget);

      // Navega para Novembro/2026 pelo seletor de faturas
      await tester.tap(find.byTooltip('Fatura anterior'));
      await tester.pumpAndSettle();

      expect(find.text('Paga'), findsOneWidget);
      expect(find.text('Cinema Novembro'), findsOneWidget);
    },
  );

  testWidgets(
    'Abre diálogo Pagar fatura pré-preenchido com restante e registra pagamento parcial',
    (tester) async {
      final controller = _FakeFaturaModalController(
        cartoes: [cartao],
        faturas: [fatDez],
        transacoes: [txDezCompra, txDezPagamento],
        contas: [contaNu],
      );

      await tester.pumpWidget(buildModalApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('fatura_pagar_button')));
      await tester.pumpAndSettle();

      final valorField = find.byKey(const Key('pagamento_fatura_valor_field'));
      expect(valorField, findsOneWidget);
      // valorRestante = 600 - 200 = 400,00
      final TextFormField tf = tester.widget(valorField);
      expect(tf.controller?.text, '400,00');

      // Altera para pagamento parcial 150,00
      await tester.enterText(valorField, '150,00');
      await tester.tap(
        find.byKey(const Key('pagamento_fatura_confirmar_button')),
      );
      await tester.pumpAndSettle();

      expect(controller.lastPaidFaturaId, 'fat-dez');
      expect(controller.lastPaidContaId, contaNu.id);
      expect(controller.lastPaidValor, closeTo(150.0, 0.001));
    },
  );

  testWidgets(
    'Botão de editar datas da fatura aciona atualizarDatasFatura',
    (tester) async {
      final controller = _FakeFaturaModalController(
        cartoes: [cartao],
        faturas: [fatDez],
        transacoes: [txDezCompra],
        contas: [contaNu],
      );

      await tester.pumpWidget(buildModalApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('fatura_editar_datas_button')));
      await tester.pumpAndSettle();

      expect(find.text('Ajustar Datas da Fatura'), findsOneWidget);
      await tester.tap(
        find.byKey(const Key('fatura_salvar_datas_button')),
      );
      await tester.pumpAndSettle();

      expect(controller.updatedDatesFaturaId, 'fat-dez');
    },
  );

  testWidgets(
    'Renderiza sem overflow em viewports 360x720 (mobile) e 1280x800 (desktop)',
    (tester) async {
      final controller = _FakeFaturaModalController(
        cartoes: [cartao],
        faturas: [fatDez],
        transacoes: [txDezCompra, txDezPagamento],
        contas: [contaNu],
      );

      for (final viewport in [const Size(360, 720), const Size(1280, 800)]) {
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          buildModalApp(controller: controller, viewport: viewport),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Nubank UV'), findsOneWidget);
        expect(find.text('Supermercado Dezembro'), findsOneWidget);
      }
    },
  );

  testWidgets(
    'Exibe lançamentos e total recalculado quando fatura persistida possui cartaoId vazio',
    (tester) async {
      final fatSemCartaoId = FaturaModel(
        id: 'fat-dez',
        userId: 'user-1',
        cartaoId: '',
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 12, 3),
        dataVencimento: DateTime(2026, 12, 10),
      );
      final txSemTotalPersistido = TransacaoModel(
        id: 'tx-sem-total',
        descricao: 'Padaria Pós Migração',
        valor: 185.50,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 12, 10),
        dataCompra: DateTime(2026, 12),
        cartaoCredito: cartao,
        fatura: fatSemCartaoId,
        consolidada: false,
        divisoes: const [],
      );

      final controller = _FakeFaturaModalController(
        cartoes: [cartao],
        faturas: [fatSemCartaoId],
        transacoes: [txSemTotalPersistido],
        contas: [contaNu],
      );

      await tester.pumpWidget(buildModalApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('Padaria Pós Migração'), findsOneWidget);
      expect(find.textContaining('185,50'), findsWidgets);
    },
  );

  testWidgets(
    'Exibe lançamentos e total recalculado quando faturasList está desatualizada sem a fatura',
    (tester) async {
      final txOrfaFatura = TransacaoModel(
        id: 'tx-orfa-fat',
        descricao: 'Farmácia Sem Fatura na Lista',
        valor: 99.90,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 12, 10),
        dataCompra: DateTime(2026, 12, 2),
        cartaoCredito: cartao,
        fatura: fatDez,
        consolidada: false,
        divisoes: const [],
      );

      final controller = _FakeFaturaModalController(
        cartoes: [cartao],
        faturas: const [],
        transacoes: [txOrfaFatura],
        contas: [contaNu],
      );

      await tester.pumpWidget(buildModalApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('Farmácia Sem Fatura na Lista'), findsOneWidget);
      expect(find.textContaining('99,90'), findsWidgets);
    },
  );

  testWidgets(
    'Navegar para próxima fatura aciona syncMonth para sincronizar fatura futura',
    (tester) async {
      final controller = _FakeFaturaModalController(
        cartoes: [cartao],
        faturas: [fatDez],
        transacoes: [txDezCompra],
        contas: [contaNu],
      );

      await tester.pumpWidget(buildModalApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Próxima fatura'));
      await tester.pumpAndSettle();

      expect(
        controller.syncedMonths.any((m) => m.year == 2027 && m.month == 1),
        isTrue,
      );
    },
  );

  testWidgets(
    'Exibe carregamento sem mensagem de vazio quando isSyncing é true',
    (tester) async {
      final controller = _FakeFaturaModalController(
        cartoes: [cartao],
        faturas: const [],
        transacoes: const [],
        contas: [contaNu],
        isSyncing: true,
      );

      await tester.pumpWidget(buildModalApp(controller: controller));
      await tester.pump();

      expect(
        find.byWidgetPredicate(
          (w) => w is LinearProgressIndicator && w.value == null,
        ),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Nenhuma compra lançada nesta fatura.'), findsNothing);
    },
  );

  testWidgets(
    'Desativar Abater do saldo da conta registra pagamento consolidado sem abater saldo e repassa cartaoId',
    (tester) async {
      final controller = _FakeFaturaModalController(
        cartoes: [cartao],
        faturas: [fatDez],
        transacoes: [txDezCompra, txDezPagamento],
        contas: [contaNu],
      );

      await tester.pumpWidget(buildModalApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('fatura_pagar_button')));
      await tester.pumpAndSettle();

      final abaterSwitch = find.byKey(
        const Key('pagamento_fatura_abater_saldo_switch'),
      );
      expect(abaterSwitch, findsOneWidget);
      await tester.tap(abaterSwitch);
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('pagamento_fatura_confirmar_button')),
      );
      await tester.pumpAndSettle();

      expect(controller.lastPaidFaturaId, 'fat-dez');
      expect(controller.lastPaidConsolidada, isTrue);
      expect(controller.lastPaidAbaterSaldoConta, isFalse);
      expect(controller.lastPaidCartaoId, cartao.id);
    },
  );
}
