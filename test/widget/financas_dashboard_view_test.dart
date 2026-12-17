import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_layout.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/dashboard/accounts_and_contacts_cards.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/dashboard/dashboard_insights_strip.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/dashboard/thermometer_and_balance_cards.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/financas_dashboard_view.dart';
import 'package:ppvdigital/app/login/login_controller.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/app_colors.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/categoria_transacao_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/contato_model.dart';
import 'package:ppvdigital/models/divisao_transacao_model.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/models/transacao_recorrencia_model.dart';
import 'package:ppvdigital/repositories/financas_repository.dart';

class _MockFinancasRepo implements FinancasRepository {
  final List<ContaModel> contas = [];
  final List<CartaoCreditoModel> cartoes = [];
  final List<FaturaModel> faturas = [];
  final List<CategoriaTransacaoModel> categorias = [];
  final List<ContatoModel> contatos = [];
  final List<TransacaoModel> transacoes = [];
  final Map<String, String> settings = {};
  Completer<List<ContatoModel>>? contatosSyncCompleter;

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
  }) async => contas;

  @override
  Future<List<CategoriaTransacaoModel>> getCategorias({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => categorias;

  @override
  Future<List<ContatoModel>> getContatos({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) {
    if (contatosSyncCompleter != null && !contatosSyncCompleter!.isCompleted) {
      return contatosSyncCompleter!.future;
    }
    return Future.value(contatos);
  }

  @override
  Future<List<CartaoCreditoModel>> getCartoes({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => cartoes;

  @override
  Future<List<FaturaModel>> getFaturas({
    required String usuarioId,
    String? cartaoId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => faturas;

  @override
  Future<List<TransacaoModel>> getTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => transacoes;

  @override
  Stream<List<ContaModel>> watchContas({
    required String usuarioId,
    bool forceLocal = false,
  }) => Stream.value(contas);

  @override
  Stream<List<CartaoCreditoModel>> watchCartoes({
    required String usuarioId,
  }) => Stream.value(cartoes);

  @override
  Stream<List<FaturaModel>> watchFaturas({
    required String usuarioId,
    String? cartaoId,
  }) => Stream.value(faturas);

  @override
  Stream<List<CategoriaTransacaoModel>> watchCategorias({
    required String usuarioId,
    bool forceLocal = false,
  }) => Stream.value(categorias);

  @override
  Stream<List<ContatoModel>> watchContatos({
    required String usuarioId,
    bool forceLocal = false,
  }) => Stream.value(contatos);

  @override
  Stream<List<TransacaoModel>> watchTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
  }) => Stream.value(transacoes);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockLoginController extends LoginController {
  @override
  void init() {}

  @override
  Future<void> loadUser() async {}

  @override
  String? get userid => 'u1';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (MethodCall methodCall) async => '.',
      );

  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  late _MockFinancasRepo mockRepo;
  late FinancasController controller;

  void populateRichData(DateTime month) {
    final contaNu = ContaModel(
      id: 'acc-1',
      name: 'Nubank',
      userId: 'u1',
      saldoAtual: 1200,
    );
    final contaItau = ContaModel(
      id: 'acc-2',
      name: 'Itaú',
      userId: 'u1',
      saldoAtual: 300,
    );
    final selfContato = ContatoModel(
      id: 'ct-self',
      ownerId: 'u1',
      nome: 'Eu',
      userId: 'u1',
    );
    final amigo = ContatoModel(
      id: 'ct-ana',
      ownerId: 'u1',
      nome: 'Ana',
    );
    final catFood = CategoriaTransacaoModel(
      id: 'cat-1',
      userId: 'u1',
      name: 'Alimentação',
      icone: 'restaurant',
      cor: AppColors.pastelError,
    );
    final catHome = CategoriaTransacaoModel(
      id: 'cat-2',
      userId: 'u1',
      name: 'Moradia',
      icone: 'home',
      cor: AppColors.pastelInfo,
    );

    mockRepo.contas.addAll([contaNu, contaItau]);
    mockRepo.contatos.addAll([selfContato, amigo]);
    mockRepo.categorias.addAll([catFood, catHome]);

    mockRepo.transacoes.addAll([
      TransacaoModel(
        id: 't-sal',
        descricao: 'Salário',
        valor: 5000,
        tipo: 'receita',
        dataCompetencia: DateTime(month.year, month.month, 5),
        consolidada: true,
        conta: contaNu,
        divisoes: const [],
      ),
      TransacaoModel(
        id: 't-alug',
        descricao: 'Aluguel',
        valor: 1500,
        tipo: 'despesa',
        dataCompetencia: DateTime(month.year, month.month, 10),
        consolidada: false,
        conta: contaItau,
        categoria: catHome,
        recorrencia: TransacaoRecorrenciaModel(
          id: 'rec-alug',
          tipoRecorrencia: 'mês',
          frequencia: 1,
        ),
        divisoes: const [],
      ),
      TransacaoModel(
        id: 't-parc',
        descricao: 'Notebook (Parcela 1/2)',
        valor: 600,
        tipo: 'despesa',
        dataCompetencia: DateTime(month.year, month.month, 12),
        consolidada: false,
        conta: contaNu,
        categoria: catHome,
        recorrencia: TransacaoRecorrenciaModel(
          id: 'rec-note',
          tipoRecorrencia: 'mês',
          frequencia: 1,
          totalParcelas: 2,
          parcelaInicio: 1,
        ),
        divisoes: const [],
      ),
      TransacaoModel(
        id: 't-merc',
        descricao: 'Mercado',
        valor: 400,
        tipo: 'despesa',
        dataCompetencia: DateTime(month.year, month.month, 11),
        consolidada: true,
        conta: contaNu,
        categoria: catFood,
        divisoes: [
          DivisaoTransacaoModel(
            id: 'd1',
            transacaoId: 't-merc',
            contatoResponsavel: 'ct-self',
            peso: 1,
          ),
          DivisaoTransacaoModel(
            id: 'd2',
            transacaoId: 't-merc',
            contatoResponsavel: 'ct-ana',
            peso: 1,
          ),
        ],
      ),
      TransacaoModel(
        id: 't-reemb',
        descricao: 'Reembolso: Mercado',
        valor: 200,
        tipo: 'receita',
        dataCompetencia: DateTime(month.year, month.month, 15),
        consolidada: false,
        conta: contaNu,
        devedorContato: amigo,
        divisoes: const [],
      ),
      // Mês anterior para cálculo MoM
      TransacaoModel(
        id: 't-prev',
        descricao: 'Restaurante',
        valor: 150,
        tipo: 'despesa',
        dataCompetencia: DateTime(month.year, month.month - 1, 8),
        consolidada: true,
        conta: contaNu,
        categoria: catFood,
        divisoes: const [],
      ),
    ]);
  }

  setUp(() {
    mockRepo = _MockFinancasRepo();
    controller = FinancasController(mockRepo);

    if (Core.getIt.isRegistered<FinancasController>()) {
      Core.getIt.unregister<FinancasController>();
    }
    Core.getIt.registerSingleton<FinancasController>(controller);

    if (Core.getIt.isRegistered<LoginController>()) {
      Core.getIt.unregister<LoginController>();
    }
    Core.getIt.registerSingleton<LoginController>(_MockLoginController());
  });

  testWidgets('Renderiza todos os 9 gráficos e insights em desktop e mobile sem overflow', (
    tester,
  ) async {
    final targetMonth = DateTime(2026, 12);
    populateRichData(targetMonth);
    await controller.loadDocuments(selectedMonth: targetMonth);

    // Desktop viewport (2 colunas)
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FinancasDashboardView(
            selectedMonth: targetMonth,
            displayMonth: targetMonth,
            onMonthChanged: (_) {},
            activeUserId: 'u1',
            referenceToday: DateTime(2026, 12, 11),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Termômetro do Mês'), findsOneWidget);
    expect(find.text('Curva de Saldo Diário'), findsOneWidget);
    expect(find.text('Despesas por Categoria'), findsOneWidget);
    expect(find.text('Rigidez do Orçamento'), findsOneWidget);
    expect(find.text('Evolução Mensal'), findsOneWidget);
    expect(find.text('Horizonte de Parcelas e Fixos'), findsOneWidget);
    expect(find.text('Padrão de Gastos Variáveis'), findsOneWidget);
    expect(find.text('Saldo Atual vs. Projetado por Conta'), findsOneWidget);
    expect(find.text('Balanço com Contatos'), findsOneWidget);
    expect(find.textContaining('Insights do Período'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Mobile viewport (1 coluna)
    tester.view.physicalSize = const Size(400, 900);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Toggles interativos atualizam estado e persistem preferências', (
    tester,
  ) async {
    final targetMonth = DateTime(2026, 12);
    populateRichData(targetMonth);
    await controller.loadDocuments(selectedMonth: targetMonth);

    tester.view.physicalSize = const Size(1280, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FinancasDashboardView(
            selectedMonth: targetMonth,
            displayMonth: targetMonth,
            onMonthChanged: (_) {},
            activeUserId: 'u1',
            referenceToday: DateTime(2026, 12, 11),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tocar no chip Minha Cota
    await tester.tap(find.text('Minha Cota'));
    await tester.pumpAndSettle();

    // Tocar no chip Incluir Previstas
    await tester.tap(find.text('Incluir Previstas'));
    await tester.pumpAndSettle();

    // Tocar em 12m (primeiro encontrado é Evolução Mensal)
    await tester.tap(find.text('12m').first);
    await tester.pumpAndSettle();

    // Alternar Padrão para Semana e 3m
    await tester.tap(find.text('Semana'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3m'));
    await tester.pumpAndSettle();

    // Alternar Contatos para Mês
    await tester.tap(find.text('Mês').last);
    await tester.pumpAndSettle();

    // Abrir diálogo de filtro de Contas e selecionar Nubank
    await tester.tap(find.text('Contas: Todas'));
    await tester.pumpAndSettle();
    expect(find.text('Filtrar por Contas'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Nubank'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aplicar'));
    await tester.pumpAndSettle();

    expect(find.text('Contas (1)'), findsOneWidget);

    final savedJson = mockRepo.settings['financas_dashboard_prefs'];
    expect(savedJson, isNotNull);
    final decoded = json.decode(savedJson!) as Map<String, dynamic>;
    expect(decoded['minhaCotaOnly'], isTrue);
    expect(decoded['incluirPrevistas'], isFalse);
    expect(decoded['evolutionMonths'], 12);
    expect(decoded['spendingWindowMonths'], 3);
    expect(decoded['contactsAllOpen'], isFalse);
    expect(decoded['selectedContaIds'], ['acc-1']);
  });

  testWidgets('Exibe estado vazio sem erros quando não há transações nem contas', (
    tester,
  ) async {
    final targetMonth = DateTime(2026, 12);
    await controller.loadDocuments(selectedMonth: targetMonth);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FinancasDashboardView(
            selectedMonth: targetMonth,
            displayMonth: targetMonth,
            onMonthChanged: (_) {},
            activeUserId: 'u1',
            referenceToday: DateTime(2026, 12, 11),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Sem receitas ou despesas registradas neste mês.'),
      findsOneWidget,
    );
    expect(
      find.text('Nenhuma conta cadastrada para projetar saldos.'),
      findsOneWidget,
    );
  });

  testWidgets('FinancasLayout inicia na aba Dashboard e alterna entre abas', (tester) async {
    final now = DateTime.now();
    populateRichData(now);
    await controller.loadDocuments(selectedMonth: now);

    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(home: FinancasLayout()),
    );
    await tester.pumpAndSettle();

    // Deve abrir inicialmente na aba Dashboard (índice 0)
    expect(find.byType(FinancasDashboardView), findsOneWidget);
    expect(find.text('Termômetro do Mês'), findsOneWidget);

    // Alternar para Transações (índice 1) e verificar filtro na AppBar
    await tester.tap(find.text('Transações'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Filtros e Opções'), findsOneWidget);

    // Voltar para Dashboard
    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.byType(FinancasDashboardView), findsOneWidget);
  });

  testWidgets('Restaura preferências salvas, seleciona categoria e alterna legendas', (
    tester,
  ) async {
    final targetMonth = DateTime(2026, 12);
    populateRichData(targetMonth);
    mockRepo.settings['financas_dashboard_prefs'] = json.encode({
      'minhaCotaOnly': true,
      'incluirPrevistas': true,
      'evolutionMonths': 12,
      'horizonMonths': 12,
      'spendingWindowMonths': 3,
      'contactsAllOpen': false,
      'selectedContaIds': <String>[],
    });
    await controller.loadDocuments(selectedMonth: targetMonth);

    tester.view.physicalSize = const Size(1280, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FinancasDashboardView(
            selectedMonth: targetMonth,
            displayMonth: targetMonth,
            onMonthChanged: (_) {},
            activeUserId: 'u1',
            referenceToday: DateTime(2026, 12, 11),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tocar na linha da categoria Alimentação para destacar no Donut
    await tester.tap(find.text('Alimentação').first);
    await tester.pumpAndSettle();

    // Tocar nas legendas interativas do gráfico de Evolução Mensal
    await tester.tap(find.text('Receitas').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Despesas').last);
    await tester.pumpAndSettle();

    // Alternar horizonte para 6m
    await tester.tap(find.text('6m').last);
    await tester.pumpAndSettle();

    expect(find.text('Receitas × Despesas nos últimos 12 meses'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Renderiza corretamente no modo escuro (ThemeData.dark)', (
    tester,
  ) async {
    final targetMonth = DateTime(2026, 12);
    populateRichData(targetMonth);
    await controller.loadDocuments(selectedMonth: targetMonth);

    tester.view.physicalSize = const Size(1280, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: FinancasDashboardView(
            selectedMonth: targetMonth,
            displayMonth: targetMonth,
            onMonthChanged: (_) {},
            activeUserId: 'u1',
            referenceToday: DateTime(2026, 12, 11),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Termômetro do Mês'), findsOneWidget);
    expect(find.text('Balanço com Contatos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Exibe CircularProgressIndicator enquanto isSyncing == true sem cache local', (
    tester,
  ) async {
    final targetMonth = DateTime(2026, 12);
    final completer = Completer<List<ContatoModel>>();
    mockRepo.contatosSyncCompleter = completer;

    await controller.loadDocuments(selectedMonth: targetMonth);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FinancasDashboardView(
            selectedMonth: targetMonth,
            displayMonth: targetMonth,
            onMonthChanged: (_) {},
            activeUserId: 'u1',
            referenceToday: DateTime(2026, 12, 11),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(
      find.text('Sem receitas ou despesas registradas neste mês.'),
      findsNothing,
    );

    completer.complete(const []);
    await tester.pumpAndSettle();

    expect(
      find.text('Sem receitas ou despesas registradas neste mês.'),
      findsOneWidget,
    );
  });

  testWidgets('Exibe tooltips explicativos e Balanço com Contatos legível sem quebra no tema escuro', (
    tester,
  ) async {
    final targetMonth = DateTime(2026, 12);
    final contaNu = ContaModel(
      id: 'acc-1',
      name: 'Nubank',
      userId: 'u1',
      saldoAtual: 1200,
    );
    final amigo = ContatoModel(
      id: 'ct-ana',
      ownerId: 'u1',
      nome: 'Ana Carolina',
    );
    mockRepo.contas.add(contaNu);
    mockRepo.contatos.add(amigo);
    mockRepo.transacoes.addAll([
      TransacaoModel(
        id: 't-pagar',
        descricao: 'Partilha: Reforma',
        valor: 125430.90,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 12, 10),
        consolidada: false,
        conta: contaNu,
        credorContato: amigo,
        divisoes: const [],
      ),
      TransacaoModel(
        id: 't-receber',
        descricao: 'Reembolso: Equipamentos',
        valor: 84900.50,
        tipo: 'receita',
        dataCompetencia: DateTime(2026, 12, 12),
        consolidada: false,
        conta: contaNu,
        devedorContato: amigo,
        divisoes: const [],
      ),
    ]);
    await controller.loadDocuments(selectedMonth: targetMonth);

    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: FinancasDashboardView(
            selectedMonth: targetMonth,
            displayMonth: targetMonth,
            onMonthChanged: (_) {},
            activeUserId: 'u1',
            referenceToday: DateTime(2026, 12, 11),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tooltips nos controles, cards e em cada card de insight
    expect(find.byIcon(Icons.info_outline_rounded), findsAtLeastNWidgets(11));
    expect(find.byType(Tooltip), findsAtLeastNWidgets(14));
    final insightTooltips = tester.widgetList<Tooltip>(
      find.descendant(
        of: find.byType(DashboardInsightsStrip),
        matching: find.byType(Tooltip),
      ),
    );
    expect(insightTooltips.length, greaterThanOrEqualTo(2));
    expect(
      insightTooltips.every((t) => (t.message ?? '').trim().isNotEmpty),
      isTrue,
    );

    // Balanço com Contatos com valores altos sem quebra de linha e cor pastelError no dark mode
    final pagarFinder = find.descendant(
      of: find.byType(ContactsBalanceCard),
      matching: find.textContaining('-R\$\u00A0125.430,90'),
    );
    expect(pagarFinder, findsOneWidget);
    final pagarText = tester.widget<Text>(pagarFinder);
    expect(pagarText.maxLines, 1);
    expect(pagarText.softWrap, isFalse);
    expect(pagarText.style?.color, AppColors.pastelError);

    final receberFinder = find.descendant(
      of: find.byType(ContactsBalanceCard),
      matching: find.textContaining('+R\$\u00A084.900,50'),
    );
    expect(receberFinder, findsOneWidget);
    final receberText = tester.widget<Text>(receberFinder);
    expect(receberText.maxLines, 1);
    expect(receberText.softWrap, isFalse);
    expect(receberText.style?.color, AppColors.pastelSuccess);

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Filtro de cartões, projeção de fatura na conta pagadora, fatura sem conta pagadora e curva sem dupla contagem',
    (tester) async {
      final targetMonth = DateTime(2026, 12);
      final contaNu = ContaModel(
        id: 'acc-nu',
        name: 'Nubank Conta',
        userId: 'u1',
        saldoAtual: 1000.0,
      );
      final cardNu = CartaoCreditoModel(
        id: 'card-nu',
        userId: 'u1',
        nome: 'Nubank UV',
        diaFechamento: 3,
        contaPagamentoId: contaNu.id,
      );
      final cardSemConta = CartaoCreditoModel(
        id: 'card-inter',
        userId: 'u1',
        nome: 'Inter Black',
        diaFechamento: 8,
        diaVencimento: 20,
      );
      final fatPaga = FaturaModel(
        id: 'fat-nu-12',
        userId: 'u1',
        cartaoId: cardNu.id,
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 12, 3),
        dataVencimento: DateTime(2026, 12, 10),
        status: 'paga',
        valorTotal: 400.0,
        valorPago: 400.0,
      );
      final fatAberta = FaturaModel(
        id: 'fat-inter-12',
        userId: 'u1',
        cartaoId: cardSemConta.id,
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 12, 8),
        dataVencimento: DateTime(2026, 12, 20),
        valorTotal: 250.0,
      );
      final fatNuProx = FaturaModel(
        id: 'fat-nu-aberta',
        userId: 'u1',
        cartaoId: cardNu.id,
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 12, 12),
        dataVencimento: DateTime(2026, 12, 22),
        valorTotal: 300.0,
      );

      mockRepo.contas.add(contaNu);
      mockRepo.cartoes.addAll([cardNu, cardSemConta]);
      mockRepo.faturas.addAll([fatPaga, fatAberta, fatNuProx]);
      mockRepo.transacoes.addAll([
        TransacaoModel(
          id: 'tx-nov-saldo',
          descricao: 'Saldo Anterior',
          valor: 1400.0,
          tipo: 'receita',
          dataCompetencia: DateTime(2026, 11, 20),
          conta: contaNu,
          consolidada: true,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-paga-card',
          descricao: 'Mercado UV',
          valor: 400.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 10),
          dataCompra: DateTime(2026, 12),
          cartaoCredito: cardNu,
          fatura: fatPaga,
          consolidada: false,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-paga-pag',
          descricao: 'Pagamento Fatura UV',
          valor: 400.0,
          tipo: 'pagamento_fatura',
          dataCompetencia: DateTime(2026, 12, 10),
          conta: contaNu,
          cartaoCredito: cardNu,
          fatura: fatPaga,
          consolidada: true,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-aberta-nu',
          descricao: 'Farmácia UV',
          valor: 300.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 22),
          dataCompra: DateTime(2026, 12, 14),
          cartaoCredito: cardNu,
          fatura: fatNuProx,
          consolidada: false,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-aberta-inter',
          descricao: 'Compras Inter',
          valor: 250.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 20),
          dataCompra: DateTime(2026, 12, 6),
          cartaoCredito: cardSemConta,
          fatura: fatAberta,
          consolidada: false,
          divisoes: const [],
        ),
      ]);

      await controller.loadDocuments(selectedMonth: targetMonth);

      tester.view.physicalSize = const Size(1280, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FinancasDashboardView(
              selectedMonth: targetMonth,
              displayMonth: targetMonth,
              onMonthChanged: (_) {},
              activeUserId: 'u1',
              referenceToday: DateTime(2026, 12, 15),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Chip de filtro de cartões visível
      expect(find.text('Cartões: Todos'), findsOneWidget);
      // Curva final: 1400 (Nov) - 400 (fatPaga, sem duplicar pag) - 300 (fatNuProx) - 250 (fatAberta) = 450,00
      expect(find.textContaining('Final: R\$\u00A0450,00'), findsOneWidget);
      // Conta pagadora abatida para 700,00 e aviso de fatura sem conta pagadora (-250,00)
      expect(
        find.descendant(
          of: find.byType(AccountProjectionCard),
          matching: find.textContaining('R\$\u00A0700,00'),
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('Faturas sem conta pagadora: -R\$\u00A0250,00'),
        findsOneWidget,
      );

      // Abrir filtro de cartões e selecionar apenas Nubank UV
      await tester.tap(find.text('Cartões: Todos'));
      await tester.pumpAndSettle();
      expect(find.text('Filtrar por Cartões'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Nubank UV'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      expect(find.text('Cartões (1)'), findsOneWidget);
      expect(
        find.text('Fluxo líquido acumulado nos cartões selecionados'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Faturas sem conta pagadora:'),
        findsNothing,
      );

      final savedJson = mockRepo.settings['financas_dashboard_prefs'];
      expect(savedJson, isNotNull);
      final decoded = json.decode(savedJson!) as Map<String, dynamic>;
      expect(decoded['selectedCartaoIds'], ['card-nu']);

      // Limpar filtro pelo botão Todos
      await tester.tap(find.text('Cartões (1)'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Todos'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();
      expect(find.text('Cartões: Todos'), findsOneWidget);

      // Mobile viewport sem overflow
      tester.view.physicalSize = const Size(400, 900);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Seletor Acumulado/Mês na Curva de Saldo Diário alterna partida em R\$ 0,00, persiste e restaura preferência',
    (tester) async {
      final targetMonth = DateTime(2026, 12);
      final conta = ContaModel(
        id: 'acc-toggle',
        name: 'Principal',
        userId: 'u1',
        saldoAtual: 1000.0,
      );
      final card = CartaoCreditoModel(
        id: 'card-toggle',
        userId: 'u1',
        nome: 'Dourado',
        diaFechamento: 3,
        contaPagamentoId: conta.id,
      );
      final fat = FaturaModel(
        id: 'fat-toggle',
        userId: 'u1',
        cartaoId: card.id,
        ano: 2026,
        mes: 12,
        dataFechamento: DateTime(2026, 12, 3),
        dataVencimento: DateTime(2026, 12, 10),
        valorTotal: 250.0,
      );

      mockRepo.contas.add(conta);
      mockRepo.cartoes.add(card);
      mockRepo.faturas.add(fat);
      mockRepo.transacoes.addAll([
        TransacaoModel(
          id: 'tx-tgl-nov-prev',
          descricao: 'Saldo Anterior',
          valor: 500.0,
          tipo: 'receita',
          dataCompetencia: DateTime(2026, 11, 20),
          conta: conta,
          consolidada: true,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-tgl-rec',
          descricao: 'Salário',
          valor: 500.0,
          tipo: 'receita',
          dataCompetencia: DateTime(2026, 12, 5),
          conta: conta,
          consolidada: true,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx-tgl-desp',
          descricao: 'Mercado',
          valor: 250.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2026, 12, 10),
          cartaoCredito: card,
          fatura: fat,
          consolidada: false,
          divisoes: const [],
        ),
      ]);
      await controller.loadDocuments(selectedMonth: targetMonth);

      tester.view.physicalSize = const Size(1280, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FinancasDashboardView(
              selectedMonth: targetMonth,
              displayMonth: targetMonth,
              onMonthChanged: (_) {},
              activeUserId: 'u1',
              referenceToday: DateTime(2026, 12, 11),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Inicialmente Acumulado: saldoInicial (Nov +500, ignora saldoAtual=1000) + Dez (+500 - 250) = 750,00
      expect(
        find.descendant(
          of: find.byType(DailyBalanceCurveCard),
          matching: find.text('Acumulado'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(DailyBalanceCurveCard),
          matching: find.textContaining('Final: R\$\u00A0750,00'),
        ),
        findsOneWidget,
      );

      // Alternar para Mês (sem acúmulo): parte de R$ 0,00 -> Final = +500 - 250 = 250,00
      await tester.tap(
        find.descendant(
          of: find.byType(DailyBalanceCurveCard),
          matching: find.text('Mês'),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Sem acúmulo anterior (parte de R\$ 0,00 no mês)'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(DailyBalanceCurveCard),
          matching: find.textContaining('Final: R\$\u00A0250,00'),
        ),
        findsOneWidget,
      );

      final savedJson = mockRepo.settings['financas_dashboard_prefs'];
      expect(savedJson, isNotNull);
      final decoded = json.decode(savedJson!) as Map<String, dynamic>;
      expect(decoded['dailyBalanceAccumulate'], isFalse);

      // Reconstruir widget restaurando preferência salva
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FinancasDashboardView(
              key: const ValueKey('rebuilt_dashboard'),
              selectedMonth: targetMonth,
              displayMonth: targetMonth,
              onMonthChanged: (_) {},
              activeUserId: 'u1',
              referenceToday: DateTime(2026, 12, 11),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Sem acúmulo anterior (parte de R\$ 0,00 no mês)'),
        findsOneWidget,
      );

      // Ao filtrar somente cartão (isShareOnlyFlow == true), seletor Acumulado/Mês é ocultado
      await tester.tap(find.text('Cartões: Todos'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Dourado'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(DailyBalanceCurveCard),
          matching: find.text('Acumulado'),
        ),
        findsNothing,
      );

      // Mobile viewport sem overflow
      tester.view.physicalSize = const Size(400, 900);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
