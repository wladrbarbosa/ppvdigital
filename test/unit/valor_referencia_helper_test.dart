import 'package:flutter_test/flutter_test.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/valor_referencia_helper.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/categorias_tarefas_habitos_model.dart';
import 'package:ppvdigital/models/tarefas_habitos_model.dart';
import 'package:ppvdigital/models/tarefas_habitos_qtd_model.dart';

TarefaHabitoQtdModel _makeQtd({
  required String id,
  required num valor,
  CategoriasTarefasHabitosModel? categoria,
}) {
  return TarefaHabitoQtdModel(
    id: id,
    metaVezes: 1,
    usuario: 'user1',
    categoriasTarefasHabitos: categoria,
    valor: valor,
    reiniciaEmQtd: 1,
    reiniciaEmTipo: 'dias',
    vezesPraticado: 0,
    createdAt: DateTime(2026),
  );
}

TarefaHabitoModel _makeItem({
  required String id,
  required String nome,
  required String tipo,
  bool concluida = false,
  bool arquivado = false,
  required List<TarefaHabitoQtdModel> metas,
}) {
  return TarefaHabitoModel(
    id: id,
    nome: nome,
    tipo: tipo,
    usuario: 'user1',
    concluida: concluida,
    arquivado: arquivado,
    agendamento: null,
    tarefasHabitosQtd: metas,
  );
}

