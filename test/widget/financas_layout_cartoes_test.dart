import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_layout.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/cartao_fatura_modal.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/fatura_colapsada_tile.dart';
import 'package:ppvdigital/app/login/login_controller.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/categoria_transacao_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/contato_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/repositories/financas_repository.dart';

class _InMemoryFinancasLayoutRepo implements FinancasRepository {
  final List<ContaModel> contas = [];
  final List<CartaoCreditoModel> cartoes = [];
  final List<FaturaModel> faturas = [];
  final List<CategoriaTransacaoModel> categorias = [];
  final List<ContatoModel> contatos = [];
  final List<TransacaoModel> transacoes = [];
  final Map<String, String> settings = {};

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
  Future<List<CartaoCreditoModel>> getCartoes({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => List.from(cartoes);

  @override
  Future<List<FaturaModel>> getFaturas({
    required String usuarioId,
    String? cartaoId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => List.from(faturas);

  @override
  Future<List<CategoriaTransacaoModel>> getCategorias({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => List.from(categorias);

  @override
  Future<List<ContatoModel>> getContatos({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => List.from(contatos);

  @override
  Future<List<TransacaoModel>> getTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => List.from(transacoes);

  @override
  Stream<List<ContaModel>> watchContas({required String usuarioId}) =>
      Stream.value(contas);

  @override
  Stream<List<CartaoCreditoModel>> watchCartoes({required String usuarioId}) =>
      Stream.value(cartoes);

  @override
  Stream<List<FaturaModel>> watchFaturas({
    required String usuarioId,
    String? cartaoId,
  }) => Stream.value(faturas);

  @override
  Stream<List<CategoriaTransacaoModel>> watchCategorias({
    required String usuarioId,
  }) => Stream.value(categorias);

  @override
  Stream<List<ContatoModel>> watchContatos({required String usuarioId}) =>
      Stream.value(contatos);

  @override
  Stream<List<TransacaoModel>> watchTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
  }) => Stream.value(transacoes);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeLoginController extends LoginController {
  @override
  void init() {}

  @override
  Future<void> loadUser() async {}

  @override
  String? get userid => 'u1';
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  late _InMemoryFinancasLayoutRepo repo;
  late FinancasController controller;

  final now = DateTime.now();
  final currentDue = DateTime(now.year, now.month, 10);
  final compraDate1 = DateTime(now.year, now.month, 2);
  final compraDate2 = DateTime(now.year, now.month, 3);

  late ContaModel contaNu;
  late CartaoCreditoModel cardNu;
  late CartaoCreditoModel cardInter;
  late FaturaModel fatNu;
  late FaturaModel fatInter;
  late CategoriaTransacaoModel catFood;
  late TransacaoModel txNu1;
  late TransacaoModel txNu2;
  late TransacaoModel txInter1;
  late TransacaoModel txContaAvulsa;

  setUp(() async {
    repo = _InMemoryFinancasLayoutRepo();
    controller = FinancasController(repo);

    if (Core.getIt.isRegistered<FinancasController>()) {
      await Core.getIt.unregister<FinancasController>();
    }
    Core.getIt.registerSingleton<FinancasController>(controller);

    if (Core.getIt.isRegistered<LoginController>()) {
      await Core.getIt.unregister<LoginController>();
    }
    Core.getIt.registerSingleton<LoginController>(_FakeLoginController());

    contaNu = ContaModel(
      id: 'acc_1',
      name: 'Nubank Conta',
      userId: 'u1',
      saldoAtual: 2500.0,
    );
    cardNu = CartaoCreditoModel(
      id: 'card_1',
      userId: 'u1',
      nome: 'Nubank UV',
      limite: 5000.0,
      corHex: AppColors.customizablePastelColors[9].toHex(),
    );
    cardInter = CartaoCreditoModel(
      id: 'card_2',
      userId: 'u1',
      nome: 'Inter Black',
      diaVencimento: 15,
      limite: 8000.0,
      corHex: AppColors.customizablePastelColors[16].toHex(),
    );
    fatNu = FaturaModel(
      id: 'fat_nu',
      userId: 'u1',
      cartaoId: cardNu.id,
      ano: now.year,
      mes: now.month,
      dataFechamento: DateTime(now.year, now.month, 3),
      dataVencimento: currentDue,
      status: StatusFatura.parcial.value,
      valorTotal: 450.0,
      valorPago: 150.0,
    );
    fatInter = FaturaModel(
      id: 'fat_inter',
      userId: 'u1',
      cartaoId: cardInter.id,
      ano: now.year,
      mes: now.month,
      dataFechamento: DateTime(now.year, now.month, 8),
      dataVencimento: DateTime(now.year, now.month, 15),
      valorTotal: 200.0,
    );
    catFood = CategoriaTransacaoModel(
      id: 'cat_1',
      userId: 'u1',
      name: 'Alimentação',
      icone: 'restaurant',
      cor: AppColors.pastelWarning,
    );

    txNu1 = TransacaoModel(
      id: 'tx_nu_1',
      descricao: 'Mercado Mensal',
      valor: 300.0,
      tipo: 'despesa',
      dataCompetencia: currentDue,
      dataCompra: compraDate1,
      cartaoCredito: cardNu,
      fatura: fatNu,
      categoria: catFood,
      consolidada: false,
      divisoes: const [],
    );
    txNu2 = TransacaoModel(
      id: 'tx_nu_2',
      descricao: 'Padaria Manhã',
      valor: 150.0,
      tipo: 'despesa',
      dataCompetencia: currentDue,
      dataCompra: compraDate2,
      cartaoCredito: cardNu,
      fatura: fatNu,
      categoria: catFood,
      consolidada: false,
      divisoes: const [],
    );
    txInter1 = TransacaoModel(
      id: 'tx_inter_1',
      descricao: 'Streaming Inter',
      valor: 200.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(now.year, now.month, 15),
      dataCompra: compraDate1,
      cartaoCredito: cardInter,
      fatura: fatInter,
      consolidada: false,
      divisoes: const [],
    );
    txContaAvulsa = TransacaoModel(
      id: 'tx_acc_1',
      descricao: 'Pix Aluguel',
      valor: 1200.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(now.year, now.month, 5),
      conta: contaNu,
      consolidada: true,
      divisoes: const [],
    );

    repo.contas.add(contaNu);
    repo.cartoes.addAll([cardNu, cardInter]);
    repo.faturas.addAll([fatNu, fatInter]);
    repo.categorias.add(catFood);
    repo.transacoes.addAll([txNu1, txNu2, txInter1, txContaAvulsa]);

    await controller.loadDocuments(selectedMonth: now);
  });

  tearDown(() async {
    FinancasController.financasFuture = null;
    await Core.getIt.reset();
  });

  testWidgets(
    'TabBar com 6 abas (incluindo Cartões) renderiza sem overflow em mobile 360x720 e desktop 1280x800',
    (tester) async {
      await controller.saveFinancasFilters({'tabIndex': 1});

      for (final viewport in [const Size(360, 720), const Size(1280, 800)]) {
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(size: viewport),
            child: const MaterialApp(
              home: FinancasLayout(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Dashboard'), findsOneWidget);
        expect(find.text('Transações'), findsOneWidget);
        expect(find.text('Contas'), findsOneWidget);
        expect(find.text('Cartões'), findsOneWidget);
        expect(find.text('Categorias'), findsOneWidget);
        expect(find.text('Contatos'), findsOneWidget);
      }
    },
  );

  testWidgets(
    'Aba Cartões lista cartões com limite/fatura atual e abre CartaoFaturaModal ao tocar',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await controller.saveFinancasFilters({'tabIndex': 1});
      await tester.pumpWidget(const MaterialApp(home: FinancasLayout()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Cartões'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cartões'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Nubank UV'), findsOneWidget);
      expect(find.text('Inter Black'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsAtLeastNWidgets(2));

      await tester.tap(find.text('Nubank UV'));
      await tester.pumpAndSettle();

      expect(find.byType(CartaoFaturaModal), findsOneWidget);
      expect(find.text('Mercado Mensal'), findsOneWidget);
    },
  );

  testWidgets(
    'Aba Transações exibe fatura colapsada por padrão, expande ao tocar, auto-expande na busca e adapta ações em lote',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: FinancasLayout()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Transações'));
      await tester.pumpAndSettle();

      // Fatura colapsada por padrão: título do grupo visível, compras individuais ocultas
      expect(find.byType(FaturaColapsadaTile), findsAtLeastNWidgets(1));
      expect(find.text('Fatura Nubank UV'), findsOneWidget);
      expect(find.text('Mercado Mensal'), findsNothing);
      expect(find.text('Padaria Manhã'), findsNothing);

      // Tocar no cabeçalho da fatura expande revelando os itens
      await tester.tap(find.byKey(const Key('fatura_colapsada_header_fat_nu')));
      await tester.pumpAndSettle();

      expect(find.text('Mercado Mensal'), findsOneWidget);
      expect(find.text('Padaria Manhã'), findsOneWidget);

      // Selecionar apenas uma transação de cartão -> oculta Consolidar/Desconsolidar e exibe Trocar Data da Compra
      final txTile = find.ancestor(
        of: find.text('Mercado Mensal'),
        matching: find.byType(ListTile),
      );
      await tester.tap(
        find.descendant(of: txTile, matching: find.byType(Checkbox)),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('Efetivar (Consolidar)'), findsNothing);
      expect(find.byTooltip('Desconsolidar (Tornar Prevista)'), findsNothing);
      expect(find.byTooltip('Trocar Data da Compra'), findsOneWidget);

      // Limpar seleção e testar auto-expansão pela busca (recolapsa antes)
      await tester.tap(find.byTooltip('Limpar Seleção'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('fatura_colapsada_header_fat_nu')));
      await tester.pumpAndSettle();
      expect(find.text('Mercado Mensal'), findsNothing);

      await tester.enterText(
        find.widgetWithText(TextField, 'Filtrar por descrição...'),
        'Mercado',
      );
      await tester.pumpAndSettle();

      expect(find.text('Mercado Mensal'), findsOneWidget);
    },
  );

  testWidgets(
    'Painel de filtros permite filtrar transações por Cartão(ões)',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: FinancasLayout()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Transações'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Filtros e Opções'));
      await tester.pumpAndSettle();

      expect(find.text('Filtrar por Cartão(ões)'), findsOneWidget);

      await tester.drag(find.byType(ListView).last, const Offset(0, -180));
      await tester.pumpAndSettle();

      final cartaoFilterTile = find.widgetWithText(
        CheckboxListTile,
        'Inter Black',
      );
      await tester.tap(cartaoFilterTile);
      await tester.pumpAndSettle();

      expect(find.text('Fatura Inter Black'), findsOneWidget);
      expect(find.text('Fatura Nubank UV'), findsNothing);
      expect(find.text('Pix Aluguel'), findsNothing);
    },
  );

  testWidgets(
    'Aba Cartões exibe seletor de mês sem overflow em 360x720 e permite navegar para faturas futuras',
    (tester) async {
      final futureMonth = DateTime(now.year, now.month + 2);
      final futureVenc = DateTime(futureMonth.year, futureMonth.month, 10);
      final futureFech = DateTime(futureMonth.year, futureMonth.month, 3);
      final fatFutura = FaturaModel(
        id: 'fat_nu_futura',
        userId: 'u1',
        cartaoId: cardNu.id,
        ano: futureMonth.year,
        mes: futureMonth.month,
        dataFechamento: futureFech,
        dataVencimento: futureVenc,
        valorTotal: 780.0,
      );
      final txFutura = TransacaoModel(
        id: 'tx_nu_futura',
        descricao: 'Viagem Parcelada Futura',
        valor: 780.0,
        tipo: 'despesa',
        dataCompetencia: futureVenc,
        dataCompra: now,
        cartaoCredito: cardNu,
        fatura: fatFutura,
        consolidada: false,
        divisoes: const [],
      );
      repo.faturas.add(fatFutura);
      repo.transacoes.add(txFutura);

      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await controller.saveFinancasFilters({'tabIndex': 3});
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(size: Size(360, 720)),
          child: MaterialApp(home: FinancasLayout()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Próximo mês').hitTestable(), findsOneWidget);

      await tester.tap(find.byTooltip('Próximo mês').hitTestable());
      await tester.pump();
      await tester.tap(find.byTooltip('Próximo mês').hitTestable());
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final mesFmt =
          '${futureMonth.month.toString().padLeft(2, '0')}/${futureMonth.year}';
      expect(find.text('Fatura $mesFmt'), findsWidgets);
      expect(find.textContaining('780,00'), findsWidgets);
    },
  );

  testWidgets(
    'Filtrar conta e cartão juntos não duplica saldo nem exibe pagamento_fatura avulso',
    (tester) async {
      final currentDue = DateTime(now.year, now.month, 10);
      final txPagamento = TransacaoModel(
        id: 'tx_pag_nu_combo',
        descricao: 'Pagamento Fatura Nubank UV',
        valor: 450.0,
        tipo: TipoTransacao.pagamentoFatura.value,
        dataCompetencia: currentDue,
        conta: contaNu,
        cartaoCredito: cardNu,
        fatura: fatNu,
        consolidada: true,
        divisoes: const [],
      );
      repo.transacoes.add(txPagamento);

      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await controller.saveFinancasFilters({
        'tabIndex': 1,
        'selectedContas': [contaNu.id],
        'selectedCartoes': [cardNu.id],
      });
      await controller.loadDocuments(
        selectedMonth: DateTime(now.year, now.month - 1),
      );
      await controller.loadDocuments(selectedMonth: now);
      expect(
        controller.transacoesList.any((t) => t.id == 'tx_pag_nu_combo'),
        isTrue,
      );
      await tester.pumpWidget(const MaterialApp(home: FinancasLayout()));
      await tester.pumpAndSettle();

      expect(find.text('Fatura Nubank UV'), findsOneWidget);
      expect(find.text('Pagamento Fatura Nubank UV'), findsNothing);
      // Dia 5 (-1.200,00) + Dia 10 (-450,00 compras, pagamento neutro) = -1.650,00
      expect(find.textContaining('1.650,00'), findsOneWidget);
      expect(find.textContaining('2.100,00'), findsNothing);
    },
  );
}
