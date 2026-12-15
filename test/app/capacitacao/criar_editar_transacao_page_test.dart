import 'package:appwrite/models.dart' as models;
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart' as mobx;
import 'package:ppvdigital/app/capacitacao/criar_editar_transacao_page.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/app/login/login_controller.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/categoria_transacao_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/contato_model.dart';
import 'package:ppvdigital/models/divisao_transacao_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/models/transacao_recorrencia_model.dart';
import 'package:ppvdigital/repositories/financas_repository.dart';
import 'package:ppvdigital/util.dart';

class MockLoginControllerForPage extends LoginController {
  @override
  void init() {}

  @override
  Future<void> loadUser() async {}

  @override
  models.User? get currentUser => models.User.fromMap({
    r'$id': 'user123',
    r'$createdAt': '2026-01-01',
    r'$updatedAt': '2026-01-01',
    'name': 'Wladimir',
    'registration': '2026-01-01',
    'status': true,
    'passwordUpdate': '2026-01-01',
    'email': 'wladimir@test.com',
    'phone': '',
    'emailVerification': true,
    'phoneVerification': false,
    'mfa': false,
    'accessedAt': '2026-01-01',
    'labels': <dynamic>[],
    'prefs': <String, dynamic>{},
    'targets': <dynamic>[],
  });
}

class MockRepoForPage implements FinancasRepository {
  final List<List<Map<String, dynamic>>> capturedBatches = [];
  final List<CartaoCreditoModel> cartoes = [];
  final List<FaturaModel> faturas = [];

  @override
  Future<String?> getSetting(String key) async => null;
  @override
  Future<void> saveSetting(String key, String value) async {}
  @override
  Future<bool> createConta({
    required String name,
    required double saldoInicial,
    required String usuarioId,
  }) async => true;
  @override
  Future<bool> updateConta({
    required String id,
    required String name,
    required double saldoAtual,
  }) async => true;
  @override
  Future<bool> deleteConta({required String id}) async => true;
  @override
  Future<bool> createCategoria({
    required String name,
    String? icone,
    required String hexColor,
    required String usuarioId,
  }) async => true;
  @override
  Future<bool> updateCategoria({
    required String id,
    required String name,
    String? icone,
    required String hexColor,
  }) async => true;
  @override
  Future<bool> deleteCategoria({required String id}) async => true;
  @override
  Future<ContatoModel> createContato({
    required String ownerId,
    required String nome,
    String? email,
    String? userId,
  }) async => ContatoModel(id: 'ct_1', ownerId: ownerId, nome: nome);
  @override
  Future<void> updateAccountBalance({
    required String contaId,
    required double newSaldo,
  }) async {}
  @override
  Future<void> executeBatchOperations(
    List<Map<String, dynamic>> operations,
  ) async {
    capturedBatches.add(
      operations.map((op) => Map<String, dynamic>.from(op)).toList(),
    );
  }

