import 'package:intl/intl.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/file_saver.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/util.dart';

class TransactionExportService {
  static String _formatCardMeta(TransacaoModel t) {
    final parts = <String>[];
    final cardName = t.cartaoCredito?.nome.trim() ?? '';
    if (cardName.isNotEmpty) {
      parts.add(cardName);
    }
    if (t.fatura != null) {
      parts.add('Fatura ${t.fatura!.competenciaKey}');
    }
    if (t.dataCompra != null) {
      parts.add('Compra ${DateFormat('dd/MM/yyyy').format(t.dataCompra!)}');
    }
    if (parts.isEmpty) return '';
    return '[${parts.join(' • ')}]';
  }

  /// Gera um texto amigável formatado para WhatsApp.
  static String formatWhatsApp({
    required List<TransacaoModel> transactions,
    required bool groupByDateWithBalance,
    Map<String, double>? saldosDiarios,
    required DateTime currentMonth,
    String? filterSummary,
  }) {
    final buffer = StringBuffer();
    final monthName = DateFormat("MMMM 'de' yyyy", 'pt_BR').format(currentMonth);
    final capitalizedMonth = monthName[0].toUpperCase() + monthName.substring(1);

    buffer.writeln('📊 *Relatório de Transações - $capitalizedMonth*');
    if (filterSummary != null && filterSummary.trim().isNotEmpty) {
      buffer.writeln('Filtros: ${filterSummary.trim()}');
    }
    buffer.writeln('────────────────────────────');

    if (transactions.isEmpty) {
      buffer.writeln('Nenhuma transação encontrada para o período/filtros selecionados.');
      return buffer.toString().trim();
    }

    double totalReceitas = 0.0;
    double totalDespesas = 0.0;

    for (final t in transactions) {
      if (t.tipo == 'receita') {
        totalReceitas += t.valor;
      } else if (t.tipo == 'despesa') {
        totalDespesas += t.valor;
      }
    }
    final double saldoLiquido = totalReceitas - totalDespesas;

    String formatCurrency(num val) {
      return val.toCurrency().replaceAll('\u00A0', ' ');
    }

    if (groupByDateWithBalance) {
      // Agrupar por data (yyyy-MM-dd)
      final Map<String, List<TransacaoModel>> groups = {};
      for (final t in transactions) {
        final dateKey = DateFormat('yyyy-MM-dd').format(t.dataCompetencia);
        groups.putIfAbsent(dateKey, () => []).add(t);
      }

      final sortedKeys = groups.keys.toList()..sort((a, b) => a.compareTo(b));

      for (var i = 0; i < sortedKeys.length; i++) {
        final key = sortedKeys[i];
        final dayTrans = groups[key]!;
        final firstDate = dayTrans.first.dataCompetencia;
        final dateFormatted = DateFormat('dd/MM/yyyy').format(firstDate);
        final diaSemanaRaw = DateFormat('EEEE', 'pt_BR').format(firstDate);
        final diaSemana = diaSemanaRaw[0].toUpperCase() + diaSemanaRaw.substring(1);

        buffer.writeln('📅 *$dateFormatted ($diaSemana)*');

        for (final t in dayTrans) {
          final String emoji = t.isCartaoCredito || t.isPagamentoFatura
              ? '💳'
              : (t.tipo == 'receita'
                    ? '🟢'
                    : (t.tipo == 'transferencia' ? '🔵' : '🔴'));
          final String cardMeta = t.isCartaoCredito ? _formatCardMeta(t) : '';
          final String cardSuffix = cardMeta.isNotEmpty ? ' $cardMeta' : '';

          buffer.writeln(
            '• $emoji ${t.descricao}$cardSuffix: ${formatCurrency(t.valor)}',
          );
        }

        if (saldosDiarios != null && saldosDiarios.containsKey(key)) {
          final double saldoDia = saldosDiarios[key]!;
          buffer.writeln('💰 *Saldo acumulado do dia:* ${formatCurrency(saldoDia)}');
        }

        if (i < sortedKeys.length - 1) {
          buffer.writeln();
        }
      }

      buffer.writeln();
      buffer.writeln('────────────────────────────');
      buffer.writeln('📈 *Resumo do Período:*');
      buffer.writeln('• Total Receitas: ${formatCurrency(totalReceitas)}');
      buffer.writeln('• Total Despesas: ${formatCurrency(totalDespesas)}');
      buffer.writeln('• *Saldo Líquido:* ${formatCurrency(saldoLiquido)}');
    } else {
      // Modo linear ("Somente transações com total")
      final sortedTrans = List<TransacaoModel>.from(transactions)
        ..sort((a, b) => a.dataCompetencia.compareTo(b.dataCompetencia));

      for (final t in sortedTrans) {
        final sign = t.tipo == 'receita'
            ? '+'
            : (t.tipo == 'despesa' || t.isPagamentoFatura ? '-' : '');
        final String cardMeta = t.isCartaoCredito ? _formatCardMeta(t) : '';
        final String cardSuffix = cardMeta.isNotEmpty ? ' $cardMeta' : '';

        buffer.writeln(
          '• ${t.descricao}$cardSuffix: $sign${formatCurrency(t.valor)}',
        );
      }

      buffer.writeln('────────────────────────────');
      buffer.writeln('📈 *Total Geral:*');
      buffer.writeln('• Receitas: ${formatCurrency(totalReceitas)}');
      buffer.writeln('• Despesas: ${formatCurrency(totalDespesas)}');
      buffer.writeln('• *Saldo:* ${formatCurrency(saldoLiquido)} (${transactions.length} transações)');
    }

    return buffer.toString().trim();
  }

