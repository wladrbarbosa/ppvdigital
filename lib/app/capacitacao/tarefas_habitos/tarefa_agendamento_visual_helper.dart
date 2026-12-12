import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/tarefas_habitos_model.dart';

/// Resultado visual calculado para a data de agendamento e animação do card de tarefa.
class TarefaAgendamentoVisualStyle {
  const TarefaAgendamentoVisualStyle({
    required this.urgency,
    required this.isOverdue,
    required this.shouldAnimate,
    required this.animDurationMs,
    required this.accentColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.foregroundColor,
  });

  final double urgency;
  final bool isOverdue;
  final bool shouldAnimate;
  final int animDurationMs;
  final Color accentColor;
  final Color backgroundColor;
  final Color borderColor;
  final Color foregroundColor;
}

/// Regras puras para ordenação por agendamento (sem data sempre por último)
/// e escala térmica pastel + pulso de animação conforme proximidade/atraso.
abstract final class TarefaAgendamentoVisualHelper {
  static const Duration defaultUrgencyWindow = Duration(days: 7);
  static const double animationThreshold = 0.25;

  static const List<double> _stops = <double>[0.0, 0.35, 0.65, 0.85, 1.0];

  static const List<Color> _accentColors = <Color>[
    AppColors.pastelInfo,
    AppColors.primaryLight,
    AppColors.pastelWarning,
    AppColors.tertiaryLight,
    AppColors.pastelError,
  ];

  static const List<Color> _lightContainers = <Color>[
    AppColors.pastelInfoContainer,
    AppColors.primaryContainerLight,
    AppColors.pastelWarningContainer,
    AppColors.tertiaryContainerLight,
    AppColors.pastelErrorContainer,
  ];

  static const List<Color> _lightForegrounds = <Color>[
    AppColors.onPastelInfoContainer,
    AppColors.onPrimaryContainerLight,
    AppColors.onPastelWarningContainer,
    AppColors.onTertiaryContainerLight,
    AppColors.onPastelErrorContainer,
  ];

  /// Compara dois itens pelo campo `agendamento`, mantendo itens sem data
  /// (`agendamento == null`) sempre ao final em ordem crescente ou decrescente.
  static int compareByAgendamento(
    TarefaHabitoModel a,
    TarefaHabitoModel b, {
    required bool ascending,
  }) {
    final DateTime? aDate = a.agendamento;
    final DateTime? bDate = b.agendamento;

    if (aDate == null && bDate == null) {
      return a.nome.toLowerCase().compareTo(b.nome.toLowerCase());
    }
    if (aDate == null) return 1;
    if (bDate == null) return -1;

    final int cmp = aDate.compareTo(bDate);
    if (cmp == 0) {
      return a.nome.toLowerCase().compareTo(b.nome.toLowerCase());
    }
    return ascending ? cmp : -cmp;
  }

  /// Calcula a escala térmica (frio → quente) e os parâmetros da animação
  /// fade-in/fade-out baseados na distância até [agendamento].
  static TarefaAgendamentoVisualStyle evaluate({
    required DateTime agendamento,
    DateTime? referenceDate,
    required bool isDark,
    bool isConcluida = false,
    bool isArquivado = false,
    Duration urgencyWindow = defaultUrgencyWindow,
  }) {
    final DateTime now = referenceDate ?? DateTime.now();
    final int remainingMs = agendamento.toLocal().difference(now).inMilliseconds;
    final bool isOverdue = remainingMs <= 0;
    final int windowMs = urgencyWindow.inMilliseconds;

    final double urgency = isOverdue
        ? 1.0
        : (windowMs <= 0
              ? 1.0
              : (1.0 - (remainingMs / windowMs)).clamp(0.0, 1.0));

    final bool shouldAnimate =
        !isConcluida && !isArquivado && urgency >= animationThreshold;
    final int animDurationMs = (3000 * (1.0 - urgency))
        .clamp(300, 3000)
        .toInt();

    final Color accentColor = _interpolateStops(urgency, _stops, _accentColors);
    final Color backgroundColor = isDark
        ? accentColor.withValues(alpha: 0.16)
        : _interpolateStops(urgency, _stops, _lightContainers);
    final Color borderColor = isDark
        ? accentColor.withValues(alpha: 0.45)
        : accentColor.withValues(alpha: 0.6);
    final Color foregroundColor = isDark
        ? accentColor
        : _interpolateStops(urgency, _stops, _lightForegrounds);

    return TarefaAgendamentoVisualStyle(
      urgency: urgency,
      isOverdue: isOverdue,
      shouldAnimate: shouldAnimate,
      animDurationMs: animDurationMs,
      accentColor: accentColor,
      backgroundColor: backgroundColor,
      borderColor: borderColor,
      foregroundColor: foregroundColor,
    );
  }

  static Color _interpolateStops(
    double t,
    List<double> stops,
    List<Color> colors,
  ) {
    final double clamped = t.clamp(0.0, 1.0);
    for (int i = 0; i < stops.length - 1; i++) {
      final double start = stops[i];
      final double end = stops[i + 1];
      if (clamped <= end) {
        final double localT = (clamped - start) / (end - start);
        return Color.lerp(colors[i], colors[i + 1], localT) ?? colors[i + 1];
      }
    }
    return colors.last;
  }
}