  @override
  Future<List<ContaModel>> getContas({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => [];
  @override
  Future<List<CategoriaTransacaoModel>> getCategorias({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => [];
  @override
  Future<List<ContatoModel>> getContatos({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => [];
  @override
  Future<List<CartaoCreditoModel>> getCartoes({
    required String usuarioId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => List.from(cartoes);
  @override
  Future<CartaoCreditoModel?> createCartao({
    required CartaoCreditoModel cartao,
  }) async {
    final created = cartao.copyWith(id: 'card_${cartoes.length + 1}');
    cartoes.add(created);
    return created;
  }

  @override
  Future<bool> updateCartao({required CartaoCreditoModel cartao}) async => true;
  @override
  Future<bool> deleteCartao({required String id}) async => true;
  @override
  Future<List<FaturaModel>> getFaturas({
    required String usuarioId,
    String? cartaoId,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => List.from(faturas);
  @override
  Future<FaturaModel?> createFatura({required FaturaModel fatura}) async {
    final created = fatura.copyWith(id: 'fat_${fatura.ano}_${fatura.mes}');
    faturas.add(created);
    return created;
  }
  @override
  Future<bool> updateFatura({required FaturaModel fatura}) async => true;
  @override
  Future<bool> deleteFatura({required String id}) async => true;
  @override
  Future<List<TransacaoModel>> getTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => [];
  @override
  Future<Set<String>> getActiveTransacaoIdsInMonth({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
  }) async => {};
  @override
  Future<List<TransacaoModel>> getRecurrenceSeries({
    required String recurrenceId,
  }) async => [];
  @override
  Future<List<DivisaoTransacaoModel>> getDivisoes({
    required List<String> contatoResponsavelIds,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async => [];
  @override
  Future<String> createRecorrenciaRow({
    required String tipoRecorrencia,
    required int frequencia,
    int? totalParcelas,
    int? parcelaInicio,
    DateTime? fimRecorrencia,
  }) async => 'rec_id';
  @override
  Future<void> deleteRow({
    required String tableId,
    required String rowId,
  }) async {}
  @override
  Future<void> updateRow({
    required String tableId,
    required String rowId,
    required Map<String, dynamic> data,
  }) async {}
  @override
  Stream<List<ContaModel>> watchContas({required String usuarioId}) =>
      Stream.value([]);
  @override
  Stream<List<CartaoCreditoModel>> watchCartoes({required String usuarioId}) =>
      Stream.value([]);
  @override
  Stream<List<FaturaModel>> watchFaturas({
    required String usuarioId,
    String? cartaoId,
  }) => Stream.value([]);
  @override
  Stream<List<CategoriaTransacaoModel>> watchCategorias({
    required String usuarioId,
  }) => Stream.value([]);
  @override
  Stream<List<ContatoModel>> watchContatos({required String usuarioId}) =>
      Stream.value([]);
  @override
  Stream<List<TransacaoModel>> watchTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
  }) => Stream.value([]);
}

void main() {
  late MockLoginControllerForPage mockLogin;
  late MockRepoForPage mockRepo;
  late FinancasController financasController;

  setUp(() {
    mockLogin = MockLoginControllerForPage();
    mockRepo = MockRepoForPage();
    financasController = FinancasController(mockRepo);

    GetIt.I.registerSingleton<LoginController>(mockLogin);
    GetIt.I.registerSingleton<FinancasController>(financasController);
  });

  tearDown(() {
    GetIt.I.reset();
  });

  testWidgets('Nova transação com recorrência exibe rótulo "Parcela Inicial"', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CriarEditarTransacaoPage())),
    );
    await tester.pumpAndSettle();

    // Clica no checkbox de repetição
    final checkboxFinder = find.byType(CheckboxListTile);
    expect(checkboxFinder, findsOneWidget);
    await tester.tap(checkboxFinder);
    await tester.pumpAndSettle();

    // Rótulo deve ser 'Parcela Inicial'
    expect(find.text('Parcela Inicial'), findsOneWidget);
    expect(find.text('Nº Parcelas'), findsOneWidget);
  });

  testWidgets(
    'Edição de transação com (Parcela 3/3) limpa descrição e exibe rótulo "Parcela Atual: 3"',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final t3 = TransacaoModel(
        id: 't3',
        descricao: 'Curso Flutter (Parcela 3/3)',
        valor: 200.0,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 9, 10),
        consolidada: false,
        recorrencia: TransacaoRecorrenciaModel(
          id: 'rec_orig',
          tipoRecorrencia: 'mês',
          frequencia: 1,
          totalParcelas: 3,
          parcelaInicio: 1,
        ),
        divisoes: [],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: CriarEditarTransacaoPage(editingItem: t3)),
        ),
      );
      await tester.pumpAndSettle();

      // Descrição deve ter sido limpa do sufixo
      final descField = find.widgetWithText(TextFormField, 'Curso Flutter');
      expect(descField, findsOneWidget);
      expect(find.text('Curso Flutter (Parcela 3/3)'), findsNothing);

      // Deve exibir 'Parcela Atual' com valor 3
      expect(find.text('Parcela Atual'), findsOneWidget);
      expect(
        find.text('3'),
        findsNWidgets(2),
      ); // Parcela Atual: 3, Nº Parcelas: 3
    },
  );

  testWidgets(
    'Validação impede total de parcelas menor que a parcela atual na edição',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final t3 = TransacaoModel(
        id: 't3',
        descricao: 'Smartphone (Parcela 3/3)',
        valor: 500.0,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 9, 10),
        consolidada: false,
        recorrencia: TransacaoRecorrenciaModel(
          id: 'rec_orig',
          tipoRecorrencia: 'mês',
          frequencia: 1,
          totalParcelas: 3,
          parcelaInicio: 1,
        ),
        divisoes: [],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: CriarEditarTransacaoPage(editingItem: t3)),
        ),
      );
      await tester.pumpAndSettle();

