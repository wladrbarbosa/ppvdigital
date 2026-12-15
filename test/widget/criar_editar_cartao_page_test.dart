import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart' as mobx;
import 'package:ppvdigital/app/capacitacao/criar_editar_cartao_page.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/conta_model.dart';
import 'package:ppvdigital/models/enums.dart';

class _RecordingCartaoController implements FinancasController {
  _RecordingCartaoController({List<ContaModel>? contas}) {
    mobx.runInAction(() {
      if (contas != null) {
        _contas.addAll(contas);
      }
    });
  }

  final mobx.ObservableList<ContaModel> _contas =
      mobx.ObservableList<ContaModel>();
  final mobx.ObservableList<CartaoCreditoModel> _cartoes =
      mobx.ObservableList<CartaoCreditoModel>();

  String? createdNome;
  String? createdModo;
  int? createdDiaFechamento;
  int? createdDiaVencimento;
  double? createdLimite;
  String? createdContaPagamentoId;
  String? createdCorHex;
  CartaoCreditoModel? updatedCartao;
  String? deletedCartaoId;

  @override
  List<ContaModel> get contasList => _contas;

  @override
  List<CartaoCreditoModel> get cartoesList => _cartoes;

  @override
  Future<CartaoCreditoModel?> createCartao({
    required String nome,
    required String modoFechamento,
    required int diaFechamento,
    required int diaVencimento,
    double? limite,
    String? contaPagamentoId,
    String? corHex,
    bool arquivado = false,
  }) async {
    createdNome = nome;
    createdModo = modoFechamento;
    createdDiaFechamento = diaFechamento;
    createdDiaVencimento = diaVencimento;
    createdLimite = limite;
    createdContaPagamentoId = contaPagamentoId;
    createdCorHex = corHex;
    final created = CartaoCreditoModel(
      id: 'card-created-1',
      userId: 'user-1',
      nome: nome,
      modoFechamento: modoFechamento,
      diaFechamento: diaFechamento,
      diaVencimento: diaVencimento,
      limite: limite,
      contaPagamentoId: contaPagamentoId,
      corHex: corHex,
      arquivado: arquivado,
    );
    mobx.runInAction(() => _cartoes.add(created));
    return created;
  }

  @override
  Future<bool> updateCartao(CartaoCreditoModel cartao) async {
    updatedCartao = cartao;
    return true;
  }

  @override
  Future<bool> deleteCartao(String id) async {
    deletedCartaoId = id;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final contaNu = ContaModel(
    id: 'acc-1',
    name: 'Nubank',
    userId: 'user-1',
    saldoAtual: 1500.0,
  );

  Widget wrapDialog(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: child,
          ),
        ),
      ),
    );
  }

  testWidgets(
    'Criação de cartão: alterna modo fechamento, atualiza prévia em tempo real, seleciona cor, limite e conta padrão',
    (tester) async {
      final controller = _RecordingCartaoController(contas: [contaNu]);

      await tester.pumpWidget(
        wrapDialog(
          CriarEditarCartaoPage(
            controller: controller,
            referenceDate: DateTime(2026, 12),
          ),
        ),
      );

      expect(find.text('Novo Cartão de Crédito'), findsOneWidget);

      // Valores iniciais: diaVencimento 10, diasAntes 7 -> fechamento 03/12/2026
      expect(find.textContaining('03/12/2026'), findsOneWidget);
      expect(find.textContaining('10/12/2026'), findsOneWidget);

      // Nome do cartão
      await tester.enterText(
        find.byKey(const Key('cartao_nome_field')),
        'Nubank UV',
      );

      // Alternar para Dia fixo do mês e informar dia 25 -> fechamento em 25/11/2026
      await tester.tap(find.text('Dia fixo do mês'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('cartao_fechamento_field')),
        '25',
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('25/11/2026'), findsOneWidget);

      // Preencher limite
      await tester.enterText(
        find.byKey(const Key('cartao_limite_field')),
        '5000,00',
      );

      // Selecionar conta de pagamento padrão
      await tester.ensureVisible(
        find.byKey(const Key('cartao_conta_pagamento_dropdown')),
      );
      await tester.tap(
        find.byKey(const Key('cartao_conta_pagamento_dropdown')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nubank').last);
      await tester.pumpAndSettle();

      // Selecionar segunda cor da cartela customizablePastelColors
      final secondColor = AppColors.customizablePastelColors[1];
      final colorFinder = find.byKey(Key('cartao_cor_${secondColor.toHex()}'));
      await tester.ensureVisible(colorFinder);
      await tester.tap(colorFinder);
      await tester.pumpAndSettle();

      // Salvar
      await tester.ensureVisible(find.byKey(const Key('cartao_salvar_button')));
      await tester.tap(find.byKey(const Key('cartao_salvar_button')));
      await tester.pumpAndSettle();

      expect(controller.createdNome, 'Nubank UV');
      expect(controller.createdModo, ModoFechamentoCartao.diaFixo.value);
      expect(controller.createdDiaFechamento, 25);
      expect(controller.createdDiaVencimento, 10);
      expect(controller.createdLimite, 5000.0);
      expect(controller.createdContaPagamentoId, 'acc-1');
      expect(controller.createdCorHex, secondColor.toHex());
    },
  );

  testWidgets(
    'Edição, arquivamento e exclusão de cartão existente chamam updateCartao e deleteCartao',
    (tester) async {
      final controller = _RecordingCartaoController(contas: [contaNu]);
      final existing = CartaoCreditoModel(
        id: 'card-1',
        userId: 'user-1',
        nome: 'Inter Gold',
        modoFechamento: ModoFechamentoCartao.diasAntes.value,
        diaFechamento: 5,
        diaVencimento: 15,
        limite: 3000.0,
        contaPagamentoId: 'acc-1',
        corHex: AppColors.customizablePastelColors.first.toHex(),
      );

      await tester.pumpWidget(
        wrapDialog(
          CriarEditarCartaoPage(
            editingItem: existing,
            controller: controller,
            referenceDate: DateTime(2026, 12),
          ),
        ),
      );

      expect(find.text('Editar Cartão de Crédito'), findsOneWidget);

      // Alternar switch arquivado e alterar nome
      await tester.enterText(
        find.byKey(const Key('cartao_nome_field')),
        'Inter Black',
      );
      final switchFinder = find.byKey(const Key('cartao_arquivado_switch'));
      await tester.ensureVisible(switchFinder);
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('cartao_salvar_button')));
      await tester.tap(find.byKey(const Key('cartao_salvar_button')));
      await tester.pumpAndSettle();

      expect(controller.updatedCartao, isNotNull);
      expect(controller.updatedCartao!.nome, 'Inter Black');
      expect(controller.updatedCartao!.arquivado, isTrue);

      // Limpar SnackBar do salvamento anterior e re-abrir edição para testar exclusão
      ScaffoldMessenger.of(
        tester.element(find.byType(Scaffold)),
      ).clearSnackBars();
      await tester.pumpWidget(
        wrapDialog(
          CriarEditarCartaoPage(
            key: const ValueKey('reopened_cartao_edit'),
            editingItem: existing,
            controller: controller,
            referenceDate: DateTime(2026, 12),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final deleteBtn = find.byKey(const Key('cartao_excluir_button'));
      await tester.ensureVisible(deleteBtn);
      await tester.pumpAndSettle();
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();

      expect(find.text('Excluir cartão'), findsOneWidget);
      await tester.tap(find.byKey(const Key('cartao_confirmar_exclusao_button')));
      await tester.pumpAndSettle();

      expect(controller.deletedCartaoId, 'card-1');
    },
  );
}
