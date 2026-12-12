import 'dart:math';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:liquid_progress_indicator_v2/liquid_progress_indicator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/tarefa_agendamento_visual_helper.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/tarefas_habitos_controller.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/local/app_database.dart';
import 'package:ppvdigital/models/tarefas_habitos_model.dart';
import 'package:ppvdigital/models/tarefas_habitos_qtd_model.dart';
import 'package:ppvdigital/routes.g.dart';
import 'package:ppvdigital/util.dart';
import 'package:routefly/routefly.dart';

extension RoundCorrectDouble on double {
  double roundDouble(int places) {
    final num mod = pow(10.0, places);
    return (this * mod).roundToDouble() / mod;
  }
}

extension RoundCorrectNum on num {
  num roundDouble(int places) {
    final num mod = pow(10.0, places);
    return (this * mod).roundToDouble() / mod;
  }
}

enum TarefaHabitoSortField {
  nome,
  agendamento,
  categoria,
  valor,
  meta,
  progresso,
  proximidadeFimCiclo,
  duracao,
  tipoHabito,
}

class ListaHabitosTarefasWidget extends StatefulWidget {
  const ListaHabitosTarefasWidget({super.key, this.onlyTipo});

  final String? onlyTipo;

  @override
  State<ListaHabitosTarefasWidget> createState() =>
      ListaHabitosTarefasWidgetState();
}

class ListaHabitosTarefasWidgetState extends State<ListaHabitosTarefasWidget> {
  TarefaHabitoSortField _sortField = TarefaHabitoSortField.nome;
  bool _sortAscending = true;
  bool _verArquivados = false;

  Duration _getCycleRemainingDuration(TarefaHabitoQtdModel qtd) {
    final DateTime now = DateTime.now();
    final DateTime startPeriod = TarefaHabitoQtdModel.calculateStartPeriod(
      createdAt: qtd.createdAt,
      reiniciaEmTipo: qtd.reiniciaEmTipo,
      reiniciaEmQtd: qtd.reiniciaEmQtd,
      referenceDate: now,
    );
    final DateTime endPeriod = TarefaHabitoQtdModel.calculateEndPeriod(
      startPeriod,
      qtd.reiniciaEmTipo,
      qtd.reiniciaEmQtd,
    );
    return endPeriod.difference(now);
  }

  void _sortList(List<TarefaHabitoModel> list) {
    list.sort((a, b) {
      int cmp = 0;
      switch (_sortField) {
        case TarefaHabitoSortField.nome:
          cmp = a.nome.toLowerCase().compareTo(b.nome.toLowerCase());
        case TarefaHabitoSortField.agendamento:
          return TarefaAgendamentoVisualHelper.compareByAgendamento(
            a,
            b,
            ascending: _sortAscending,
          );
        case TarefaHabitoSortField.categoria:
          final aCat =
              a.tarefasHabitosQtd.firstOrNull?.categoriasTarefasHabitos?.nome ??
              '';
          final bCat =
              b.tarefasHabitosQtd.firstOrNull?.categoriasTarefasHabitos?.nome ??
              '';
          cmp = aCat.toLowerCase().compareTo(bCat.toLowerCase());
        case TarefaHabitoSortField.valor:
          final aVal = a.tarefasHabitosQtd.firstOrNull?.valor ?? 0.0;
          final bVal = b.tarefasHabitosQtd.firstOrNull?.valor ?? 0.0;
          cmp = aVal.compareTo(bVal);
        case TarefaHabitoSortField.meta:
          final aMeta = a.tarefasHabitosQtd.firstOrNull?.metaVezes ?? 0;
          final bMeta = b.tarefasHabitosQtd.firstOrNull?.metaVezes ?? 0;
          cmp = aMeta.compareTo(bMeta);
        case TarefaHabitoSortField.progresso:
          final aQtd = a.tarefasHabitosQtd.firstOrNull;
          final bQtd = b.tarefasHabitosQtd.firstOrNull;
          final aProg = aQtd != null && aQtd.metaVezes > 0
              ? (aQtd.vezesPraticado / aQtd.metaVezes)
              : 0.0;
          final bProg = bQtd != null && bQtd.metaVezes > 0
              ? (bQtd.vezesPraticado / bQtd.metaVezes)
              : 0.0;
          cmp = aProg.compareTo(bProg);
        case TarefaHabitoSortField.proximidadeFimCiclo:
          final aQtd = a.tarefasHabitosQtd.firstOrNull;
          final bQtd = b.tarefasHabitosQtd.firstOrNull;
          final aDur = aQtd != null
              ? _getCycleRemainingDuration(aQtd)
              : const Duration(days: 999999);
          final bDur = bQtd != null
              ? _getCycleRemainingDuration(bQtd)
              : const Duration(days: 999999);
          cmp = aDur.compareTo(bDur);
        case TarefaHabitoSortField.duracao:
          final aDur = a.duration ?? 0;
          final bDur = b.duration ?? 0;
          cmp = aDur.compareTo(bDur);
        case TarefaHabitoSortField.tipoHabito:
          final aIsNeg = a.tarefasHabitosQtd.any((q) => q.valor < 0);
          final bIsNeg = b.tarefasHabitosQtd.any((q) => q.valor < 0);
          cmp = (aIsNeg ? 1 : 0).compareTo(bIsNeg ? 1 : 0);
      }
      return _sortAscending ? cmp : -cmp;
    });
  }

