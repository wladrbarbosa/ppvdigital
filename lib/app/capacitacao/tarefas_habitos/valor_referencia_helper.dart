import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/models/tarefas_habitos_model.dart';
import 'package:ppvdigital/util.dart';

/// Status do item exibido no seletor de valor de referência.
enum ValorReferenciaStatus {
  ativo('Ativo'),
  concluido('Concluída'),
  arquivado('Arquivado');

  ValorReferenciaStatus(this.label);

  /// Rótulo amigável exibido na interface.
  final String label;
}

/// Filtro rápido por tipo de item no seletor de valor de referência.
enum ValorReferenciaTipoFiltro {
  todos('Todos'),
  habito('Hábitos'),
  tarefa('Tarefas');

  ValorReferenciaTipoFiltro(this.label);

  /// Rótulo exibido no chip de filtro.
  final String label;
}

/// Representa uma meta de hábito ou tarefa disponível como referência de valor.
class ValorReferenciaEntry {
  const ValorReferenciaEntry({
    required this.itemId,
    required this.metaId,
    required this.nome,
    required this.tipo,
    required this.isHabitoNegativo,
    required this.valorAbsoluto,
    required this.valorOriginal,
    required this.categoriaNome,
    required this.categoriaCor,
    required this.categoriaIcone,
    required this.status,
    required this.metaIndex,
    required this.totalMetas,
    required this.isSameValue,
    required this.isEditingItem,
  });

  final String itemId;
  final String metaId;
  final String nome;
  final String tipo;
  final bool isHabitoNegativo;
  final double valorAbsoluto;
  final double valorOriginal;
  final String? categoriaNome;
  final Color? categoriaCor;
  final String? categoriaIcone;
  final ValorReferenciaStatus status;
  final int metaIndex;
  final int totalMetas;
  final bool isSameValue;
  final bool isEditingItem;

  bool get isHabito => tipo == 'habito';
  bool get isTarefa => tipo == 'tarefa';
  bool get hasMultipleMetas => totalMetas > 1;
}

/// Regras puras para parsing, formatação, busca, filtragem e ordenação
/// do seletor de valor de referência de hábitos e tarefas.
abstract final class ValorReferenciaHelper {
  static const double valueComparisonEpsilon = 1e-6;

  static const Map<String, String> _diacriticReplacements = <String, String>{
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
    'ñ': 'n',
  };

  /// Interpreta o valor digitado no campo (suportando vírgula pt-BR, ponto e expressões)
  /// retornando o valor numérico absoluto, ou `null` se vazio/inválido.
  static double? parseValorAtual(String? rawText) {
    if (rawText == null) return null;
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) return null;

