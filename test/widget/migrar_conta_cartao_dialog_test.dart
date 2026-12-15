import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart' as mobx;
import 'package:ppvdigital/app/capacitacao/criar_editar_conta_page.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/migrar_conta_cartao_dialog.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/repositories/financas_repository.dart';

class _FakeMigracaoRepo implements FinancasRepository {
  _FakeMigracaoRepo(this.transacoes);

  final List<TransacaoModel> transacoes;
  final List<bool> getTransacoesForceLocalCalls = [];

  @override
  Future<List<TransacaoModel>> getTransacoes({
    required String usuarioId,
    required List<String> contaIds,
    List<String> cartaoIds = const [],
    DateTime? targetMonth,
    DateTime? beforeDate,
    bool forceLocal = false,
    DateTime? lastSyncedAt,
  }) async {
    getTransacoesForceLocalCalls.add(forceLocal);
    return transacoes
        .where(
          (t) =>
              contaIds.contains(t.conta?.id) ||
              contaIds.contains(t.contaDestino?.id),
        )
        .toList();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeMigracaoController implements FinancasController {
  _FakeMigracaoController({
    required List<ContaModel> contas,
    required List<TransacaoModel> transacoes,
    this.customRepository,
    this.resultadoRetorno = const MigracaoContaResultado(
      sucesso: true,
      faturasCriadas: 2,
      transacoesMigradas: 4,
    ),
  }) {
    mobx.runInAction(() {
      _contas.addAll(contas);
      _transacoes.addAll(transacoes);
    });
  }

  final FinancasRepository? customRepository;

  final mobx.ObservableList<ContaModel> _contas =
      mobx.ObservableList<ContaModel>();
  final mobx.ObservableList<TransacaoModel> _transacoes =
      mobx.ObservableList<TransacaoModel>();

  final MigracaoContaResultado resultadoRetorno;

  ContaModel? migratedContaOrigem;
  List<TransacaoModel>? migratedTransacoes;
  CartaoCreditoModel? migratedCartaoConfig;
  bool? migratedExcluirContaAntiga;
  Set<String>? migratedFaturasPassadasComoPagas;

  @override
  List<ContaModel> get contasList => _contas;

  @override
  List<TransacaoModel> get transacoesList => _transacoes;

  @override
  FinancasRepository get repository =>
      customRepository ?? _FakeMigracaoRepo(const []);

  @override
  Future<MigracaoContaResultado> migrarContaParaCartao({
    required ContaModel contaOrigem,
    required List<TransacaoModel> todasTransacoesDaConta,
    required CartaoCreditoModel cartaoConfigurado,
    bool excluirContaAntiga = true,
    Set<String> faturasPassadasComoPagas = const {},
  }) async {
    migratedContaOrigem = contaOrigem;
    migratedTransacoes = todasTransacoesDaConta;
    migratedCartaoConfig = cartaoConfigurado;
    migratedExcluirContaAntiga = excluirContaAntiga;
    migratedFaturasPassadasComoPagas = Set<String>.from(faturasPassadasComoPagas);
    return resultadoRetorno;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  final contaLegada = ContaModel(
    id: 'acc_legacy',
    name: 'Cartão Nubank Legado',
    userId: 'u1',
    saldoAtual: -450.0,
  );
  final contaCorrente = ContaModel(
    id: 'acc_corrente',
    name: 'Conta Corrente',
    userId: 'u1',
    saldoAtual: 3500.0,
  );

  final sampleTxs = [
    TransacaoModel(
      id: 'tx_1',
      descricao: 'Supermercado Nov',
      valor: 200.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(2026, 11, 15),
      conta: contaLegada,
      consolidada: true,
      divisoes: const [],
    ),
    TransacaoModel(
      id: 'tx_2',
      descricao: 'Streaming Nov',
      valor: 50.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(2026, 11, 15),
      conta: contaLegada,
      consolidada: true,
      divisoes: const [],
    ),
    TransacaoModel(
      id: 'tx_3',
      descricao: 'Mercado Dez',
      valor: 300.0,
      tipo: 'despesa',
      dataCompetencia: DateTime(2026, 12, 15),
      conta: contaLegada,
      consolidada: false,
      divisoes: const [],
    ),
    TransacaoModel(
      id: 'tx_pag',
      descricao: 'Pagamento Fatura Nov',
      valor: 250.0,
      tipo: 'transferencia',
      dataCompetencia: DateTime(2026, 11, 15),
      conta: contaCorrente,
      contaDestino: contaLegada,
      consolidada: true,
      divisoes: const [],
    ),
    TransacaoModel(
      id: 'tx_exc',
      descricao: 'Transferência Saída',
      valor: 100.0,
      tipo: 'transferencia',
      dataCompetencia: DateTime(2026, 12, 16),
      conta: contaLegada,
      contaDestino: contaCorrente,
      consolidada: true,
      divisoes: const [],
    ),
  ];

  testWidgets(
    'Botão Converter em Cartão de Crédito só aparece na edição e abre MigrarContaCartaoDialog',
    (tester) async {
      final controller = _FakeMigracaoController(
        contas: [contaLegada, contaCorrente],
        transacoes: sampleTxs,
      );

      // Nova conta -> botão oculto
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CriarEditarContaPage(controller: controller),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('conta_converter_cartao_button')),
        findsNothing,
      );

      // Edição de conta existente -> botão visível e abre diálogo
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CriarEditarContaPage(
              editingItem: contaLegada,
              controller: controller,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final btnFinder = find.byKey(const Key('conta_converter_cartao_button'));
      expect(btnFinder, findsOneWidget);

      await tester.ensureVisible(btnFinder);
      await tester.tap(btnFinder);
      await tester.pumpAndSettle();

      expect(find.byType(MigrarContaCartaoDialog), findsOneWidget);
    },
  );

  testWidgets(
    'Assistente executa as 3 etapas (Configuração, Prévia Dry-Run e Execução) preservando opções escolhidas',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      var backupShortcutCalled = false;
      final controller = _FakeMigracaoController(
        contas: [contaLegada, contaCorrente],
        transacoes: sampleTxs,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: MigrarContaCartaoDialog(
                contaOrigem: contaLegada,
                controller: controller,
                transacoesDaConta: sampleTxs,
                onBackupShortcut: () => backupShortcutCalled = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Etapa 1: nome pré-preenchido e dia 15 detectado automaticamente
      final nomeTf = tester.widget<TextFormField>(
        find.byKey(const Key('migrar_nome_field')),
      );
      expect(nomeTf.controller?.text, 'Cartão Nubank Legado');

      final vencTf = tester.widget<TextFormField>(
        find.byKey(const Key('migrar_vencimento_field')),
      );
      expect(vencTf.controller?.text, '15');

      // Alternar modo fechamento, informar limite e conta pagamento, selecionar cor
      await tester.tap(find.text(ModoFechamentoCartao.diaFixo.label));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('migrar_fechamento_field')),
        '8',
      );
      await tester.enterText(
        find.byKey(const Key('migrar_limite_field')),
        '4000,00',
      );
      await tester.tap(
        find.byKey(const Key('migrar_conta_pagamento_dropdown')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Conta Corrente').last);
      await tester.pumpAndSettle();

      final thirdColor = AppColors.customizablePastelColors[2];
      await tester.tap(find.byKey(Key('migrar_cor_${thirdColor.toHex()}')));
      await tester.pumpAndSettle();

      // Avança para Etapa 2 (Prévia Dry-Run)
      await tester.tap(find.byKey(const Key('migrar_avancar_previa_button')));
      await tester.pumpAndSettle();

      // Verifica contadores na Prévia: 2 faturas, 3 compras, 1 pagamento, 1 exceção
      expect(find.text('2'), findsAtLeastNWidgets(1));
      expect(find.text('3'), findsAtLeastNWidgets(1));
      expect(find.textContaining('exceç'), findsOneWidget);

      // Testa atalho de backup
      await tester.tap(
        find.byKey(const Key('migrar_backup_shortcut_button')),
      );
      await tester.pumpAndSettle();
      expect(backupShortcutCalled, isTrue);

      // Desmarca "Excluir conta antiga após migrar"
      final switchFinder = find.byKey(const Key('migrar_excluir_conta_switch'));
      await tester.ensureVisible(switchFinder);
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      // Avança para Etapa 3 (Execução)
      await tester.tap(find.byKey(const Key('migrar_executar_button')));
      await tester.pumpAndSettle();

      expect(controller.migratedContaOrigem?.id, 'acc_legacy');
      expect(controller.migratedExcluirContaAntiga, isFalse);
      expect(controller.migratedCartaoConfig?.nome, 'Cartão Nubank Legado');
      expect(
        controller.migratedCartaoConfig?.modoFechamento,
        ModoFechamentoCartao.diaFixo.value,
      );
      expect(controller.migratedCartaoConfig?.diaFechamento, 8);
      expect(controller.migratedCartaoConfig?.diaVencimento, 15);
      expect(controller.migratedCartaoConfig?.limite, 4000.0);
      expect(controller.migratedCartaoConfig?.contaPagamentoId, 'acc_corrente');
      expect(controller.migratedCartaoConfig?.corHex, thirdColor.toHex());

      expect(find.text('Migração concluída com sucesso!'), findsOneWidget);
      expect(find.byKey(const Key('migrar_concluir_button')), findsOneWidget);
    },
  );

  testWidgets(
    'MigrarContaCartaoDialog renderiza sem overflow em viewport mobile 360x720',
    (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final controller = _FakeMigracaoController(
        contas: [contaLegada, contaCorrente],
        transacoes: sampleTxs,
      );

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(360, 720)),
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: MigrarContaCartaoDialog(
                  contaOrigem: contaLegada,
                  controller: controller,
                  transacoesDaConta: sampleTxs,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('migrar_avancar_previa_button')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Exibe estado de erro amigável e botão Voltar quando migrarContaParaCartao falha',
    (tester) async {
      final controller = _FakeMigracaoController(
        contas: [contaLegada, contaCorrente],
        transacoes: sampleTxs,
        resultadoRetorno: const MigracaoContaResultado(
          sucesso: false,
          erro: 'Falha simulada no servidor',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: MigrarContaCartaoDialog(
                contaOrigem: contaLegada,
                controller: controller,
                transacoesDaConta: sampleTxs,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('migrar_avancar_previa_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('migrar_executar_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Não foi possível concluir a migração'),
        findsOneWidget,
      );
      expect(find.text('Falha simulada no servidor'), findsOneWidget);
      expect(find.text('Voltar'), findsOneWidget);
    },
  );

  testWidgets(
    'Etapa de prévia pergunta por fatura passada se deseja migrar como paga e repassa seleção',
    (tester) async {
      final txsPassadasEFutura = [
        TransacaoModel(
          id: 'tx_past_1',
          descricao: 'Mercado Outubro 2024',
          valor: 300.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2024, 10, 15),
          conta: contaLegada,
          consolidada: true,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx_past_2',
          descricao: 'Mercado Novembro 2024',
          valor: 150.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2024, 11, 15),
          conta: contaLegada,
          consolidada: true,
          divisoes: const [],
        ),
        TransacaoModel(
          id: 'tx_fut_1',
          descricao: 'Reserva Futura 2029',
          valor: 500.0,
          tipo: 'despesa',
          dataCompetencia: DateTime(2029, 12, 15),
          conta: contaLegada,
          consolidada: false,
          divisoes: const [],
        ),
      ];

      final controller = _FakeMigracaoController(
        contas: [contaLegada, contaCorrente],
        transacoes: txsPassadasEFutura,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: MigrarContaCartaoDialog(
                contaOrigem: contaLegada,
                controller: controller,
                transacoesDaConta: txsPassadasEFutura,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('migrar_avancar_previa_button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('migrar_fatura_paga_2024-10')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('migrar_fatura_paga_2024-11')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('migrar_fatura_paga_2029-12')),
        findsNothing,
      );

      // Marca individualmente 2024-10
      await tester.ensureVisible(
        find.byKey(const Key('migrar_fatura_paga_2024-10')),
      );
      await tester.tap(find.byKey(const Key('migrar_fatura_paga_2024-10')));
      await tester.pumpAndSettle();

      // Badge da fatura marcada deve refletir 'Paga'
      expect(find.text('Paga'), findsOneWidget);

      // Botão para marcar todas as faturas passadas de uma vez
      await tester.ensureVisible(
        find.byKey(const Key('migrar_marcar_todas_passadas_button')),
      );
      await tester.tap(
        find.byKey(const Key('migrar_marcar_todas_passadas_button')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('migrar_executar_button')));
      await tester.pumpAndSettle();

      expect(
        controller.migratedFaturasPassadasComoPagas,
        equals({'2024-10', '2024-11'}),
      );
    },
  );

  testWidgets(
    'Busca transações futuras com forceLocal false quando transacoesDaConta não é informado',
    (tester) async {
      final txFuturaRemota = TransacaoModel(
        id: 'tx_fut_remote',
        descricao: 'Parcela Futura 2029',
        valor: 890.0,
        tipo: 'despesa',
        dataCompetencia: DateTime(2029, 12, 15),
        conta: contaLegada,
        consolidada: false,
        divisoes: const [],
      );
      final fakeRepo = _FakeMigracaoRepo([txFuturaRemota]);
      final controller = _FakeMigracaoController(
        contas: [contaLegada, contaCorrente],
        transacoes: const [],
        customRepository: fakeRepo,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: MigrarContaCartaoDialog(
                contaOrigem: contaLegada,
                controller: controller,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(fakeRepo.getTransacoesForceLocalCalls, contains(false));

      await tester.tap(find.byKey(const Key('migrar_avancar_previa_button')));
      await tester.pumpAndSettle();

      expect(find.text('12/2029 • 1 item(ns)'), findsOneWidget);
      expect(find.textContaining('890,00'), findsWidgets);
    },
  );
}