  Widget _buildSortHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String fieldLabel = '';
    switch (_sortField) {
      case TarefaHabitoSortField.nome:
        fieldLabel = 'Nome';
      case TarefaHabitoSortField.agendamento:
        fieldLabel = 'Data de Agendamento';
      case TarefaHabitoSortField.categoria:
        fieldLabel = 'Categoria';
      case TarefaHabitoSortField.valor:
        fieldLabel = 'Valor';
      case TarefaHabitoSortField.meta:
        fieldLabel = 'Meta';
      case TarefaHabitoSortField.progresso:
        fieldLabel = 'Progresso';
      case TarefaHabitoSortField.proximidadeFimCiclo:
        fieldLabel = 'Fim do Ciclo';
      case TarefaHabitoSortField.duracao:
        fieldLabel = 'Duração';
      case TarefaHabitoSortField.tipoHabito:
        fieldLabel = 'Positivos / Negativos';
    }

    String title;
    if (_verArquivados) {
      title = widget.onlyTipo == 'tarefa'
          ? 'Tarefas Arquivadas'
          : widget.onlyTipo == 'habito'
              ? 'Hábitos Arquivados'
              : 'Arquivados';
    } else {
      title = widget.onlyTipo == 'tarefa'
          ? 'Minhas Tarefas'
          : widget.onlyTipo == 'habito'
              ? 'Meus Hábitos'
              : 'Tarefas e Hábitos';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
              const SizedBox(width: 8.0),
              IconButton(
                icon: Icon(
                  _verArquivados ? Icons.inventory_2 : Icons.archive_outlined,
                  size: 20,
                  color: _verArquivados
                      ? Colors.amber
                      : (isDark ? Colors.white70 : Colors.black54),
                ),
                tooltip: _verArquivados
                    ? 'Ver Itens Ativos'
                    : 'Ver Itens Arquivados',
                onPressed: () {
                  setState(() {
                    _verArquivados = !_verArquivados;
                  });
                },
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Ord.: $fieldLabel',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
              PopupMenuButton<TarefaHabitoSortField>(
                icon: const Icon(Icons.sort, size: 20),
                tooltip: 'Escolher campo de ordenação',
                onSelected: (field) {
                  setState(() {
                    _sortField = field;
                  });
                  _savePreferences();
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: TarefaHabitoSortField.nome,
                    child: Text('Nome'),
                  ),
                  const PopupMenuItem(
                    value: TarefaHabitoSortField.agendamento,
                    child: Text('Data de Agendamento'),
                  ),
                  const PopupMenuItem(
                    value: TarefaHabitoSortField.categoria,
                    child: Text('Categoria'),
                  ),
                  const PopupMenuItem(
                    value: TarefaHabitoSortField.valor,
                    child: Text('Valor'),
                  ),
                  const PopupMenuItem(
                    value: TarefaHabitoSortField.meta,
                    child: Text('Meta de Vezes'),
                  ),
                  const PopupMenuItem(
                    value: TarefaHabitoSortField.progresso,
                    child: Text('Progresso'),
                  ),
                  const PopupMenuItem(
                    value: TarefaHabitoSortField.proximidadeFimCiclo,
                    child: Text('Proximidade do Fim de Ciclo'),
                  ),
                  const PopupMenuItem(
                    value: TarefaHabitoSortField.duracao,
                    child: Text('Duração'),
                  ),
                  const PopupMenuItem(
                    value: TarefaHabitoSortField.tipoHabito,
                    child: Text('Positivos / Negativos'),
                  ),
                ],
              ),
              IconButton(
                icon: Icon(
                  _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 18,
                ),
                tooltip: _sortAscending
                    ? 'Ordem Crescente'
                    : 'Ordem Decrescente',
                onPressed: () {
                  setState(() {
                    _sortAscending = !_sortAscending;
                  });
                  _savePreferences();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _loadPreferences() async {
    try {
      final keySuffix = widget.onlyTipo ?? 'all';

      final savedFieldIndexStrSetting =
          await (Core.database.select(Core.database.appSettings)..where(
                (t) => t.key.equals(
                  'pref_tarefa_habito_sort_field_index_str_$keySuffix',
                ),
              ))
              .getSingleOrNull();
      final savedFieldIndexStr = savedFieldIndexStrSetting?.value;

      final savedFieldStrSetting =
          await (Core.database.select(Core.database.appSettings)..where(
                (t) => t.key.equals('pref_tarefa_habito_sort_field_$keySuffix'),
              ))
              .getSingleOrNull();
      final savedFieldStr = savedFieldStrSetting?.value;

      final savedAscendingStrSetting =
          await (Core.database.select(Core.database.appSettings)..where(
                (t) => t.key.equals(
                  'pref_tarefa_habito_sort_ascending_str_$keySuffix',
                ),
              ))
              .getSingleOrNull();
      final savedAscendingStr = savedAscendingStrSetting?.value;

      debugPrint(
        'SORT PERSISTENCE: Loaded raw values - savedFieldIndexStr: $savedFieldIndexStr, savedFieldStr: $savedFieldStr, savedAscendingStr: $savedAscendingStr',
      );

      if (!mounted) return;

      setState(() {
        if (savedFieldIndexStr != null) {
          final index = int.tryParse(savedFieldIndexStr);
          if (index != null &&
              index >= 0 &&
              index < TarefaHabitoSortField.values.length) {
            _sortField = TarefaHabitoSortField.values[index];
          }
        } else if (savedFieldStr != null) {
          _sortField = TarefaHabitoSortField.values.firstWhere(
            (e) => e.toString() == savedFieldStr,
            orElse: () => TarefaHabitoSortField.nome,
          );
        }

        if (savedAscendingStr != null) {
          _sortAscending = savedAscendingStr == 'true';
        }
      });
      debugPrint(
        'SORT PERSISTENCE: Set state applied - field: $_sortField, ascending: $_sortAscending',
      );
    } catch (e) {
      debugPrint('SORT PERSISTENCE: Error loading preferences: $e');
    }
  }

  Future<void> _savePreferences() async {
    try {
      final keySuffix = widget.onlyTipo ?? 'all';

      debugPrint(
        'SORT PERSISTENCE: Saving preferences. Current values - field: $_sortField (index: ${_sortField.index}), ascending: $_sortAscending',
      );

      final indexSetting = AppSettingsCompanion.insert(
        key: 'pref_tarefa_habito_sort_field_index_str_$keySuffix',
        value: _sortField.index.toString(),
      );

      final ascSetting = AppSettingsCompanion.insert(
        key: 'pref_tarefa_habito_sort_ascending_str_$keySuffix',
        value: _sortAscending.toString(),
      );

      final legacyIndexSetting = AppSettingsCompanion.insert(
        key: 'pref_tarefa_habito_sort_field_index_$keySuffix',
        value: _sortField.index.toString(),
      );

      final legacyFieldSetting = AppSettingsCompanion.insert(
        key: 'pref_tarefa_habito_sort_field_$keySuffix',
        value: _sortField.toString(),
      );

      final legacyAscSetting = AppSettingsCompanion.insert(
        key: 'pref_tarefa_habito_sort_ascending_$keySuffix',
        value: _sortAscending.toString(),
      );

      await Core.database.transaction(() async {
        await Core.database
            .into(Core.database.appSettings)
            .insert(indexSetting, mode: InsertMode.insertOrReplace);
        await Core.database
            .into(Core.database.appSettings)
            .insert(ascSetting, mode: InsertMode.insertOrReplace);
        await Core.database
            .into(Core.database.appSettings)
            .insert(legacyIndexSetting, mode: InsertMode.insertOrReplace);
        await Core.database
            .into(Core.database.appSettings)
            .insert(legacyFieldSetting, mode: InsertMode.insertOrReplace);
        await Core.database
            .into(Core.database.appSettings)
            .insert(legacyAscSetting, mode: InsertMode.insertOrReplace);
      });

      debugPrint('SORT PERSISTENCE: Preferences saved successfully.');
    } catch (e) {
      debugPrint('SORT PERSISTENCE: Error saving preferences: $e');
    }
  }

  final double width = 260.0;
  final double height = 120.0;
  static int? qtdItems;

  final Set<String> _animatingCompletedTaskIds = {};

  @override
  void initState() {
    super.initState();
    TarefasHabitosController.tarefasHabitosFuture = Core
        .tarefasHabitosController
        .loadDocuments();
    _loadPreferences();
  }

  @override
  void didUpdateWidget(covariant ListaHabitosTarefasWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.onlyTipo != widget.onlyTipo) {
      _loadPreferences();
    }
  }

  void _completeTask(String taskId) {
    setState(() {
      _animatingCompletedTaskIds.add(taskId);
    });

    // Delay database/MobX update by 500ms to allow fade-out animation to complete
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        Core.tarefasHabitosController.completeTarefa(taskId);
        setState(() {
          _animatingCompletedTaskIds.remove(taskId);
        });
      }
    });
  }

  double _calculateCycleProgress(TarefaHabitoQtdModel qtd) {
    final DateTime now = DateTime.now();
    final DateTime startPeriod = TarefaHabitoQtdModel.calculateStartPeriod(
      createdAt: qtd.createdAt,
      reiniciaEmTipo: qtd.reiniciaEmTipo,
      reiniciaEmQtd: qtd.reiniciaEmQtd,
      referenceDate: now,
    );
    final DateTime endPeriod = TarefaHabitoQtdModel.calculateEndPeriod(
      startPeriod,
      qtd.reiniciaEmTipo,
      qtd.reiniciaEmQtd,
    );

    final int totalMs = endPeriod.difference(startPeriod).inMilliseconds;
    if (totalMs <= 0) return 0.0;
    final int elapsedMs = now.difference(startPeriod).inMilliseconds;
    final double progress = (elapsedMs / totalMs).clamp(0.0, 1.0);
    return progress;
  }

  void _showRelapseDialog(BuildContext context, TarefaHabitoModel item) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.deepOrange),
              SizedBox(width: 8),
              Text('Registrar Recaída?'),
            ],
          ),
          content: Text(
            'Você praticou o hábito indesejado "${item.nome}" hoje?\n\nIsso reiniciará a sua contagem de dias sem praticar para 0.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.deepOrange,
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                Core.tarefasHabitosController.incrementQtdHabito(item.id);
              },
              child: const Text('Confirmar Recaída'),
            ),
          ],
        );
      },
    );
  }

  String _getProgressText(TarefaHabitoModel item) {
    if (item.tarefasHabitosQtd.isEmpty) return 'Sem metas';
    final bool isNegativo = item.tarefasHabitosQtd.any((q) => q.valor < 0);
    if (isNegativo) {
      final qtd = item.tarefasHabitosQtd.first;
      final int dias = qtd.vezesPraticado.toInt();
      final int metaDias = qtd.metaVezes;
      return '$dias de $metaDias dias sem praticar';
    }
    if (item.tarefasHabitosQtd.length == 1) {
      final qtd = item.tarefasHabitosQtd.first;
      return '${qtd.vezesPraticado.toPtBr(compactIfInteger: true)} / ${qtd.metaVezes} vezes';
    }
    final completedCount = item.tarefasHabitosQtd
        .where((el) => el.vezesPraticado >= el.metaVezes)
        .length;
    return '$completedCount / ${item.tarefasHabitosQtd.length} metas';
  }

  String _getCycleText(TarefaHabitoModel item) {
    if (item.tarefasHabitosQtd.isEmpty) return '';
    final qtd = item.tarefasHabitosQtd.first;
    if (qtd.valor < 0) {
      return 'Meta de abstinência: ${qtd.metaVezes} dias';
    }
    final tipo = qtd.reiniciaEmTipo;
    final vezes = qtd.reiniciaEmQtd;
    if (vezes <= 1) {
      if (tipo == 'dias') return 'Diário';
      if (tipo == 'semanas') return 'Semanal';
      if (tipo == 'meses') return 'Mensal';
      if (tipo == 'anos') return 'Anual';
    }
    return 'A cada $vezes $tipo';
  }

  String _formatDuration(int? minutes) {
    if (minutes == null || minutes <= 0) return '';
    final int hours = minutes ~/ 60;
    final int mins = minutes % 60;
    if (hours > 0) {
      if (mins > 0) {
        return '${hours}h${mins}m';
      } else {
        return '${hours}h';
      }
    }
    return '${mins}m';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: TarefasHabitosController.tarefasHabitosFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            Core.tarefasHabitosController.tarefasHabitosList.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        return Observer(
          builder: (context) {
            final rawList = Core.tarefasHabitosController.tarefasHabitosList;

              // Filter list based on onlyTipo parameter
              final list = rawList.where((item) {
                if (widget.onlyTipo != null && item.tipo != widget.onlyTipo) {
                  return false;
                }
                if (_verArquivados) {
                  return item.arquivado;
                }
                if (item.arquivado) {
                  return false;
                }
                if (item.tipo == 'tarefa') {
                  // Show tasks only if they are not completed OR are currently animating out
                  return !item.concluida ||
                      _animatingCompletedTaskIds.contains(item.id);
                }
                return true;
              }).toList();

              if (list.isEmpty) {
                return Column(
                  children: [
                    _buildSortHeader(),
                    Expanded(
                      child: Center(
                        child: Text(
                          _verArquivados
                              ? 'Nenhum item arquivado.'
                              : (widget.onlyTipo == 'tarefa'
                                  ? 'Nenhuma tarefa pendente.'
                                  : widget.onlyTipo == 'habito'
                                  ? 'Nenhum hábito cadastrado.'
                                  : 'Nenhuma tarefa ou hábito cadastrado.'),
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }

              _sortList(list);

              return Column(
                children: [
                  _buildSortHeader(),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16.0),
                      child: GridView.builder(
                        gridDelegate: MediaQuery.of(context).size.width < 600
                            ? SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 1,
                                mainAxisExtent: height,
                                mainAxisSpacing: 10.0,
                                crossAxisSpacing: 10.0,
                              )
                            : SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: width,
                                mainAxisExtent: height,
                                mainAxisSpacing: 10.0,
                                crossAxisSpacing: 10.0,
                              ),
                        itemCount: list.length,
                        itemBuilder: (itemContext, index) {
                          final item = list[index];
                          final qtd = item.tarefasHabitosQtd.firstOrNull;
                          final bool isDark =
                              Theme.of(itemContext).brightness == Brightness.dark;
                          final TarefaAgendamentoVisualStyle?
                              taskScheduleVisual =
                              (item.tipo == 'tarefa' &&
                                      item.agendamento != null)
                                  ? TarefaAgendamentoVisualHelper.evaluate(
                                      agendamento: item.agendamento!,
                                      isDark: isDark,
                                      isConcluida: item.concluida,
                                      isArquivado: item.arquivado,
                                    )
                                  : null;
                          final bool isHabitoNegativo =
                              item.tarefasHabitosQtd.any((q) => q.valor < 0);
                          final double progress = qtd != null
                              ? _calculateCycleProgress(qtd)
                              : 0.0;
                          final int animDurationMs = item.tipo == 'habito'
                              ? (3000 * (1.0 - progress))
                                    .clamp(300, 3000)
                                    .toInt()
                              : (taskScheduleVisual?.animDurationMs ?? 3000);

                          final bool metaBatida = isHabitoNegativo
                              ? (qtd != null && qtd.vezesPraticado >= qtd.metaVezes)
                              : (item.tarefasHabitosQtd.isNotEmpty &&
                                  item.tarefasHabitosQtd.every(
                                    (el) => el.vezesPraticado >= el.metaVezes,
                                  ));
                          final bool showAnimation = item.tipo == 'habito'
                              ? (!isHabitoNegativo &&
                                  progress >= 0.25 &&
                                  !metaBatida)
                              : (taskScheduleVisual != null &&
                                  taskScheduleVisual.shouldAnimate);
                          final bool isAnimatingOut = _animatingCompletedTaskIds
                              .contains(item.id);

                          return LayoutBuilder(
                            builder:
                                (
                                  BuildContext layoutContext,
                                  BoxConstraints constraints,
                                ) {
                                  return Observer(
                                    warnWhenNoObservables: true,
                                    name: 'tarefas_habitos',
                                    builder: (observerContext) {
                                      final List<Widget> children = [];
                                      final Color habitColor = isHabitoNegativo
                                          ? Colors.deepOrange
                                          : Core
                                              .tarefasHabitosController
                                              .habitColor
                                              .value;
                                      final Color taskColor = Core
                                          .tarefasHabitosController
                                          .taskColor
                                          .value;
                                      final categoria = item
                                          .tarefasHabitosQtd
                                          .firstOrNull
                                          ?.categoriasTarefasHabitos;

                                      final Color indicatorBgColor =
                                          item.tipo == 'habito'
                                              ? habitColor.withValues(alpha: 0.08)
                                              : taskColor.withValues(alpha: 0.08);

                                      for (
                                        int i = 0;
                                        i < item.tarefasHabitosQtd.length;
                                        i++
                                      ) {
                                        final int greaterMeta = item
                                            .tarefasHabitosQtd
                                            .fold(
                                              0,
                                              (previousValue, el) =>
                                                  el.metaVezes > previousValue
                                                  ? el.metaVezes
                                                  : previousValue,
                                            );
                                        final catCor = item
                                            .tarefasHabitosQtd[i]
                                            .categoriasTarefasHabitos
                                            ?.cor;
                                        final bool hasValidCatColor =
                                            catCor != null &&
                                            catCor.a > 0 &&
                                            catCor.toARGB32() != 0 &&
                                            catCor != const Color(0x00000000);
                                        final Color liquidColor =
                                            isHabitoNegativo
                                                ? (hasValidCatColor
                                                    ? catCor
                                                    : Colors.deepOrange)
                                                : (hasValidCatColor
                                                    ? catCor
                                                    : habitColor);

                                        // Para tarefas, não preencher com cor (manter progresso em 0.0)
                                        if (item.tipo == 'habito') {
                                          final double liquidValue = isHabitoNegativo
                                              ? (item
                                                      .tarefasHabitosQtd[i]
                                                      .vezesPraticado /
                                                  (item.tarefasHabitosQtd[i].metaVezes > 0
                                                      ? item.tarefasHabitosQtd[i].metaVezes
                                                      : 1)).clamp(0.0, 1.0)
                                              : (item
                                                      .tarefasHabitosQtd[i]
                                                      .vezesPraticado *
                                                  1.05 /
                                                  (greaterMeta > 0 ? greaterMeta : 1));

                                          children.add(
                                            Expanded(
                                              child: LiquidCustomProgressIndicator(
                                                value: liquidValue,
                                                backgroundColor:
                                                    indicatorBgColor,
                                                valueColor: AlwaysStoppedAnimation(
                                                  liquidColor,
                                                ),
                                                direction: Axis.vertical,
                                                shapePath: Path()
                                                  ..addRRect(
                                                    RRect.fromRectAndCorners(
                                                      Rect.fromLTWH(
                                                        0,
                                                        0,
                                                        (constraints.maxWidth /
                                                            item
                                                                .tarefasHabitosQtd
                                                                .length),
                                                        constraints.maxHeight,
                                                      ),
                                                      topLeft: Radius.circular(
                                                        i == 0 ? 22 : 0,
                                                      ),
                                                      topRight: Radius.circular(
                                                        i ==
                                                                item
                                                                        .tarefasHabitosQtd
                                                                        .length -
                                                                    1
                                                            ? 22
                                                            : 0,
                                                      ),
                                                      bottomLeft:
                                                          Radius.circular(
                                                            i == 0 ? 22 : 0,
                                                          ),
                                                      bottomRight: Radius.circular(
                                                        i ==
                                                                item
                                                                        .tarefasHabitosQtd
                                                                        .length -
                                                                    1
                                                            ? 22
                                                            : 0,
                                                      ),
                                                    ),
                                                  ),
                                              ),
                                            ),
                                          );
                                        }
                                      }

                                      Widget backgroundLayer = Container(
                                        decoration: BoxDecoration(
                                          color: indicatorBgColor,
                                          borderRadius:
                                              BorderRadius.circular(22),
                                          border: Border.all(
                                            color: item.tipo == 'habito'
                                                ? habitColor.withValues(
                                                    alpha: 0.4,
                                                  )
                                                : taskColor.withValues(
                                                    alpha: 0.4,
                                                  ),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(22),
                                          child: children.isNotEmpty
                                              ? Row(children: children)
                                              : const SizedBox.expand(),
                                        ),
                                      );

                                      if (showAnimation) {
                                        backgroundLayer = backgroundLayer
                                            .animate(
                                              onPlay: (controller) => controller
                                                  .repeat(reverse: true),
                                            )
                                            .fade(
                                              begin: 1.0,
                                              end: 0.1,
                                              duration: Duration(
                                                milliseconds: animDurationMs,
                                              ),
                                            );
                                      }

                                      final cardWidget = Stack(
                                        children: [
                                          Positioned.fill(child: backgroundLayer),
                                          Card(
                                            clipBehavior: Clip.hardEdge,
                                            margin: EdgeInsets.zero,
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(22),
                                            ),
                                            color: Colors.transparent,
                                            child: InkWell(
                                              onTap: () {
                                                Routefly.pushNavigate(
                                                  routePaths
                                                      .capacitacao
                                                      .criarEditarHabitoTarefa,
                                                  arguments: {
                                                    'lastRoute': Routefly
                                                        .currentUri
                                                        .path,
                                                    'tarefaHabito': item,
                                                  },
                                                );
                                              },
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12.0,
                                                      vertical: 10.0,
                                                    ),
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              Expanded(
                                                                child: Text(
                                                                  item.nome,
                                                                  style: const TextStyle(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    fontSize:
                                                                        13.0,
                                                                  ),
                                                                  maxLines: 2,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                width: 4.0,
                                                              ),
                                                              // Subtle Type Badge replaced by Duration Chip
                                                              if (item.duration !=
                                                                      null &&
                                                                  item.duration! >
                                                                      0) ...[
                                                                Container(
                                                                  padding:
                                                                      const EdgeInsets.symmetric(
                                                                        horizontal:
                                                                            6.0,
                                                                        vertical:
                                                                            2.0,
                                                                      ),
                                                                  decoration: BoxDecoration(
                                                                    color:
                                                                        (item.tipo ==
                                                                                    'habito'
                                                                                ? habitColor
                                                                                : taskColor)
                                                                            .withValues(
                                                                              alpha: 0.2,
                                                                            ),
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                          8.0,
                                                                        ),
                                                                  ),
                                                                  child: Row(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .min,
                                                                    children: [
                                                                      Icon(
                                                                        Icons
                                                                            .access_time,
                                                                        size:
                                                                            10.0,
                                                                        color:
                                                                            item.tipo ==
                                                                                'habito'
                                                                            ? habitColor
                                                                            : taskColor,
                                                                      ),
                                                                      const SizedBox(
                                                                        width:
                                                                            3.0,
                                                                      ),
                                                                      Text(
                                                                        _formatDuration(
                                                                          item.duration,
                                                                        ),
                                                                        style: TextStyle(
                                                                          fontSize:
                                                                              9.0,
                                                                          fontWeight:
                                                                              FontWeight.bold,
                                                                          color:
                                                                              item.tipo ==
                                                                                  'habito'
                                                                              ? habitColor
                                                                              : taskColor,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ],
                                                          ),
                                                          if (item.tipo ==
                                                                  'tarefa' &&
                                                              categoria !=
                                                                  null) ...[
                                                            const SizedBox(
                                                              height: 4.0,
                                                            ),
                                                            Row(
                                                              children: [
                                                                Container(
                                                                  padding:
                                                                      const EdgeInsets.symmetric(
                                                                        horizontal:
                                                                            6.0,
                                                                        vertical:
                                                                            2.0,
                                                                      ),
                                                                  decoration: BoxDecoration(
                                                                    color: categoria
                                                                        .cor
                                                                        .withValues(
                                                                          alpha:
                                                                              0.15,
                                                                        ),
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                          6.0,
                                                                        ),
                                                                    border: Border.all(
                                                                      color: categoria
                                                                          .cor
                                                                          .withValues(
                                                                            alpha:
                                                                                0.5,
                                                                          ),
                                                                    ),
                                                                  ),
                                                                  child: Text(
                                                                    categoria
                                                                        .nome,
                                                                    style: TextStyle(
                                                                      fontSize:
                                                                          10.0,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      color: categoria
                                                                          .cor,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ],
                                                          const SizedBox(
                                                            height: 2.0,
                                                          ),
                                                          if (item.tipo ==
                                                                  'tarefa' &&
                                                              item.agendamento !=
                                                                  null &&
                                                              taskScheduleVisual !=
                                                                  null) ...[
                                                            Builder(
                                                              builder: (_) {
                                                                final localDate = item
                                                                    .agendamento!
                                                                    .toLocal();
                                                                final formatted =
                                                                    '${localDate.day.toString().padLeft(2, '0')}/${localDate.month.toString().padLeft(2, '0')} ${localDate.hour.toString().padLeft(2, '0')}:${localDate.minute.toString().padLeft(2, '0')}';
                                                                return Container(
                                                                  key: ValueKey(
                                                                    'task_agendamento_badge_${item.id}',
                                                                  ),
                                                                  padding: const EdgeInsets.symmetric(
                                                                    horizontal:
                                                                        AppSpacing.xs +
                                                                            AppSpacing.xxs,
                                                                    vertical:
                                                                        AppSpacing.xxs,
                                                                  ),
                                                                  decoration: BoxDecoration(
                                                                    color: taskScheduleVisual
                                                                        .backgroundColor,
                                                                    borderRadius:
                                                                        AppRadius.roundedSm,
                                                                    border: Border.all(
                                                                      color: taskScheduleVisual
                                                                          .borderColor,
                                                                    ),
                                                                  ),
                                                                  child: Row(
                                                                    mainAxisSize:
                                                                        MainAxisSize.min,
                                                                    children: [
                                                                      Icon(
                                                                        taskScheduleVisual.isOverdue
                                                                            ? Icons.event_busy_rounded
                                                                            : Icons.calendar_today,
                                                                        size: 11.0,
                                                                        color: taskScheduleVisual
                                                                            .foregroundColor,
                                                                      ),
                                                                      const SizedBox(
                                                                        width: AppSpacing.xs,
                                                                      ),
                                                                      Text(
                                                                        formatted,
                                                                        style: TextStyle(
                                                                          fontSize: 10.0,
                                                                          fontWeight: FontWeight.w600,
                                                                          color: taskScheduleVisual
                                                                              .foregroundColor,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                );
                                                              },
                                                            ),
                                                          ],
                                                          const SizedBox(
                                                            height: 2.0,
                                                          ),
                                                          if (item.tipo ==
                                                              'habito') ...[
                                                            Text(
                                                              _getProgressText(
                                                                item,
                                                              ),
                                                              style: const TextStyle(
                                                                fontSize: 11.5,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                color: Colors
                                                                    .white70,
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                              height: 2.0,
                                                            ),
                                                            Text(
                                                              _getCycleText(item),
                                                              style: const TextStyle(
                                                                fontSize: 10.0,
                                                                color: Colors
                                                                    .white54,
                                                              ),
                                                            ),
                                                          ],
                                                        ],
                                                      ),
                                                    ),
                                                    const SizedBox(width: 4.0),
                                                    IconButton(
                                                      padding: EdgeInsets.zero,
                                                      constraints:
                                                          const BoxConstraints(),
                                                      tooltip: isHabitoNegativo
                                                          ? 'Registrar recaída'
                                                          : null,
                                                      onPressed: () {
                                                        if (item.tipo ==
                                                            'tarefa') {
                                                          _completeTask(
                                                            item.id,
                                                          );
                                                        } else if (isHabitoNegativo) {
                                                          _showRelapseDialog(
                                                            context,
                                                            item,
                                                          );
                                                        } else {
                                                          Core.tarefasHabitosController
                                                              .incrementQtdHabito(
                                                                item.id,
                                                              );
                                                        }
                                                      },
                                                      icon: Icon(
                                                        item.tipo == 'tarefa'
                                                            ? Icons
                                                                  .check_circle_outline
                                                            : isHabitoNegativo
                                                                ? Icons.warning_amber_rounded
                                                                : Icons.add_circle,
                                                        size: 32.0,
                                                        color:
                                                            item.tipo ==
                                                                'habito'
                                                            ? habitColor
                                                            : taskColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );

                                      if (isAnimatingOut) {
                                        return cardWidget.animate().fade(
                                          begin: 1.0,
                                          end: 0.0,
                                          duration: const Duration(
                                            milliseconds: 500,
                                          ),
                                        );
                                      } else {
                                        return cardWidget;
                                      }
                                    },
                                  );
                                },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          );
      },
    );
  }
}
