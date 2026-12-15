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
}