void main() {
  group('ValorReferenciaHelper.parseValorAtual', () {
    test('returns null for null, blank or invalid expressions', () {
      expect(ValorReferenciaHelper.parseValorAtual(null), isNull);
      expect(ValorReferenciaHelper.parseValorAtual(''), isNull);
      expect(ValorReferenciaHelper.parseValorAtual('   '), isNull);
      expect(ValorReferenciaHelper.parseValorAtual('abc'), isNull);
      expect(ValorReferenciaHelper.parseValorAtual('1 / 0'), isNull);
    });

    test('parses integers, pt-BR comma decimals, dot decimals and math expressions', () {
      expect(ValorReferenciaHelper.parseValorAtual('5'), 5.0);
      expect(ValorReferenciaHelper.parseValorAtual('1,5'), 1.5);
      expect(ValorReferenciaHelper.parseValorAtual('1.5'), 1.5);
      expect(ValorReferenciaHelper.parseValorAtual('2 + 3'), 5.0);
      expect(ValorReferenciaHelper.parseValorAtual('10,5 * 2'), 21.0);
      expect(ValorReferenciaHelper.parseValorAtual('-7,5'), 7.5);
      expect(ValorReferenciaHelper.parseValorAtual('1.000,5'), 1000.5);
    });
  });

  group('ValorReferenciaHelper formatting', () {
    test('formatValorParaCampo omits thousands dot separator and preserves decimals', () {
      expect(ValorReferenciaHelper.formatValorParaCampo(0), '0');
      expect(ValorReferenciaHelper.formatValorParaCampo(5), '5');
      expect(ValorReferenciaHelper.formatValorParaCampo(-5), '5');
      expect(ValorReferenciaHelper.formatValorParaCampo(1000), '1000');
      expect(ValorReferenciaHelper.formatValorParaCampo(1.5), '1,5');
      expect(ValorReferenciaHelper.formatValorParaCampo(-2.25), '2,25');
      expect(ValorReferenciaHelper.formatValorParaCampo(0.125), '0,125');
      expect(ValorReferenciaHelper.formatValorParaCampo(1234.50), '1234,5');

      // Round-trip safety with parseValorAtual
      expect(
        ValorReferenciaHelper.parseValorAtual(
          ValorReferenciaHelper.formatValorParaCampo(1000),
        ),
        1000.0,
      );
      expect(
        ValorReferenciaHelper.parseValorAtual(
          ValorReferenciaHelper.formatValorParaCampo(1234.5),
        ),
        1234.5,
      );
    });

    test('formatValorDisplay formats integers and decimals in pt-BR', () {
      expect(ValorReferenciaHelper.formatValorDisplay(0), '0');
      expect(ValorReferenciaHelper.formatValorDisplay(5), '5');
      expect(ValorReferenciaHelper.formatValorDisplay(-5), '5');
      expect(ValorReferenciaHelper.formatValorDisplay(1000), '1.000');
      expect(ValorReferenciaHelper.formatValorDisplay(1.5), '1,5');
      expect(ValorReferenciaHelper.formatValorDisplay(2.25), '2,25');
      expect(ValorReferenciaHelper.formatValorDisplay(0.125), '0,125');
      expect(ValorReferenciaHelper.formatValorDisplay(1234.5), '1.234,5');
    });
  });

  group('ValorReferenciaHelper.normalizeSearchText & isSameNumericValue', () {
    test('normalizes uppercase and Portuguese diacritics', () {
      expect(
        ValorReferenciaHelper.normalizeSearchText('  Exercício Físico & Saúde! '),
        'exercicio fisico & saude!',
      );
      expect(
        ValorReferenciaHelper.normalizeSearchText('ÀÁÂÃÄ ÉÈÊË ÍÌÎÏ ÓÒÔÕÖ ÚÙÛÜ ÇÑ'),
        'aaaaa eeee iiii ooooo uuuu cn',
      );
    });

    test('compares absolute values with epsilon tolerance', () {
      expect(ValorReferenciaHelper.isSameNumericValue(5, 5.0), isTrue);
      expect(ValorReferenciaHelper.isSameNumericValue(-5, 5), isTrue);
      expect(ValorReferenciaHelper.isSameNumericValue(1.5, 1.5000001), isTrue);
      expect(ValorReferenciaHelper.isSameNumericValue(1.5, 1.6), isFalse);
    });
  });

  group('ValorReferenciaHelper.resolveStatus', () {
    test('differentiates ativo, concluido and arquivado with arquivado priority', () {
      final activeHabit = _makeItem(
        id: 'h1',
        nome: 'Ler',
        tipo: 'habito',
        concluida: true, // habits do not use concluida
        metas: [_makeQtd(id: 'q1', valor: 2)],
      );
      final activeTask = _makeItem(
        id: 't1',
        nome: 'Pagar conta',
        tipo: 'tarefa',
        metas: [_makeQtd(id: 'q2', valor: 3)],
      );
      final completedTask = _makeItem(
        id: 't2',
        nome: 'Enviar relatório',
        tipo: 'tarefa',
        concluida: true,
        metas: [_makeQtd(id: 'q3', valor: 4)],
      );
      final archivedHabit = _makeItem(
        id: 'h2',
        nome: 'Meditar',
        tipo: 'habito',
        arquivado: true,
        metas: [_makeQtd(id: 'q4', valor: 5)],
      );
      final archivedCompletedTask = _makeItem(
        id: 't3',
        nome: 'Tarefa antiga',
        tipo: 'tarefa',
        concluida: true,
        arquivado: true,
        metas: [_makeQtd(id: 'q5', valor: 6)],
      );

      expect(ValorReferenciaHelper.resolveStatus(activeHabit), ValorReferenciaStatus.ativo);
      expect(ValorReferenciaHelper.resolveStatus(activeTask), ValorReferenciaStatus.ativo);
      expect(ValorReferenciaHelper.resolveStatus(completedTask), ValorReferenciaStatus.concluido);
      expect(ValorReferenciaHelper.resolveStatus(archivedHabit), ValorReferenciaStatus.arquivado);
      expect(
        ValorReferenciaHelper.resolveStatus(archivedCompletedTask),
        ValorReferenciaStatus.arquivado,
      );
    });
  });

  group('ValorReferenciaHelper.buildEntries', () {
    final catSaude = CategoriasTarefasHabitosModel(
      id: 'c1',
      nome: 'Saúde Física',
      cor: AppColors.primaryLight,
      icone: 'fitness_center',
      usuario: 'user1',
    );
    final catTrabalho = CategoriasTarefasHabitosModel(
      id: 'c2',
      nome: 'Trabalho',
      cor: AppColors.secondaryLight,
      icone: 'work',
      usuario: 'user1',
    );

    final sampleItems = [
      _makeItem(
        id: 'h1',
        nome: 'Academia',
        tipo: 'habito',
        metas: [
          _makeQtd(id: 'q1', valor: 10, categoria: catSaude),
          _makeQtd(id: 'q2', valor: 2.5, categoria: catTrabalho),
        ],
      ),
      _makeItem(
        id: 'h_neg',
        nome: 'Evitar açúcar',
        tipo: 'habito',
        metas: [_makeQtd(id: 'q3', valor: -5, categoria: catSaude)],
      ),
      _makeItem(
        id: 't1',
        nome: 'Revisar PR',
        tipo: 'tarefa',
        concluida: true,
        metas: [_makeQtd(id: 'q4', valor: 5, categoria: catTrabalho)],
      ),
      _makeItem(
        id: 't2',
        nome: 'Beber água',
        tipo: 'tarefa',
        arquivado: true,
        metas: [_makeQtd(id: 'q5', valor: 1.5)],
      ),
      _makeItem(
        id: 'h_empty',
        nome: 'Sem metas',
        tipo: 'habito',
        metas: [],
      ),
    ];

    test('sorts entries ascending by absolute value and tie-breaks alphabetically', () {
      final entries = ValorReferenciaHelper.buildEntries(items: sampleItems);

      expect(entries.length, 5);
      expect(entries.map((e) => e.valorAbsoluto).toList(), [1.5, 2.5, 5.0, 5.0, 10.0]);
      // At value 5.0: 'Evitar açúcar' comes before 'Revisar PR'
      expect(entries[2].nome, 'Evitar açúcar');
      expect(entries[2].isHabitoNegativo, isTrue);
      expect(entries[2].valorOriginal, -5.0);
      expect(entries[3].nome, 'Revisar PR');
      expect(entries[3].status, ValorReferenciaStatus.concluido);
      // Multiple metas metadata
      final meta1 = entries.firstWhere((e) => e.metaId == 'q1');
      final meta2 = entries.firstWhere((e) => e.metaId == 'q2');
      expect(meta1.metaIndex, 0);
      expect(meta1.totalMetas, 2);
      expect(meta1.hasMultipleMetas, isTrue);
      expect(meta2.metaIndex, 1);
      expect(meta2.totalMetas, 2);
    });

    test('highlights all entries matching referenceValue and marks editing item', () {
      final entries = ValorReferenciaHelper.buildEntries(
        items: sampleItems,
        referenceValue: 5.0,
        editingItemId: 't1',
        editingMetaId: 'q4',
      );

      final sameValNames = entries.where((e) => e.isSameValue).map((e) => e.nome).toList();
      expect(sameValNames, ['Evitar açúcar', 'Revisar PR']);
      expect(entries.where((e) => e.isEditingItem).map((e) => e.metaId).toList(), ['q4']);
      expect(entries.firstWhere((e) => e.metaId == 'q4').isTarefa, isTrue);
      expect(entries.firstWhere((e) => e.metaId == 'q3').isHabito, isTrue);
    });

    test('marks all metas of editingItemId when editingMetaId is null', () {
      final entries = ValorReferenciaHelper.buildEntries(
        items: sampleItems,
        editingItemId: 'h1',
      );
      expect(
        entries.where((e) => e.isEditingItem).map((e) => e.metaId).toList(),
        ['q2', 'q1'],
      );
    });

    test('filters by tipoFiltro and accent-insensitive multi-token search', () {
      final onlyHabits = ValorReferenciaHelper.buildEntries(
        items: sampleItems,
        tipoFiltro: ValorReferenciaTipoFiltro.habito,
      );
      expect(onlyHabits.every((e) => e.isHabito), isTrue);
      expect(onlyHabits.length, 3);

      final onlyTasks = ValorReferenciaHelper.buildEntries(
        items: sampleItems,
        tipoFiltro: ValorReferenciaTipoFiltro.tarefa,
      );
      expect(onlyTasks.every((e) => e.isTarefa), isTrue);
      expect(onlyTasks.length, 2);

      // Search by category without accent + name token
      final byCategory = ValorReferenciaHelper.buildEntries(
        items: sampleItems,
        query: 'saude acucar',
      );
      expect(byCategory.length, 1);
      expect(byCategory.first.itemId, 'h_neg');

      // Search by status
      final byStatus = ValorReferenciaHelper.buildEntries(
        items: sampleItems,
        query: 'arquivado agua',
      );
      expect(byStatus.length, 1);
      expect(byStatus.first.itemId, 't2');

      // Search by value
      final byValue = ValorReferenciaHelper.buildEntries(
        items: sampleItems,
        query: '2,5',
      );
      expect(byValue.length, 1);
      expect(byValue.first.metaId, 'q2');
    });

    test('sets isSameValue to false when referenceValue is null', () {
      final entries = ValorReferenciaHelper.buildEntries(items: sampleItems);
      expect(entries.any((e) => e.isSameValue), isFalse);
    });

    test('tie-breaks equal value and name by metaIndex then itemId', () {
      final tieItems = [
        _makeItem(
          id: 'b_item',
          nome: 'Mesmo Nome',
          tipo: 'habito',
          metas: [_makeQtd(id: 'qb', valor: 3)],
        ),
        _makeItem(
          id: 'a_item',
          nome: 'Mesmo Nome',
          tipo: 'habito',
          metas: [
            _makeQtd(id: 'qa_0', valor: 3),
            _makeQtd(id: 'qa_1', valor: 3),
          ],
        ),
      ];

      final entries = ValorReferenciaHelper.buildEntries(items: tieItems);
      expect(entries.map((e) => e.metaId).toList(), ['qa_0', 'qb', 'qa_1']);
    });

    test('filters only active items (excluding completed and archived) and composes with tipoFiltro', () {
      final itemsWithActiveTask = [
        ...sampleItems,
        _makeItem(
          id: 't_active',
          nome: 'Tarefa Pendente',
          tipo: 'tarefa',
          metas: [_makeQtd(id: 'q_t_act', valor: 3)],
        ),
      ];

      final allActive = ValorReferenciaHelper.buildEntries(
        items: itemsWithActiveTask,
        onlyActive: true,
      );
      expect(
        allActive.every((e) => e.status == ValorReferenciaStatus.ativo),
        isTrue,
      );
      expect(
        allActive.map((e) => e.itemId).toSet(),
        {'h1', 'h_neg', 't_active'},
      );

      final activeHabits = ValorReferenciaHelper.buildEntries(
        items: itemsWithActiveTask,
        tipoFiltro: ValorReferenciaTipoFiltro.habito,
        onlyActive: true,
      );
      expect(activeHabits.map((e) => e.itemId).toSet(), {'h1', 'h_neg'});

      final activeTasks = ValorReferenciaHelper.buildEntries(
        items: itemsWithActiveTask,
        tipoFiltro: ValorReferenciaTipoFiltro.tarefa,
        onlyActive: true,
      );
      expect(activeTasks.map((e) => e.itemId).toList(), ['t_active']);
    });
  });
}