  /// Gera uma representação CSV com delimitador ';' e BOM UTF-8 (\uFEFF).
  static String formatCsv({
    required List<TransacaoModel> transactions,
    required bool groupByDateWithBalance,
    Map<String, double>? saldosDiarios,
    required DateTime currentMonth,
  }) {
    final buffer = StringBuffer('\uFEFF');

    String escapeCsv(String val) {
      if (val.contains(';') || val.contains('"') || val.contains('\n') || val.contains('\r')) {
        return '"${val.replaceAll('"', '""')}"';
      }
      return val;
    }

    if (groupByDateWithBalance) {
      buffer.writeln('Data;Descrição;Categoria;Conta;Tipo;Status;Valor;Saldo Acumulado');
    } else {
      buffer.writeln('Data;Descrição;Categoria;Conta;Tipo;Status;Valor');
    }

    if (transactions.isEmpty) {
      final suffix = groupByDateWithBalance ? ';' : '';
      buffer.writeln('Nenhuma transação encontrada;;;;;;$suffix');
      return buffer.toString();
    }

    final sortedTrans = List<TransacaoModel>.from(transactions)
      ..sort((a, b) => a.dataCompetencia.compareTo(b.dataCompetencia));

    double totalReceitas = 0.0;
    double totalDespesas = 0.0;

    for (final t in sortedTrans) {
      if (t.tipo == 'receita') {
        totalReceitas += t.valor;
      } else if (t.tipo == 'despesa') {
        totalDespesas += t.valor;
      }

      final dateStr = DateFormat('dd/MM/yyyy').format(t.dataCompetencia);
      final rawDesc = (t.isCartaoCredito && t.dataCompra != null)
          ? '${t.descricao} (Compra ${DateFormat('dd/MM/yyyy').format(t.dataCompra!)})'
          : t.descricao;
      final desc = escapeCsv(rawDesc);
      final cat = escapeCsv(t.categoria?.name ?? '');

      String contaStr = t.conta?.name ?? '';
      if (t.isCartaoCredito) {
        final String cardName = t.cartaoCredito?.nome ?? '';
        final String faturaPart = t.fatura != null
            ? ' (Fatura ${t.fatura!.competenciaKey})'
            : '';
        contaStr = '$cardName$faturaPart';
      } else if (t.tipo == 'transferencia' && t.contaDestino != null) {
        contaStr = '${t.conta?.name ?? ''} -> ${t.contaDestino?.name ?? ''}';
      }
      final conta = escapeCsv(contaStr);

      final tipo = t.isPagamentoFatura
          ? 'Pagamento de Fatura'
          : (t.tipo == 'receita'
                ? 'Receita'
                : (t.tipo == 'transferencia' ? 'Transferência' : 'Despesa'));

      final String status;
      if (t.isCartaoCredito && t.fatura != null) {
        status = 'Fatura ${t.fatura!.statusEnum.label}';
      } else {
        status = t.consolidada ? 'Consolidada' : 'Pendente';
      }

      final valorStr = (t.tipo == 'despesa' || t.isPagamentoFatura)
          ? '-${t.valor.toPtBr()}'
          : t.valor.toPtBr();

      if (groupByDateWithBalance) {
        final dateKey = DateFormat('yyyy-MM-dd').format(t.dataCompetencia);
        final saldoAcumulado = saldosDiarios != null && saldosDiarios.containsKey(dateKey)
            ? saldosDiarios[dateKey]!.toPtBr()
            : '';
        buffer.writeln('$dateStr;$desc;$cat;$conta;$tipo;$status;$valorStr;$saldoAcumulado');
      } else {
        buffer.writeln('$dateStr;$desc;$cat;$conta;$tipo;$status;$valorStr');
      }
    }

    final saldoLiquido = totalReceitas - totalDespesas;
    final suffix = groupByDateWithBalance ? ';' : '';

    buffer.writeln('TOTAL RECEITAS;;;;;;${totalReceitas.toPtBr()}$suffix');
    buffer.writeln('TOTAL DESPESAS;;;;;;-${totalDespesas.toPtBr()}$suffix');
    buffer.writeln('SALDO LÍQUIDO;;;;;;${saldoLiquido.toPtBr()}$suffix');

    return buffer.toString();
  }

  /// Dispara o download ou salvamento do arquivo CSV na plataforma atual.
  static Future<String?> downloadCsvFile({
    required String csvContent,
    required String fileName,
  }) =>
      saveCsvFile(csvContent, fileName);
}
