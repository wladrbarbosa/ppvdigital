import 'package:flutter_test/flutter_test.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/tarefa_agendamento_visual_helper.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/tarefas_habitos_model.dart';

TarefaHabitoModel _makeTask({
  required String id,
  required String nome,
  DateTime? agendamento,
}) {
  return TarefaHabitoModel(
    id: id,
    nome: nome,
    tipo: 'tarefa',
    usuario: 'user1',
    concluida: false,
    agendamento: agendamento,
    tarefasHabitosQtd: const [],
  );
}

void main() {
  group('TarefaAgendamentoVisualHelper.compareByAgendamento', () {
    final now = DateTime(2026, 12, 11, 12);
    final taskEarly = _makeTask(
      id: '1',
      nome: 'B - Cedo',
      agendamento: now.add(const Duration(hours: 2)),
    );
    final taskLate = _makeTask(
      id: '2',
      nome: 'A - Tarde',
      agendamento: now.add(const Duration(days: 2)),
    );
    final taskEqualEarly = _makeTask(
      id: '3',
      nome: 'A - Mesmo Horário',
      agendamento: now.add(const Duration(hours: 2)),
    );
    final taskNullB = _makeTask(id: '4', nome: 'Beta Sem Data');
    final taskNullA = _makeTask(id: '5', nome: 'Alfa Sem Data');

    test('places null agendamento last in ascending order and tie-breaks by nome', () {
      final list = [taskNullB, taskLate, taskEarly, taskNullA, taskEqualEarly];
      list.sort(
        (a, b) => TarefaAgendamentoVisualHelper.compareByAgendamento(
          a,
          b,
          ascending: true,
        ),
      );

      expect(
        list.map((e) => e.id).toList(),
        ['3', '1', '2', '5', '4'],
      );
    });

    test('places null agendamento last in descending order as well', () {
      final list = [taskNullB, taskEarly, taskLate, taskNullA, taskEqualEarly];
      list.sort(
        (a, b) => TarefaAgendamentoVisualHelper.compareByAgendamento(
          a,
          b,
          ascending: false,
        ),
      );

      expect(
        list.map((e) => e.id).toList(),
        ['2', '3', '1', '5', '4'],
      );
    });
  });

  group('TarefaAgendamentoVisualHelper.evaluate', () {
    final now = DateTime(2026, 12, 11, 12);

    test('returns coldest color and no animation when 7+ days remain', () {
      final styleLight = TarefaAgendamentoVisualHelper.evaluate(
        agendamento: now.add(const Duration(days: 8)),
        referenceDate: now,
        isDark: false,
      );
      expect(styleLight.urgency, 0.0);
      expect(styleLight.isOverdue, isFalse);
      expect(styleLight.shouldAnimate, isFalse);
      expect(styleLight.animDurationMs, 3000);
      expect(styleLight.accentColor, AppColors.pastelInfo);
      expect(styleLight.backgroundColor, AppColors.pastelInfoContainer);
      expect(styleLight.foregroundColor, AppColors.onPastelInfoContainer);

      final styleDark = TarefaAgendamentoVisualHelper.evaluate(
        agendamento: now.add(const Duration(days: 7)),
        referenceDate: now,
        isDark: true,
      );
      expect(styleDark.urgency, 0.0);
      expect(styleDark.accentColor, AppColors.pastelInfo);
      expect(styleDark.foregroundColor, AppColors.pastelInfo);
    });

    test('gradually increases urgency and shortens pulse duration as deadline approaches', () {
      final far = TarefaAgendamentoVisualHelper.evaluate(
        agendamento: now.add(const Duration(days: 5)), // urgency ~0.286
        referenceDate: now,
        isDark: false,
      );
      final mid = TarefaAgendamentoVisualHelper.evaluate(
        agendamento: now.add(const Duration(days: 3, hours: 12)), // urgency 0.5
        referenceDate: now,
        isDark: false,
      );
      final warm = TarefaAgendamentoVisualHelper.evaluate(
        agendamento: now.add(const Duration(days: 1, hours: 12)), // urgency ~0.786
        referenceDate: now,
        isDark: false,
      );
      final hot = TarefaAgendamentoVisualHelper.evaluate(
        agendamento: now.add(const Duration(hours: 6)), // urgency ~0.964
        referenceDate: now,
        isDark: false,
      );

      expect(far.shouldAnimate, isTrue);
      expect(mid.shouldAnimate, isTrue);
      expect(warm.shouldAnimate, isTrue);
      expect(hot.shouldAnimate, isTrue);

      expect(far.urgency, lessThan(mid.urgency));
      expect(mid.urgency, lessThan(warm.urgency));
      expect(warm.urgency, lessThan(hot.urgency));

      expect(far.animDurationMs, greaterThan(mid.animDurationMs));
      expect(mid.animDurationMs, greaterThan(warm.animDurationMs));
      expect(warm.animDurationMs, greaterThan(hot.animDurationMs));
      expect(hot.animDurationMs, greaterThanOrEqualTo(300));
    });

    test('returns hottest overdue style with minimum 300ms pulse when due or overdue', () {
      final styleLight = TarefaAgendamentoVisualHelper.evaluate(
        agendamento: now.subtract(const Duration(hours: 3)),
        referenceDate: now,
        isDark: false,
      );
      expect(styleLight.isOverdue, isTrue);
      expect(styleLight.urgency, 1.0);
      expect(styleLight.shouldAnimate, isTrue);
      expect(styleLight.animDurationMs, 300);
      expect(styleLight.accentColor, AppColors.pastelError);
      expect(styleLight.backgroundColor, AppColors.pastelErrorContainer);
      expect(styleLight.foregroundColor, AppColors.onPastelErrorContainer);

      final styleDark = TarefaAgendamentoVisualHelper.evaluate(
        agendamento: now,
        referenceDate: now,
        isDark: true,
      );
      expect(styleDark.isOverdue, isTrue);
      expect(styleDark.foregroundColor, AppColors.pastelError);
    });

    test('disables animation for completed or archived tasks and handles zero window', () {
      final completed = TarefaAgendamentoVisualHelper.evaluate(
        agendamento: now.subtract(const Duration(days: 1)),
        referenceDate: now,
        isDark: false,
        isConcluida: true,
      );
      expect(completed.shouldAnimate, isFalse);

      final archived = TarefaAgendamentoVisualHelper.evaluate(
        agendamento: now.add(const Duration(hours: 1)),
        referenceDate: now,
        isDark: false,
        isArquivado: true,
      );
      expect(archived.shouldAnimate, isFalse);

      final zeroWindow = TarefaAgendamentoVisualHelper.evaluate(
        agendamento: now.add(const Duration(hours: 1)),
        referenceDate: now,
        isDark: false,
        urgencyWindow: Duration.zero,
      );
      expect(zeroWindow.urgency, 1.0);
      expect(zeroWindow.accentColor, AppColors.pastelError);
    });
  });
}