    final parsed = evaluateMathExpression(trimmed);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      return null;
    }
    return parsed.abs();
  }

  /// Formata o valor absoluto para preenchimento seguro do campo editável,
  /// omitindo separador de milhar para evitar ambiguidade em [evaluateMathExpression].
  static String formatValorParaCampo(num valor) {
    final double absVal = valor.abs().toDouble();
    if (absVal == absVal.truncateToDouble()) {
      return absVal.toInt().toString();
    }
    final String raw = absVal.toString();
    if (!raw.contains('.')) {
      return raw;
    }
    final trimmed = raw.replaceFirst(RegExp(r'\.?0+$'), '');
    return trimmed.replaceAll('.', ',');
  }

  /// Formata o valor absoluto para exibição legível no padrão pt-BR.
  static String formatValorDisplay(num valor) {
    final double absVal = valor.abs().toDouble();
    if (absVal == absVal.truncateToDouble()) {
      return absVal.toInt().toPtBr(compactIfInteger: true);
    }
    final formatter = NumberFormat.decimalPattern('pt_BR')
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = 6;
    return formatter.format(absVal);
  }

  /// Normaliza textos removendo acentos e convertendo para minúsculas.
  static String normalizeSearchText(String input) {
    final lower = input.trim().toLowerCase();
    if (lower.isEmpty) return '';

    final buffer = StringBuffer();
    for (int i = 0; i < lower.length; i++) {
      final ch = lower[i];
      buffer.write(_diacriticReplacements[ch] ?? ch);
    }
    return buffer.toString();
  }

  /// Compara dois valores numéricos pelo valor absoluto com tolerância de ponto flutuante.
  static bool isSameNumericValue(num a, num b) {
    return (a.abs().toDouble() - b.abs().toDouble()).abs() <
        valueComparisonEpsilon;
  }

  /// Determina o status visual do item (`Ativo`, `Concluída` ou `Arquivado`).
  static ValorReferenciaStatus resolveStatus(TarefaHabitoModel item) {
    if (item.arquivado) {
      return ValorReferenciaStatus.arquivado;
    }
    if (item.tipo == 'tarefa' && item.concluida) {
      return ValorReferenciaStatus.concluido;
    }
    return ValorReferenciaStatus.ativo;
  }

  /// Constrói a lista filtrada, destacada e ordenada de forma crescente pelo valor absoluto.
  static List<ValorReferenciaEntry> buildEntries({
    required List<TarefaHabitoModel> items,
    double? referenceValue,
    String query = '',
    ValorReferenciaTipoFiltro tipoFiltro = ValorReferenciaTipoFiltro.todos,
    bool onlyActive = false,
    String? editingItemId,
    String? editingMetaId,
  }) {
    final List<String> tokens = normalizeSearchText(
      query,
    ).split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList(growable: false);

    final List<ValorReferenciaEntry> entries = [];

    for (final item in items) {
      if (tipoFiltro == ValorReferenciaTipoFiltro.habito &&
          item.tipo != 'habito') {
        continue;
      }
      if (tipoFiltro == ValorReferenciaTipoFiltro.tarefa &&
          item.tipo != 'tarefa') {
        continue;
      }
      if (item.tarefasHabitosQtd.isEmpty) {
        continue;
      }

      final ValorReferenciaStatus status = resolveStatus(item);
      if (onlyActive && status != ValorReferenciaStatus.ativo) {
        continue;
      }
      final int totalMetas = item.tarefasHabitosQtd.length;

      for (int idx = 0; idx < totalMetas; idx++) {
        final qtd = item.tarefasHabitosQtd[idx];
        final double valorOrig = qtd.valor.toDouble();
        final double valorAbs = valorOrig.abs();
        final bool isNegativo = item.tipo == 'habito' && valorOrig < 0;
        final categoria = qtd.categoriasTarefasHabitos;

        if (tokens.isNotEmpty) {
          final String haystack = normalizeSearchText(
            <String>[
              item.nome,
              categoria?.nome ?? '',
              if (item.tipo == 'habito') 'habito hábito' else 'tarefa',
              if (isNegativo) 'negativo',
              status.label,
              formatValorDisplay(valorAbs),
              formatValorParaCampo(valorAbs),
            ].join(' '),
          );

          final bool allMatch = tokens.every(haystack.contains);
          if (!allMatch) {
            continue;
          }
        }

        final bool isSameValue =
            referenceValue != null && isSameNumericValue(valorAbs, referenceValue);
        final bool isEditingItem =
            editingItemId != null &&
            item.id == editingItemId &&
            (editingMetaId == null || qtd.id == editingMetaId);

        entries.add(
          ValorReferenciaEntry(
            itemId: item.id,
            metaId: qtd.id,
            nome: item.nome,
            tipo: item.tipo,
            isHabitoNegativo: isNegativo,
            valorAbsoluto: valorAbs,
            valorOriginal: valorOrig,
            categoriaNome: categoria?.nome,
            categoriaCor: categoria?.cor,
            categoriaIcone: categoria?.icone,
            status: status,
            metaIndex: idx,
            totalMetas: totalMetas,
            isSameValue: isSameValue,
            isEditingItem: isEditingItem,
          ),
        );
      }
    }

    entries.sort((a, b) {
      final int cmpVal = a.valorAbsoluto.compareTo(b.valorAbsoluto);
      if (cmpVal != 0) return cmpVal;

      final int cmpNome = normalizeSearchText(
        a.nome,
      ).compareTo(normalizeSearchText(b.nome));
      if (cmpNome != 0) return cmpNome;

      final int cmpMeta = a.metaIndex.compareTo(b.metaIndex);
      if (cmpMeta != 0) return cmpMeta;

      return a.itemId.compareTo(b.itemId);
    });

    return entries;
  }
}