      // Localiza o campo Nº Parcelas e altera para 2 (menor que Parcela Atual: 3)
      final numParcelasField = find.widgetWithText(
        TextFormField,
        'Nº Parcelas',
      );
      await tester.enterText(numParcelasField, '2');
      await tester.pumpAndSettle();

      // Clica no botão Salvar
      final saveBtn = find.widgetWithText(ElevatedButton, 'Salvar');
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      // Deve exibir erro de validação
      expect(
        find.text('Total não pode ser menor que a parcela atual.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Inicia no modo Individual e oculta participação quando Transferência',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: CriarEditarTransacaoPage())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Participação na Transação'), findsOneWidget);
      expect(find.text('Individual'), findsOneWidget);
      expect(find.text('Dividir'), findsOneWidget);
      expect(find.text('Devedor / Credor'), findsOneWidget);
      expect(find.text('Quem pagou?'), findsNothing);
      expect(find.text('Participantes e Pesos'), findsNothing);
      expect(find.text('Ele me deve'), findsNothing);

      await tester.tap(find.text('Despesa'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transferência').last);
      await tester.pumpAndSettle();

      expect(find.text('Participação na Transação'), findsNothing);
    },
  );

  testWidgets(
    'Modo Dividir exibe Quem pagou?, garante 2 participantes e calcula valor em tempo real',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      mobx.runInAction(() {
        financasController.contatosList.addAll([
          ContatoModel(
            id: 'c_me',
            ownerId: 'user123',
            nome: 'Wladimir',
            userId: 'user123',
          ),
          ContatoModel(id: 'c_maria', ownerId: 'user123', nome: 'Maria'),
        ]);
      });

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: CriarEditarTransacaoPage())),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Valor (R\$)'),
        '100',
      );
      await tester.tap(find.text('Dividir'));
      await tester.pumpAndSettle();

      expect(find.text('Quem pagou?'), findsOneWidget);
      expect(find.text('Participantes e Pesos'), findsOneWidget);
      expect(find.text('Peso'), findsNWidgets(2));
      expect(find.text('50% • ${50.0.toCurrency()}'), findsNWidgets(2));
      expect(find.textContaining('Reembolso'), findsOneWidget);
    },
  );

  testWidgets(
    'Modo Devedor / Credor seleciona contato, alterna relação e salva corretamente',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      mobx.runInAction(() {
        financasController.contasList.add(
          ContaModel(
            id: 'acc1',
            name: 'Nubank',
            saldoAtual: 500.0,
            userId: 'user123',
          ),
        );
        financasController.contatosList.addAll([
          ContatoModel(
            id: 'c_me',
            ownerId: 'user123',
            nome: 'Wladimir',
            userId: 'user123',
          ),
          ContatoModel(id: 'c_maria', ownerId: 'user123', nome: 'Maria'),
        ]);
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<bool>(
                      builder: (_) =>
                          const Scaffold(body: CriarEditarTransacaoPage()),
                    ),
                  );
                },
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Descrição'),
        'Almoço Maria',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Valor (R\$)'),
        '80',
      );

      await tester.tap(find.text('Conta'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Nubank').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Devedor / Credor'));
      await tester.pumpAndSettle();

      expect(find.text('Ele me deve'), findsOneWidget);
      expect(find.text('Eu devo a ele'), findsOneWidget);

      await tester.tap(find.text('Eu devo a ele'));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

      await tester.tap(find.text('Ele me deve'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('vinculo_null')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Maria').last);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Salvar'));
      await tester.pumpAndSettle();

      expect(mockRepo.capturedBatches, hasLength(1));
      final createdDatas = mockRepo.capturedBatches.first
          .where((op) => op['action'] == 'create')
          .map((op) => op['data'] as Map<String, dynamic>)
          .toList();

      final mainDespesa = createdDatas.firstWhere(
        (d) => d['descricao'] == 'Almoço Maria',
      );
      expect(mainDespesa['tipo'], 'despesa');
      expect(mainDespesa['valor'], 80.0);

      final divisao = createdDatas.firstWhere(
        (d) => d['contatoResponsavel'] == 'c_maria',
      );
      expect(divisao['peso'], 1.0);

      final reembolso = createdDatas.firstWhere(
        (d) => d['descricao'] == 'Reembolso: Almoço Maria',
      );
      expect(reembolso['tipo'], 'receita');
      expect(reembolso['consolidada'], isFalse);
      expect(reembolso['devedorContato'], 'c_maria');
      expect(reembolso['valor'], 80.0);
    },
  );

  testWidgets(
    'Edição de transação com devedorContato abre no modo Devedor / Credor preenchido',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      mobx.runInAction(() {
        financasController.contatosList.addAll([
          ContatoModel(
            id: 'c_me',
            ownerId: 'user123',
            nome: 'Wladimir',
            userId: 'user123',
          ),
          ContatoModel(id: 'c_maria', ownerId: 'user123', nome: 'Maria'),
        ]);
      });

      final txComDevedor = TransacaoModel(
        id: 'tx_dev_1',
        descricao: 'Reembolso: Jantar',
        valor: 75.0,
        tipo: 'receita',
        dataCompetencia: DateTime(2026, 9, 10),
        consolidada: false,
        devedorContato: ContatoModel(
          id: 'c_maria',
          ownerId: 'user123',
          nome: 'Maria',
        ),
        divisoes: const [],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CriarEditarTransacaoPage(editingItem: txComDevedor),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('vinculo_c_maria')), findsOneWidget);
      expect(find.text('Maria'), findsOneWidget);
      expect(find.text('Ele me deve'), findsOneWidget);
      expect(find.text('Eu devo repassar'), findsOneWidget);
    },
  );

  testWidgets(
    'Edição individual ("Apenas esta") via formulário desprende parcela preservando sufixo (Parcela 2/3)',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final conta = ContaModel(
        id: 'acc1',
        name: 'Nubank',
        saldoAtual: 500.0,
        userId: 'user123',
      );
      final rec = TransacaoRecorrenciaModel(
        id: 'rec_orig',
        tipoRecorrencia: 'mês',
        frequencia: 1,
        totalParcelas: 3,
        parcelaInicio: 1,
      );
      final t2 = TransacaoModel(
        id: 't2',
        descricao: 'Curso Flutter (Parcela 2/3)',
        valor: 200.0,
        tipo: 'despesa',
        dataCompetencia: DateTime(2026, 8, 10),
        conta: conta,
        consolidada: false,
        recorrencia: rec,
        divisoes: const [],
      );

      mobx.runInAction(() {
        financasController.contasList.add(conta);
        financasController.transacoesList.add(t2);
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<bool>(
                      builder: (_) => Scaffold(
                        body: CriarEditarTransacaoPage(editingItem: t2),
                      ),
                    ),
                  );
                },
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Valor (R\$)'),
        '250',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Salvar'));
      await tester.pumpAndSettle();

      expect(find.text('Apenas esta'), findsOneWidget);
      await tester.tap(find.text('Apenas esta'));
      await tester.pumpAndSettle();

      expect(mockRepo.capturedBatches, hasLength(1));
      final updateOp = mockRepo.capturedBatches.first.firstWhere(
        (op) => op['action'] == 'update' && op['rowId'] == 't2',
      );
      final updateData = updateOp['data'] as Map<String, dynamic>;
      expect(updateData['recorrencia'], isNull);
      expect(updateData['descricao'], 'Curso Flutter (Parcela 2/3)');
      expect(updateData['valor'], 250.0);
    },
  );

  group('CriarEditarTransacaoPage - Cartão de Crédito', () {
    setUpAll(() async {
      await initializeDateFormatting('pt_BR');
    });

    final cartaoNu = CartaoCreditoModel(
      id: 'card_1',
      userId: 'user123',
      nome: 'Nubank UV',
    );

    testWidgets(
      'Alternar para Cartão de Crédito oculta Consolidada, exibe Data da Compra e recalcula fatura após o fechamento',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        FinancasController.defaultDataCompetencia = DateTime(2026, 12, 2);
        addTearDown(() => FinancasController.defaultDataCompetencia = null);

        mobx.runInAction(() {
          financasController.cartoesList.add(cartaoNu);
        });
        mockRepo.cartoes.add(cartaoNu);

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(body: CriarEditarTransacaoPage()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Consolidada:'), findsOneWidget);
        expect(find.byKey(const Key('meio_cartao_chip')), findsOneWidget);

        await tester.tap(find.byKey(const Key('meio_cartao_chip')));
        await tester.pumpAndSettle();

        expect(find.text('Consolidada:'), findsNothing);
        expect(find.textContaining('Data da Compra:'), findsOneWidget);
        expect(
          find.byKey(const Key('transacao_cartao_dropdown')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('transacao_fatura_dropdown')),
          findsOneWidget,
        );
        // Compra em 02/12/2026 (fechamento 03/12/2026) -> Fatura 12/2026
        expect(find.textContaining('Fatura 12/2026'), findsOneWidget);

        // Altera Data da Compra para 05/12/2026 (após fechamento 03/12) -> Fatura 01/2027
        await tester.tap(find.byKey(const Key('transacao_data_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('5'));
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Fatura 01/2027'), findsOneWidget);

        // Troca manual no dropdown Fatura para 02/2027
        await tester.tap(find.byKey(const Key('transacao_fatura_dropdown')));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('Fatura 02/2027').last);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Descrição'),
          'Compra Crédito Manual',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Valor (R\$)'),
          '150',
        );
        await tester.tap(find.widgetWithText(ElevatedButton, 'Salvar'));
        await tester.pumpAndSettle();

        expect(mockRepo.capturedBatches, hasLength(1));
        final createOp = mockRepo.capturedBatches.first.firstWhere(
          (op) => op['action'] == 'create',
        );
        final txData = createOp['data'] as Map<String, dynamic>;
        expect(txData['cartaoCredito'], 'card_1');
        expect(txData['fatura'], 'fat_2027_2');
        expect(txData['consolidada'], isFalse);
        expect(txData['conta'], isNull);
        expect(
          DateTime.parse(txData['dataCompra'] as String).day,
          equals(5),
        );
      },
    );

    testWidgets(
      'Argumento inicial initialCartaoCredito abre pré-configurado e aceita estorno (receita) e parcelamento',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        FinancasController.defaultDataCompetencia = DateTime(2026, 12, 2);
        addTearDown(() => FinancasController.defaultDataCompetencia = null);

        mobx.runInAction(() {
          financasController.cartoesList.add(cartaoNu);
        });
        mockRepo.cartoes.add(cartaoNu);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CriarEditarTransacaoPage(initialCartaoCredito: cartaoNu),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Consolidada:'), findsNothing);
        expect(find.textContaining('Data da Compra:'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Descrição'),
          'Notebook Gamer',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Valor (R\$)'),
          '300',
        );

        // Marca recorrência com 3 parcelas
        await tester.tap(
          find.text('Repetir esta transação (Recorrência)'),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Nº Parcelas'),
          '3',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(ElevatedButton, 'Salvar'));
        await tester.pumpAndSettle();

        expect(mockRepo.capturedBatches, hasLength(1));
        final creates = mockRepo.capturedBatches.first
            .where((op) => op['action'] == 'create')
            .toList();
        expect(creates.length, 3);
        final createDatas = creates
            .map((op) => op['data'] as Map<String, dynamic>)
            .toList();
        expect(createDatas[0]['fatura'], 'fat_2026_12');
        expect(createDatas[1]['fatura'], 'fat_2027_1');
        expect(createDatas[2]['fatura'], 'fat_2027_2');
        expect(
          createDatas.every(
            (data) =>
                data['cartaoCredito'] == 'card_1' &&
                data['consolidada'] == false,
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      'Permite criar estorno (receita) vinculado a cartão de crédito',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        FinancasController.defaultDataCompetencia = DateTime(2026, 12, 2);
        addTearDown(() => FinancasController.defaultDataCompetencia = null);

        mobx.runInAction(() {
          financasController.cartoesList.add(cartaoNu);
        });
        mockRepo.cartoes.add(cartaoNu);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CriarEditarTransacaoPage(initialCartaoCredito: cartaoNu),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Troca Tipo para Receita (estorno)
        await tester.tap(find.text('Despesa').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Receita').last);
        await tester.pumpAndSettle();

        expect(find.text('Consolidada:'), findsNothing);
        expect(find.textContaining('Data da Compra:'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Descrição'),
          'Estorno Loja',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Valor (R\$)'),
          '80',
        );
        await tester.tap(find.widgetWithText(ElevatedButton, 'Salvar'));
        await tester.pumpAndSettle();

        final createOp = mockRepo.capturedBatches.first.firstWhere(
          (op) => op['action'] == 'create',
        );
        final createData = createOp['data'] as Map<String, dynamic>;
        expect(createData['tipo'], TipoTransacao.receita.value);
        expect(createData['cartaoCredito'], 'card_1');
        expect(createData['consolidada'], isFalse);
      },
    );
  });
}
