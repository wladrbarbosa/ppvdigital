import 'dart:async';

import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/cartao_fatura_service.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/cartao_fatura_modal.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/exportar_transacoes_dialog.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/fatura_colapsada_tile.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/financas_dashboard_view.dart';
import 'package:ppvdigital/app/capacitacao/financas/widgets/seletor_mes_widget.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/contato_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/routes.g.dart';
import 'package:ppvdigital/util.dart';
import 'package:routefly/routefly.dart';

class FinancasLayout extends StatefulWidget {
  const FinancasLayout({super.key});

  @override
  State<FinancasLayout> createState() => _FinancasLayoutState();
}

class _DayHeaderDelegate extends SliverPersistentHeaderDelegate {
  _DayHeaderDelegate(this.formattedDate);
  final String formattedDate;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 38.0,
      color: isDark ? const Color(0xFF252525) : const Color(0xFFE8E8E8),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      alignment: Alignment.centerLeft,
      child: Text(
        formattedDate,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
          fontSize: 13.5,
        ),
      ),
    );
  }

  @override
  double get maxExtent => 38.0;

  @override
  double get minExtent => 38.0;

  @override
  bool shouldRebuild(covariant _DayHeaderDelegate oldDelegate) {
    return oldDelegate.formattedDate != formattedDate;
  }
}

class _FinancasLayoutState extends State<FinancasLayout>
    with SingleTickerProviderStateMixin {
  final _key = GlobalKey<ExpandableFabState>();

  void _closeFab() {
    final state = _key.currentState;
    if (state != null && state.isOpen) {
      state.toggle();
    }
  }

  bool _mostrarDivisoes = false;
  DateTime _selectedMonth = DateTime.now();
  DateTime _appliedMonth = DateTime.now();
  bool _isMonthChanging = false;
  Timer? _monthChangeTimer;
  String _descricaoQuery = '';
  final TextEditingController _descricaoFilterController =
      TextEditingController();
  bool _somarAcumulado = false;
  final Set<String> _selectedContas = {};
  final Set<String> _selectedCartoes = {};
  final Set<String> _selectedTransIds = {};
  final Set<String> _selectedCategorias = {};
  final Set<String> _selectedTipos = {};
  final Set<String> _selectedContatos = {};
  final Set<bool> _selectedConsolidadas = {};
  final Set<String> _expandedFaturaKeys = {};
  bool _filterOpen = false;
  bool _filtersLoaded = false;
  late final TabController _tabController;
  final ScrollController _transacoesScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final cached = Core.financasController.cachedFilters;
    final int initialTab = (cached != null && cached['tabIndex'] is int)
        ? (cached['tabIndex'] as int).clamp(0, 5)
        : 0;
    _tabController = TabController(
      initialIndex: initialTab,
      length: 6,
      vsync: this,
    );
    if (cached != null) {
      _applyFiltersMap(cached);
      _filtersLoaded = true;
    }
    _tabController.addListener(() {
      setState(() {});
      if (!_tabController.indexIsChanging) {
        _persistFilters();
      }
    });
    _loadSavedFilters();
    FinancasController.financasFuture = Core.financasController.loadDocuments(
      selectedMonth: _selectedMonth,
    );
  }

  void _applyFiltersMap(Map<String, dynamic> filters) {
    if (filters['selectedMonth'] is String) {
      final dt = DateTime.tryParse(filters['selectedMonth'] as String);
      if (dt != null) {
        _selectedMonth = dt;
        _appliedMonth = dt;
      }
    }
    if (filters['selectedContas'] is List) {
      _selectedContas.clear();
      _selectedContas.addAll(
        (filters['selectedContas'] as List).cast<String>(),
      );
    }
    if (filters['selectedCartoes'] is List) {
      _selectedCartoes.clear();
      _selectedCartoes.addAll(
        (filters['selectedCartoes'] as List).cast<String>(),
      );
    }
    if (filters['selectedCategorias'] is List) {
      _selectedCategorias.clear();
      _selectedCategorias.addAll(
        (filters['selectedCategorias'] as List).cast<String>(),
      );
    }
    if (filters['selectedTipos'] is List) {
      _selectedTipos.clear();
      _selectedTipos.addAll((filters['selectedTipos'] as List).cast<String>());
    }
    if (filters['selectedContatos'] is List) {
      _selectedContatos.clear();
      _selectedContatos.addAll(
        (filters['selectedContatos'] as List).cast<String>(),
      );
    }
    if (filters['selectedConsolidadas'] is List) {
      _selectedConsolidadas.clear();
      _selectedConsolidadas.addAll(
        (filters['selectedConsolidadas'] as List).cast<bool>(),
      );
    }
    if (filters['descricaoQuery'] is String) {
      _descricaoQuery = filters['descricaoQuery'] as String;
      _descricaoFilterController.text = _descricaoQuery;
    }
    if (filters['mostrarDivisoes'] is bool) {
      _mostrarDivisoes = filters['mostrarDivisoes'] as bool;
    }
    if (filters['somarAcumulado'] is bool) {
      _somarAcumulado = filters['somarAcumulado'] as bool;
    }
    if (filters['filterOpen'] is bool) {
      _filterOpen = filters['filterOpen'] as bool;
    }
    if (filters['tabIndex'] is int) {
      final int savedTab = filters['tabIndex'] as int;
      if (savedTab >= 0 && savedTab < _tabController.length) {
        _tabController.index = savedTab;
      }
    }
  }

  Future<void> _loadSavedFilters() async {
    final filters = await Core.financasController.loadFinancasFilters();
    if (mounted) {
      setState(() {
        if (filters != null) {
          final previousMonth = _selectedMonth;
          _applyFiltersMap(filters);
          if (_selectedMonth != previousMonth) {
            FinancasController.financasFuture = Core.financasController
                .loadDocuments(selectedMonth: _selectedMonth);
          }
        }
        _filtersLoaded = true;
      });
    }
  }

  void _persistFilters() {
    if (!_filtersLoaded) return;
    Core.financasController.saveFinancasFilters({
      'selectedContas': _selectedContas.toList(),
      'selectedCartoes': _selectedCartoes.toList(),
      'selectedCategorias': _selectedCategorias.toList(),
      'selectedTipos': _selectedTipos.toList(),
      'selectedContatos': _selectedContatos.toList(),
      'selectedConsolidadas': _selectedConsolidadas.toList(),
      'descricaoQuery': _descricaoQuery,
      'mostrarDivisoes': _mostrarDivisoes,
      'somarAcumulado': _somarAcumulado,
      'filterOpen': _filterOpen,
      'tabIndex': _tabController.index,
      'selectedMonth': _selectedMonth.toIso8601String(),
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _transacoesScrollController.dispose();
    _monthChangeTimer?.cancel();
    _descricaoFilterController.dispose();
    super.dispose();
  }

  double _calcularValorDivisao(TransacaoModel t, String activeUserId) {
    if (t.divisoes.isEmpty) return t.valor;
    final double totalPeso = t.divisoes.fold(0.0, (sum, div) => sum + div.peso);
    if (totalPeso <= 0) return 0.0;
    final userDiv = t.divisoes.where((div) {
      final contact = Core.financasController.contatosList.firstWhere(
        (c) => c.id == div.contatoResponsavel,
        orElse: () => ContatoModel(id: '', ownerId: '', nome: ''),
      );
      return contact.userId == activeUserId;
    });
    if (userDiv.isEmpty) return 0.0;
    final double userPeso = userDiv.fold(0.0, (sum, div) => sum + div.peso);
    return t.valor * (userPeso / totalPeso);
  }

  String _divisaoChipLabel(TransacaoModel t) {
    if (t.divisoes.length == 1) {
      final contact = Core.financasController.contatosList.firstWhere(
        (c) => c.id == t.divisoes.first.contatoResponsavel,
        orElse: () => ContatoModel(id: '', ownerId: '', nome: ''),
      );
      if (contact.nome.isNotEmpty) {
        return '100% ${contact.nome}';
      }
      return 'Dividido (1)';
    }
    return 'Dividido (${t.divisoes.length})';
  }

  String _obterResumoFiltros() {
    final parts = <String>[];
    if (_descricaoQuery.trim().isNotEmpty) {
      parts.add('Busca: "${_descricaoQuery.trim()}"');
    }
    if (_selectedContas.isNotEmpty) {
      final names = Core.financasController.contasList
          .where((c) => _selectedContas.contains(c.id))
          .map((c) => c.name)
          .join(', ');
      if (names.isNotEmpty) parts.add('Contas: $names');
    }
    if (_selectedCartoes.isNotEmpty) {
      final names = Core.financasController.cartoesList
          .where((c) => _selectedCartoes.contains(c.id))
          .map((c) => c.nome)
          .join(', ');
      if (names.isNotEmpty) parts.add('Cartões: $names');
    }
    if (_selectedCategorias.isNotEmpty) {
      final names = Core.financasController.categoriasList
          .where((c) => _selectedCategorias.contains(c.id))
          .map((c) => c.name)
          .join(', ');
      if (names.isNotEmpty) parts.add('Categorias: $names');
    }
    if (_selectedTipos.isNotEmpty) {
      final tipos = _selectedTipos
          .map((t) => t[0].toUpperCase() + t.substring(1))
          .join(', ');
      parts.add('Tipos: $tipos');
    }
    return parts.join(' | ');
  }

  void _abrirDialogoExportacao({
    required List<TransacaoModel> transactions,
    required Map<String, double> saldosDiarios,
  }) {
    showDialog(
      context: context,
      builder: (context) => ExportarTransacoesDialog(
        transactions: transactions,
        saldosDiarios: saldosDiarios,
        currentMonth: _appliedMonth,
        filterSummary: _obterResumoFiltros(),
      ),
    );
  }

  Map<String, List<TransacaoModel>> _agruparPorDia(List<TransacaoModel> list) {
    final Map<String, List<TransacaoModel>> groups = {};
    for (final t in list) {
      final dt = t.dataCompetencia;
      final dateKey =
          '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
      (groups[dateKey] ??= []).add(t);
    }
    // Sort keys ascending
    final sortedKeys = groups.keys.toList()..sort((a, b) => a.compareTo(b));
    return Map.fromEntries(sortedKeys.map((k) => MapEntry(k, groups[k]!)));
  }

  double _calcularTotalDia(List<TransacaoModel> dayTrans, String activeUserId) {
    double total = 0.0;
    for (final t in dayTrans) {
      total += _calcularImpactoTransacao(
        t,
        activeUserId,
        _selectedContas,
        filteredCartoesIds: _selectedCartoes,
      );
    }
    return total;
  }

  Widget _buildDayFooter({required double saldoExibido}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.05),
        border: const Border(bottom: BorderSide(color: Colors.black12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'Saldo do dia: ${saldoExibido.toCurrency()}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13.0,
              color: saldoExibido >= 0
                  ? AppColors.pastelSuccess
                  : AppColors.pastelError,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionTile(TransacaoModel t, String activeUser) {
    final double valToDisplay = _mostrarDivisoes
        ? _calcularValorDivisao(t, activeUser)
        : t.valor;

    final Color valueColor = t.tipo == 'receita'
        ? AppColors.pastelSuccess
        : (t.tipo == 'transferencia'
              ? AppColors.pastelInfo
              : AppColors.pastelError);

    final IconData catIcon = AppIcons.resolve(
      t.categoria?.icone,
      fallback: Icons.monetization_on,
    );

    final String subtitleText;
    if (t.isCartaoCredito) {
      final compraDt = t.dataCompra ?? t.dataCompetencia;
      subtitleText =
          'Cartão: ${t.cartaoCredito?.nome ?? 'Cartão'} • Compra ${DateFormat('dd/MM/yyyy').format(compraDt)}';
    } else if (t.isPagamentoFatura) {
      subtitleText =
          'Pagamento de Fatura • Conta: ${t.conta?.name ?? 'Sem conta'}';
    } else if (t.tipo == 'transferencia') {
      subtitleText =
          'Transf: ${t.conta?.name ?? '?'} ➔ ${t.contaDestino?.name ?? '?'}';
    } else {
      subtitleText = 'Conta: ${t.conta?.name ?? 'Sem conta'}';
    }

    return ListTile(
      onTap: () {
        Routefly.pushNavigate(
          routePaths.capacitacao.criarEditarTransacao,
          arguments: {'lastRoute': Routefly.currentUri.path, 'transacao': t},
        );
      },
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            value: _selectedTransIds.contains(t.id),
            onChanged: (val) {
              setState(() {
                if (val == true) {
                  _selectedTransIds.add(t.id);
                } else {
                  _selectedTransIds.remove(t.id);
                }
              });
            },
          ),
          CircleAvatar(
            backgroundColor:
                t.categoria?.cor?.withValues(alpha: 0.2) ??
                AppColors.pastelInfo.withValues(alpha: 0.2),
            child: Icon(
              catIcon,
              color: t.categoria?.cor ?? AppColors.pastelInfo,
            ),
          ),
        ],
      ),
      title: Text(
        t.descricao,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(subtitleText),
          if (_mostrarDivisoes)
            Text(
              'Sua parcela (Valor Total: ${t.valor.toCurrency()})',
              style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12),
            ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              if (t.recorrencia != null)
                _buildIndicatorChip(
                  context,
                  icon: Icons.repeat,
                  label: 'Recorrente',
                  color: AppColors.secondaryLight,
                ),
              if (t.devedorContato != null)
                _buildIndicatorChip(
                  context,
                  icon: Icons.arrow_downward,
                  label: '${t.devedorContato!.nome} deve p/ você',
                  color: AppColors.primaryLight,
                ),
              if (t.credorContato != null)
                _buildIndicatorChip(
                  context,
                  icon: Icons.arrow_upward,
                  label: 'Você deve p/ ${t.credorContato!.nome}',
                  color: AppColors.tertiaryLight,
                ),
              if (_isDivididaComOutros(t, activeUser))
                _buildIndicatorChip(
                  context,
                  icon: Icons.pie_chart_outline,
                  label: _divisaoChipLabel(t),
                  color: AppColors.textSecondaryLight,
                ),
            ],
          ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            valToDisplay.toCurrency(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: valueColor,
            ),
          ),
          if (!t.isCartaoCredito) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: t.consolidada
                    ? AppColors.pastelSuccess.withValues(alpha: 0.15)
                    : AppColors.pastelWarning.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                t.consolidada ? 'Efetivada' : 'Prevista',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: t.consolidada
                      ? AppColors.pastelSuccess
                      : AppColors.pastelWarning,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _onMonthChanged(DateTime newMonth) {
    setState(() {
      _selectedMonth = newMonth;
      _isMonthChanging = true;
    });
    _persistFilters();

    _monthChangeTimer?.cancel();
    _monthChangeTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _appliedMonth = _selectedMonth;
        _isMonthChanging = false;
        FinancasController.financasFuture = Core.financasController
            .loadDocuments(selectedMonth: _appliedMonth);
      });
    });
  }

  bool _anyFilterActive() {
    return _selectedContas.isNotEmpty ||
        _selectedCartoes.isNotEmpty ||
        _selectedCategorias.isNotEmpty ||
        _selectedTipos.isNotEmpty ||
        _selectedContatos.isNotEmpty ||
        _selectedConsolidadas.isNotEmpty ||
        _mostrarDivisoes ||
        _somarAcumulado;
  }

  @override
  Widget build(BuildContext context) {
    final String activeUser = Core.loginController.currentUser?.$id ?? '';
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 750;
    final isNarrowMobile = width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finanças'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Routefly.navigate(routePaths.home);
          },
        ),
        actions: [
          if (_tabController.index == 1)
            IconButton(
              icon: Icon(
                Icons.filter_list,
                color: (isMobile ? _anyFilterActive() : _filterOpen)
                    ? Colors.blue
                    : null,
              ),
              tooltip: 'Filtros e Opções',
              onPressed: () {
                if (isMobile) {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    builder: (context) {
                      return DraggableScrollableSheet(
                        initialChildSize: 0.8,
                        maxChildSize: 0.95,
                        minChildSize: 0.5,
                        expand: false,
                        builder: (context, scrollController) {
                          return StatefulBuilder(
                            builder: (context, setStateSheet) {
                              return _buildInlineFilterPanel(
                                context,
                                setStateSheet,
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                } else {
                  setState(() {
                    _filterOpen = !_filterOpen;
                  });
                  _persistFilters();
                }
              },
            ),
        ],
      ),
      bottomNavigationBar: Material(
        color: Theme.of(context).cardColor,
        elevation: 8,
        child: SafeArea(
          child: TabBar(
            controller: _tabController,
            isScrollable: isNarrowMobile,
            tabAlignment: isNarrowMobile ? TabAlignment.start : null,
            labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            tabs: const [
              Tab(icon: Icon(Icons.insights), text: 'Dashboard'),
              Tab(icon: Icon(Icons.swap_horiz), text: 'Transações'),
              Tab(icon: Icon(Icons.account_balance_wallet), text: 'Contas'),
              Tab(icon: Icon(Icons.credit_card), text: 'Cartões'),
              Tab(icon: Icon(Icons.category), text: 'Categorias'),
              Tab(icon: Icon(Icons.people), text: 'Contatos'),
            ],
          ),
        ),
      ),
      body: FutureBuilder(
        future: FinancasController.financasFuture,
        builder: (context, snapshot) {
          return TabBarView(
            controller: _tabController,
            children: [
              // 1. Dashboard Tab
              FinancasDashboardView(
                selectedMonth: _appliedMonth,
                displayMonth: _selectedMonth,
                onMonthChanged: _onMonthChanged,
                activeUserId: activeUser,
              ),

              // 2. Transactions Tab
              Observer(
                builder: (context) {
                  final allTrans = Core.financasController.transacoesList;
                  final faturasMap = <String, FaturaModel>{
                    for (final f in Core.financasController.faturasList) f.id: f,
                  };
                  final cartoesMap = <String, CartaoCreditoModel>{
                    for (final c in Core.financasController.cartoesList) c.id: c,
                  };
                  final isSyncing = Core.financasController.isSyncing;

                  // Single-pass filter for division, account, card, category, type, and contact
                  final List<TransacaoModel> accountFilteredList = allTrans
                      .where((t) {
                        if (_mostrarDivisoes &&
                            !_participaComOutros(t, activeUser)) {
                          return false;
                        }
                        if (_selectedContas.isNotEmpty ||
                            _selectedCartoes.isNotEmpty) {
                          bool contaMatch = false;
                          if (_selectedContas.isNotEmpty) {
                            if (t.tipo == 'transferencia') {
                              final bool origemSel =
                                  t.conta != null &&
                                  _selectedContas.contains(t.conta!.id);
                              final bool destinoSel =
                                  t.contaDestino != null &&
                                  _selectedContas.contains(
                                    t.contaDestino!.id,
                                  );
                              contaMatch = origemSel || destinoSel;
                            } else {
                              contaMatch =
                                  t.conta != null &&
                                  _selectedContas.contains(t.conta!.id);
                            }
                          }
                          bool cartaoMatch = false;
                          if (_selectedCartoes.isNotEmpty) {
                            cartaoMatch =
                                t.isCartaoCredito &&
                                _selectedCartoes.contains(t.cartaoCredito!.id);
                          }
                          if (!contaMatch && !cartaoMatch) {
                            return false;
                          }
                        }
                        if (_selectedCategorias.isNotEmpty) {
                          if (t.categoria == null ||
                              !_selectedCategorias.contains(t.categoria!.id)) {
                            return false;
                          }
                        }
                        if (_selectedTipos.isNotEmpty &&
                            !_selectedTipos.contains(t.tipo)) {
                          return false;
                        }
                        if (_selectedContatos.isNotEmpty) {
                          final bool isDevedor =
                              t.devedorContato != null &&
                              _selectedContatos.contains(t.devedorContato!.id);
                          final bool isCredor =
                              t.credorContato != null &&
                              _selectedContatos.contains(t.credorContato!.id);
                          final bool isInDivisao = t.divisoes.any(
                            (d) => _selectedContatos.contains(
                              d.contatoResponsavel,
                            ),
                          );
                          if (!isDevedor && !isCredor && !isInDivisao) {
                            return false;
                          }
                        }
                        return true;
                      })
                      .toList();

                  // Single-pass filter for consolidation status, month, and description query
                  final query = _descricaoQuery.trim().toLowerCase();
                  final filteredTransList = accountFilteredList.where((t) {
                    if (_selectedConsolidadas.isNotEmpty &&
                        !_selectedConsolidadas.contains(t.consolidada)) {
                      return false;
                    }
                    return t.dataCompetencia.year == _appliedMonth.year &&
                        t.dataCompetencia.month == _appliedMonth.month &&
                        (query.isEmpty ||
                            t.descricao.toLowerCase().contains(query));
                  }).toList();

                  Widget mainContent;

                  final grouped = _agruparPorDia(filteredTransList);
                  final Map<String, double> saldosDiarios =
                      _calcularSaldosDiarios(
                        grouped,
                        accountFilteredList,
                        activeUser,
                      );

                  mainContent = Column(
                    children: [
                      SeletorMesWidget(
                        selectedMonth: _selectedMonth,
                        onMonthChanged: _onMonthChanged,
                        onExportPressed: () => _abrirDialogoExportacao(
                          transactions: filteredTransList,
                          saldosDiarios: saldosDiarios,
                        ),
                      ),
                      if (isSyncing)
                        const LinearProgressIndicator(minHeight: 2),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 4.0,
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _selectedTransIds.isEmpty
                                  ? false
                                  : (_selectedTransIds.length ==
                                            filteredTransList.length
                                        ? true
                                        : null),
                              tristate: true,
                              onChanged: (val) {
                                setState(() {
                                  if (val == true) {
                                    _selectedTransIds.addAll(
                                      filteredTransList.map((t) => t.id),
                                    );
                                  } else {
                                    _selectedTransIds.clear();
                                  }
                                });
                              },
                            ),
                            const Text(
                              'Selecionar tudo',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12.0,
                                ),
                                child: TextField(
                                  controller: _descricaoFilterController,
                                  decoration: const InputDecoration(
                                    hintText: 'Filtrar por descrição...',
                                    prefixIcon: Icon(Icons.search, size: 18),
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(8),
                                      ),
                                    ),
                                  ),
                                  onChanged: (val) {
                                    setState(() {
                                      _descricaoQuery = val;
                                    });
                                    _persistFilters();
                                  },
                                ),
                              ),
                            ),
                            if (_selectedTransIds.isNotEmpty)
                              Text(
                                '${_selectedTransIds.length} selecionadas',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueGrey,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Stack(
                          children: [
                            if (filteredTransList.isEmpty) ...[
                              if (snapshot.connectionState ==
                                      ConnectionState.waiting ||
                                  _isMonthChanging ||
                                  isSyncing)
                                const Center(child: CircularProgressIndicator())
                              else
                                const Center(
                                  child: Text('Nenhuma transação encontrada.'),
                                ),
                            ] else
                              Scrollbar(
                                controller: _transacoesScrollController,
                                thumbVisibility: true,
                                interactive: true,
                                child: CustomScrollView(
                                  controller: _transacoesScrollController,
                                  slivers: [
                                    for (final dateKey in grouped.keys)
                                      Builder(
                                        builder: (context) {
                                          final dayAgrupado =
                                              CartaoFaturaService.agruparTransacoesDiaComFaturas(
                                                dayTransactions:
                                                    grouped[dateKey]!,
                                                faturasById: faturasMap,
                                                cartoesById: cartoesMap,
                                                query: _descricaoQuery,
                                                selectedContaIds:
                                                    _selectedContas,
                                                selectedCartaoIds:
                                                    _selectedCartoes,
                                                incluirPagamentosFatura:
                                                    _selectedTipos.contains(
                                                      TipoTransacao
                                                          .pagamentoFatura
                                                          .value,
                                                    ),
                                              );
                                          return SliverMainAxisGroup(
                                            slivers: [
                                              SliverPersistentHeader(
                                                pinned: true,
                                                delegate: _DayHeaderDelegate(
                                                  DateFormat(
                                                    "dd 'de' MMMM, yyyy",
                                                    'pt_BR',
                                                  ).format(
                                                    DateTime.parse(dateKey),
                                                  ),
                                                ),
                                              ),
                                              if (dayAgrupado
                                                  .gruposFatura
                                                  .isNotEmpty)
                                                SliverList(
                                                  delegate: SliverChildBuilderDelegate(
                                                    (context, index) {
                                                      final grupo = dayAgrupado
                                                          .gruposFatura[index];
                                                      final bool expanded =
                                                          grupo.autoExpandir ||
                                                          _expandedFaturaKeys
                                                              .contains(
                                                                grupo.groupKey,
                                                              );
                                                      return FaturaColapsadaTile(
                                                        grupo: grupo,
                                                        isExpanded: expanded,
                                                        onToggleExpand: () {
                                                          setState(() {
                                                            if (_expandedFaturaKeys
                                                                .contains(
                                                                  grupo
                                                                      .groupKey,
                                                                )) {
                                                              _expandedFaturaKeys
                                                                  .remove(
                                                                    grupo
                                                                        .groupKey,
                                                                  );
                                                            } else {
                                                              _expandedFaturaKeys
                                                                  .add(
                                                                    grupo
                                                                        .groupKey,
                                                                  );
                                                            }
                                                          });
                                                        },
                                                        onPagarFatura: () {
                                                          final card =
                                                              grupo.cartao;
                                                          if (card != null) {
                                                            _openCartaoFaturaModal(
                                                              card,
                                                              initialMonth: DateTime(
                                                                grupo
                                                                    .fatura
                                                                    .ano,
                                                                grupo
                                                                    .fatura
                                                                    .mes,
                                                              ),
                                                            );
                                                          }
                                                        },
                                                        onAbrirModalFatura: () {
                                                          final card =
                                                              grupo.cartao;
                                                          if (card != null) {
                                                            _openCartaoFaturaModal(
                                                              card,
                                                              initialMonth: DateTime(
                                                                grupo
                                                                    .fatura
                                                                    .ano,
                                                                grupo
                                                                    .fatura
                                                                    .mes,
                                                              ),
                                                            );
                                                          }
                                                        },
                                                        itemBuilder: (tx) =>
                                                            _buildTransactionTile(
                                                              tx,
                                                              activeUser,
                                                            ),
                                                      );
                                                    },
                                                    childCount: dayAgrupado
                                                        .gruposFatura
                                                        .length,
                                                  ),
                                                ),
                                              SliverList(
                                                delegate:
                                                    SliverChildBuilderDelegate(
                                                      (context, index) {
                                                        final t = dayAgrupado
                                                            .transacoesAvulsas[index];
                                                        return _buildTransactionTile(
                                                          t,
                                                          activeUser,
                                                        );
                                                      },
                                                      childCount: dayAgrupado
                                                          .transacoesAvulsas
                                                          .length,
                                                    ),
                                              ),
                                              SliverToBoxAdapter(
                                                child: _buildDayFooter(
                                                  saldoExibido:
                                                      saldosDiarios[dateKey] ??
                                                      0.0,
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    const SliverPadding(
                                      padding: EdgeInsets.only(bottom: 80.0),
                                    ),
                                  ],
                                ),
                              ),

                            if (_isMonthChanging)
                              ColoredBox(
                                color: Colors.black.withValues(alpha: 0.3),
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );

                  return Row(
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            mainContent,
                            if (_selectedTransIds.isNotEmpty)
                              Positioned(
                                bottom: 16,
                                left: 16,
                                right: 88,
                                child: _buildBatchActionsBar(context),
                              ),
                          ],
                        ),
                      ),
                      if (_filterOpen && !isMobile)
                        Material(
                          color: Theme.of(context).cardColor,
                          child: Container(
                            width: 300,
                            decoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(
                                  color: Colors.grey.withValues(alpha: 0.2),
                                ),
                              ),
                            ),
                            child: _buildInlineFilterPanel(context),
                          ),
                        ),
                    ],
                  );
                },
              ),

              // 3. Accounts Tab
              Observer(
                builder: (context) {
                  final accounts = Core.financasController.contasList;
                  if (accounts.isEmpty) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return const Center(
                      child: Text('Nenhuma conta cadastrada.'),
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.only(
                      left: 16.0,
                      right: 16.0,
                      top: 16.0,
                      bottom: 80.0,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.4,
                        ),
                    itemCount: accounts.length,
                    itemBuilder: (context, index) {
                      final c = accounts[index];
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          onTap: () {
                            Routefly.pushNavigate(
                              routePaths.capacitacao.criarEditarConta,
                              arguments: {
                                'lastRoute': Routefly.currentUri.path,
                                'conta': c,
                              },
                            );
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  c.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Saldo Atual',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      c.saldoAtual.toCurrency(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

              // 4. Credit Cards Tab
              _buildCartoesTab(context, snapshot),

              // 5. Categories Tab
              Observer(
                builder: (context) {
                  final categories = Core.financasController.categoriasList;
                  if (categories.isEmpty) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return const Center(
                      child: Text('Nenhuma categoria cadastrada.'),
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.only(
                      left: 16.0,
                      right: 16.0,
                      top: 16.0,
                      bottom: 80.0,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 180,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.5,
                        ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final IconData icon = AppIcons.resolve(cat.icone);

                      return Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color:
                                cat.cor?.withValues(alpha: 0.3) ??
                                Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: InkWell(
                          onTap: () {
                            Routefly.pushNavigate(
                              routePaths
                                  .capacitacao
                                  .criarEditarCategoriaTransacao,
                              arguments: {
                                'lastRoute': Routefly.currentUri.path,
                                'categoria': cat,
                              },
                            );
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      cat.cor?.withValues(alpha: 0.15) ??
                                      AppColors.primaryLight.withValues(
                                        alpha: 0.15,
                                      ),
                                  child: Icon(
                                    icon,
                                    color: cat.cor ?? AppColors.primaryLight,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  cat.name,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              // 5. Contacts Tab
              Observer(
                builder: (context) {
                  final contatos = Core.financasController.contatosList;
                  if (contatos.isEmpty) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return const Center(
                      child: Text('Nenhum contato cadastrado.'),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 80.0),
                    itemCount: contatos.length,
                    itemBuilder: (context, index) {
                      final c = contatos[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.1),
                            child: Text(
                              c.nome.isNotEmpty
                                  ? c.nome.substring(0, 1).toUpperCase()
                                  : '?',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                          title: Text(
                            c.nome,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${c.email ?? 'Sem email'} • ${c.telefone ?? 'Sem telefone'}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              Routefly.pushNavigate(
                                routePaths.capacitacao.criarEditarContato,
                                arguments: {
                                  'lastRoute': Routefly.currentUri.path,
                                  'contato': c,
                                },
                              );
                            },
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          );
        },
      ),
      floatingActionButtonLocation: ExpandableFab.location,
      floatingActionButton: ExpandableFab(
        key: _key,
        distance: 240,
        children: [
          FloatingActionButton.extended(
            heroTag: 'financas_transacao_fab',
            tooltip: 'Nova Transação',
            label: const Text('Transação'),
            icon: const Icon(Icons.swap_horiz),
            onPressed: () {
              _closeFab();
              Routefly.pushNavigate(
                routePaths.capacitacao.criarEditarTransacao,
                arguments: Routefly.currentUri.path,
              );
            },
          ),
          FloatingActionButton.extended(
            heroTag: 'financas_conta_fab',
            tooltip: 'Nova Conta',
            label: const Text('Conta'),
            icon: const Icon(Icons.account_balance_wallet),
            onPressed: () {
              _closeFab();
              Routefly.pushNavigate(
                routePaths.capacitacao.criarEditarConta,
                arguments: Routefly.currentUri.path,
              );
            },
          ),
          FloatingActionButton.extended(
            heroTag: 'financas_cartao_fab',
            tooltip: 'Novo Cartão',
            label: const Text('Cartão'),
            icon: const Icon(Icons.credit_card),
            onPressed: () {
              _closeFab();
              Routefly.pushNavigate(
                routePaths.capacitacao.criarEditarCartao,
                arguments: Routefly.currentUri.path,
              );
            },
          ),
          FloatingActionButton.extended(
            heroTag: 'financas_categoria_fab',
            tooltip: 'Nova Categoria',
            label: const Text('Categoria'),
            icon: const Icon(Icons.category),
            onPressed: () {
              _closeFab();
              Routefly.pushNavigate(
                routePaths.capacitacao.criarEditarCategoriaTransacao,
                arguments: Routefly.currentUri.path,
              );
            },
          ),
          FloatingActionButton.extended(
            heroTag: 'financas_contato_fab',
            tooltip: 'Novo Contato',
            label: const Text('Contato'),
            icon: const Icon(Icons.person_add),
            onPressed: () {
              _closeFab();
              Routefly.pushNavigate(
                routePaths.capacitacao.criarEditarContato,
                arguments: Routefly.currentUri.path,
              );
            },
          ),
        ],
      ),
    );
  }

  double _calcularImpactoTransacao(
    TransacaoModel t,
    String activeUserId,
    Set<String> filteredContasIds, {
    Set<String> filteredCartoesIds = const {},
  }) {
    final double val = _mostrarDivisoes
        ? _calcularValorDivisao(t, activeUserId)
        : t.valor;

    if (t.tipo == 'receita') {
      return val;
    } else if (t.tipo == 'despesa') {
      return -val;
    } else if (t.isPagamentoFatura) {
      if (_mostrarDivisoes || filteredContasIds.isEmpty) {
        return 0.0;
      }
      final bool contaSel =
          t.conta != null && filteredContasIds.contains(t.conta!.id);
      final String? pagCartaoId =
          (t.cartaoCredito != null && t.cartaoCredito!.id.isNotEmpty)
          ? t.cartaoCredito!.id
          : (t.fatura != null && t.fatura!.cartaoId.isNotEmpty
                ? t.fatura!.cartaoId
                : null);
      final bool cartaoSel =
          pagCartaoId != null && filteredCartoesIds.contains(pagCartaoId);
      // Como transferência interna: neutro quando conta pagadora e cartão estão ambos selecionados.
      if (contaSel && !cartaoSel) {
        return -val;
      }
      return 0.0;
    } else if (t.tipo == 'transferencia') {
      if (_mostrarDivisoes) {
        return 0.0;
      }
      if (filteredContasIds.isEmpty) {
        return 0.0;
      }
      final bool origemSel =
          t.conta != null && filteredContasIds.contains(t.conta!.id);
      final bool destinoSel =
          t.contaDestino != null &&
          filteredContasIds.contains(t.contaDestino!.id);

      if (origemSel && !destinoSel) {
        return -val;
      } else if (destinoSel && !origemSel) {
        return val;
      }
    }
    return 0.0;
  }

  bool _isDivididaComOutros(TransacaoModel t, String activeUserId) {
    if (t.divisoes.isEmpty) return false;
    return t.divisoes.any((div) {
      final contact = Core.financasController.contatosList.firstWhere(
        (c) => c.id == div.contatoResponsavel,
        orElse: () => ContatoModel(id: '', ownerId: '', nome: ''),
      );
      return contact.userId != activeUserId;
    });
  }

  bool _participaComOutros(TransacaoModel t, String activeUserId) {
    if (t.divisoes.isEmpty) return false;
    bool userIn = false;
    bool otherIn = false;
    for (final div in t.divisoes) {
      final contact = Core.financasController.contatosList.firstWhere(
        (c) => c.id == div.contatoResponsavel,
        orElse: () => ContatoModel(id: '', ownerId: '', nome: ''),
      );
      if (contact.userId == activeUserId) {
        userIn = true;
      } else {
        otherIn = true;
      }
    }
    return userIn && otherIn;
  }

  double _calcularSaldoAcumuladoAnterior(
    List<TransacaoModel> allTrans,
    String activeUserId,
    Set<String> filteredContasIds, {
    Set<String> filteredCartoesIds = const {},
  }) {
    final firstDayOfSelectedMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month,
    );
    double total = 0.0;
    for (final t in allTrans) {
      if (t.dataCompetencia.isBefore(firstDayOfSelectedMonth)) {
        if (filteredContasIds.isNotEmpty || filteredCartoesIds.isNotEmpty) {
          bool contaSel = false;
          if (filteredContasIds.isNotEmpty) {
            if (t.tipo == 'transferencia') {
              final bool origemSel =
                  t.conta != null && filteredContasIds.contains(t.conta!.id);
              final bool destinoSel =
                  t.contaDestino != null &&
                  filteredContasIds.contains(t.contaDestino!.id);
              contaSel = origemSel || destinoSel;
            } else {
              contaSel =
                  t.conta != null && filteredContasIds.contains(t.conta!.id);
            }
          }
          final bool cartaoSel =
              filteredCartoesIds.isNotEmpty &&
              t.isCartaoCredito &&
              filteredCartoesIds.contains(t.cartaoCredito!.id);
          if (!contaSel && !cartaoSel) continue;
        }
        total += _calcularImpactoTransacao(
          t,
          activeUserId,
          filteredContasIds,
          filteredCartoesIds: filteredCartoesIds,
        );
      }
    }
    return total;
  }

  Map<String, double> _calcularSaldosDiarios(
    Map<String, List<TransacaoModel>> grouped,
    List<TransacaoModel> allTrans,
    String activeUserId,
  ) {
    final Map<String, double> saldos = {};
    final double acumuladoAnterior = _somarAcumulado
        ? _calcularSaldoAcumuladoAnterior(
            allTrans,
            activeUserId,
            _selectedContas,
            filteredCartoesIds: _selectedCartoes,
          )
        : 0.0;

    // Sort keys ascending (chronological order)
    final List<String> sortedDateKeys = grouped.keys.toList()
      ..sort((a, b) => a.compareTo(b));

    double running = acumuladoAnterior;
    for (final dateKey in sortedDateKeys) {
      final dayTrans = grouped[dateKey]!;
      final double dayNet = _calcularTotalDia(dayTrans, activeUserId);
      running += dayNet;
      saldos[dateKey] = running;
    }

    return saldos;
  }

  Widget _buildBatchActionsBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedTxs = Core.financasController.transacoesList
        .where((t) => _selectedTransIds.contains(t.id))
        .toList();
    final bool allSelectedAreCard =
        selectedTxs.isNotEmpty && selectedTxs.every((t) => t.isCartaoCredito);
    final bool anyCardSelected = selectedTxs.any((t) => t.isCartaoCredito);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: Theme.of(context).colorScheme.secondary
                .withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
        color: isDark ? Colors.grey[900] : Colors.blueGrey[900],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary
                        .withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_selectedTransIds.length} selecionadas',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.secondary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!allSelectedAreCard) ...[
                        _buildBatchActionButton(
                          tooltip: 'Efetivar (Consolidar)',
                          icon: Icons.check_circle_outline,
                          color: AppColors.pastelSuccess,
                          onPressed: () =>
                              _executeBatchUpdate('consolidar', true),
                        ),
                        const SizedBox(width: 8),
                        _buildBatchActionButton(
                          tooltip: 'Desconsolidar (Tornar Prevista)',
                          icon: Icons.pending_actions,
                          color: AppColors.pastelWarning,
                          onPressed: () =>
                              _executeBatchUpdate('consolidar', false),
                        ),
                        const SizedBox(width: 8),
                      ],
                      _buildBatchActionButton(
                        tooltip: anyCardSelected
                            ? 'Trocar Data da Compra'
                            : 'Trocar Data',
                        icon: Icons.calendar_month,
                        color: AppColors.pastelInfo,
                        onPressed: () => _selectBatchDate(context),
                      ),
                      const SizedBox(width: 8),
                      _buildBatchActionButton(
                        tooltip: 'Trocar Conta',
                        icon: Icons.account_balance_wallet,
                        color: AppColors.secondaryLight,
                        onPressed: () => _selectBatchConta(context),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        height: 24,
                        width: 1.5,
                        color: AppColors.borderDark,
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: 'Limpar Seleção',
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.surfaceLight,
                        ),
                        onPressed: () {
                          setState(() {
                            _selectedTransIds.clear();
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBatchActionButton({
    required String tooltip,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: color),
        onPressed: onPressed,
      ),
    );
  }

  Future<void> _executeBatchUpdate(String action, dynamic value) async {
    bool hasRecurrente = false;
    for (final id in _selectedTransIds) {
      final matches = Core.financasController.transacoesList.where(
        (trans) => trans.id == id,
      );
      if (matches.isNotEmpty) {
        final t = matches.first;
        if (t.recorrencia != null) {
          hasRecurrente = true;
          break;
        }
      }
    }

    String recurrenceOption = 'only_current';

    if (hasRecurrente) {
      final String? selectedOpt = await showDialog<String>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Atualizar recorrências'),
            content: const Text(
              'Algumas transações selecionadas possuem recorrência. Como deseja aplicar a alteração?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop('only_current'),
                child: const Text('Apenas selecionadas'),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pop('current_and_future'),
                child: const Text('Selecionadas e futuras'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop('all'),
                child: const Text('Todas as recorrências'),
              ),
            ],
          );
        },
      );
      if (selectedOpt == null) return;
      recurrenceOption = selectedOpt;
    }

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final success = await Core.financasController.batchUpdateTransactions(
      transIds: _selectedTransIds.toList(),
      action: action,
      newValue: value,
      recurrenceOption: recurrenceOption,
    );

    if (!mounted) return;

    Navigator.of(context).pop();

    if (success) {
      setState(() {
        _selectedTransIds.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transações atualizadas com sucesso!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao atualizar transações.')),
      );
    }
  }

  Future<void> _selectBatchDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      if (!mounted) return;
      await _executeBatchUpdate('dataCompetencia', picked);
    }
  }

  Future<void> _selectBatchConta(BuildContext context) async {
    final accounts = Core.financasController.contasList;
    if (accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nenhuma conta cadastrada.')),
      );
      return;
    }

    final String? pickedContaId = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Selecione a Conta'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: accounts.length,
              itemBuilder: (context, index) {
                final conta = accounts[index];
                return ListTile(
                  title: Text(conta.name),
                  subtitle: Text('Saldo: ${conta.saldoAtual.toCurrency()}'),
                  onTap: () {
                    Navigator.of(context).pop(conta.id);
                  },
                );
              },
            ),
          ),
        );
      },
    );

    if (pickedContaId != null) {
      if (!mounted) return;
      await _executeBatchUpdate('conta', pickedContaId);
    }
  }

  Widget _buildInlineFilterPanel(
    BuildContext context, [
    StateSetter? setStateSheet,
  ]) {
    void update(VoidCallback fn) {
      setState(fn);
      setStateSheet?.call(fn);
      _persistFilters();
    }

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
            child: Text(
              'Filtros e Opções',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView(
              children: [
                SwitchListTile(
                  title: const Text('Ver transações que participo em divisões'),
                  value: _mostrarDivisoes,
                  onChanged: (val) {
                    update(() {
                      _mostrarDivisoes = val;
                    });
                  },
                ),
                SwitchListTile(
                  title: const Text('Somar saldo acumulado dos meses passados'),
                  value: _somarAcumulado,
                  onChanged: (val) {
                    update(() {
                      _somarAcumulado = val;
                    });
                  },
                ),
                const Divider(),
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Text(
                    'Filtrar por Conta(s)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Observer(
                  builder: (context) {
                    final accounts = Core.financasController.contasList;
                    if (accounts.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text('Nenhuma conta cadastrada para filtrar.'),
                      );
                    }
                    return Column(
                      children: accounts.map((account) {
                        final isChecked = _selectedContas.contains(account.id);
                        return CheckboxListTile(
                          title: Text(account.name),
                          subtitle: Text(
                            'Saldo: ${account.saldoAtual.toCurrency()}',
                          ),
                          value: isChecked,
                          onChanged: (val) {
                            update(() {
                              if (val == true) {
                                _selectedContas.add(account.id);
                              } else {
                                _selectedContas.remove(account.id);
                              }
                            });
                          },
                        );
                      }).toList(),
                    );
                  },
                ),
                const Divider(),
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Text(
                    'Filtrar por Cartão(ões)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Observer(
                  builder: (context) {
                    final cartoes = Core.financasController.cartoesList;
                    if (cartoes.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text('Nenhum cartão cadastrado para filtrar.'),
                      );
                    }
                    return Column(
                      children: cartoes.map((cartao) {
                        final isChecked = _selectedCartoes.contains(cartao.id);
                        return CheckboxListTile(
                          title: Text(cartao.nome),
                          subtitle: Text('Vence dia ${cartao.diaVencimento}'),
                          value: isChecked,
                          onChanged: (val) {
                            update(() {
                              if (val == true) {
                                _selectedCartoes.add(cartao.id);
                              } else {
                                _selectedCartoes.remove(cartao.id);
                              }
                            });
                          },
                        );
                      }).toList(),
                    );
                  },
                ),
                const Divider(),
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Text(
                    'Filtrar por Tipo(s)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                CheckboxListTile(
                  title: const Text('Receita'),
                  value: _selectedTipos.contains('receita'),
                  onChanged: (val) {
                    update(() {
                      if (val == true) {
                        _selectedTipos.add('receita');
                      } else {
                        _selectedTipos.remove('receita');
                      }
                    });
                  },
                ),
                CheckboxListTile(
                  title: const Text('Despesa'),
                  value: _selectedTipos.contains('despesa'),
                  onChanged: (val) {
                    update(() {
                      if (val == true) {
                        _selectedTipos.add('despesa');
                      } else {
                        _selectedTipos.remove('despesa');
                      }
                    });
                  },
                ),
                CheckboxListTile(
                  title: const Text('Transferência'),
                  value: _selectedTipos.contains('transferencia'),
                  onChanged: (val) {
                    update(() {
                      if (val == true) {
                        _selectedTipos.add('transferencia');
                      } else {
                        _selectedTipos.remove('transferencia');
                      }
                    });
                  },
                ),
                const Divider(),
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Text(
                    'Filtrar por Status (Consolidação)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                CheckboxListTile(
                  title: const Text('Efetivadas (Consolidadas)'),
                  value: _selectedConsolidadas.contains(true),
                  onChanged: (val) {
                    update(() {
                      if (val == true) {
                        _selectedConsolidadas.add(true);
                      } else {
                        _selectedConsolidadas.remove(true);
                      }
                    });
                  },
                ),
                CheckboxListTile(
                  title: const Text('Previstas (Não consolidadas)'),
                  value: _selectedConsolidadas.contains(false),
                  onChanged: (val) {
                    update(() {
                      if (val == true) {
                        _selectedConsolidadas.add(false);
                      } else {
                        _selectedConsolidadas.remove(false);
                      }
                    });
                  },
                ),
                const Divider(),
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Text(
                    'Filtrar por Categoria(s)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Observer(
                  builder: (context) {
                    final categories = Core.financasController.categoriasList;
                    if (categories.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text('Nenhuma categoria cadastrada.'),
                      );
                    }
                    return Column(
                      children: categories.map((cat) {
                        final isChecked = _selectedCategorias.contains(cat.id);
                        return CheckboxListTile(
                          title: Row(
                            children: [
                              Icon(
                                AppIcons.resolve(cat.icone),
                                color: cat.cor,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(cat.name),
                            ],
                          ),
                          value: isChecked,
                          onChanged: (val) {
                            update(() {
                              if (val == true) {
                                _selectedCategorias.add(cat.id);
                              } else {
                                _selectedCategorias.remove(cat.id);
                              }
                            });
                          },
                        );
                      }).toList(),
                    );
                  },
                ),
                const Divider(),
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Text(
                    'Filtrar por Contato(s)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Observer(
                  builder: (context) {
                    final contacts = Core.financasController.contatosList;
                    if (contacts.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text('Nenhum contato cadastrado.'),
                      );
                    }
                    return Column(
                      children: contacts.map((contact) {
                        final isChecked = _selectedContatos.contains(
                          contact.id,
                        );
                        return CheckboxListTile(
                          title: Text(contact.nome),
                          value: isChecked,
                          onChanged: (val) {
                            update(() {
                              if (val == true) {
                                _selectedContatos.add(contact.id);
                              } else {
                                _selectedContatos.remove(contact.id);
                              }
                            });
                          },
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: OutlinedButton(
              onPressed: () {
                update(() {
                  _selectedContas.clear();
                  _selectedCartoes.clear();
                  _selectedCategorias.clear();
                  _selectedTipos.clear();
                  _selectedContatos.clear();
                  _selectedConsolidadas.clear();
                  _mostrarDivisoes = false;
                  _somarAcumulado = false;
                  _descricaoQuery = '';
                  _descricaoFilterController.clear();
                });
              },
              child: const Text('Limpar Filtros'),
            ),
          ),
        ],
      ),
    );
  }

  void _openCartaoFaturaModal(
    CartaoCreditoModel cartao, {
    DateTime? initialMonth,
  }) {
    CartaoFaturaModal.show(
      context,
      cartao: cartao,
      initialMonth: initialMonth ?? _appliedMonth,
      onEditCartao: () {
        Navigator.of(context).pop();
        Routefly.pushNavigate(
          routePaths.capacitacao.criarEditarCartao,
          arguments: {
            'lastRoute': Routefly.currentUri.path,
            'cartao': cartao,
          },
        );
      },
      onNovaCompra: (fatura) {
        Navigator.of(context).pop();
        Routefly.pushNavigate(
          routePaths.capacitacao.criarEditarTransacao,
          arguments: {
            'lastRoute': Routefly.currentUri.path,
            'cartaoCredito': cartao,
            'fatura': fatura,
          },
        );
      },
      onEditTransacao: (tx) {
        Navigator.of(context).pop();
        Routefly.pushNavigate(
          routePaths.capacitacao.criarEditarTransacao,
          arguments: {
            'lastRoute': Routefly.currentUri.path,
            'transacao': tx,
          },
        );
      },
    );
  }

  ({Color bg, Color border, Color fg}) _cardStatusColors(
    StatusFatura status,
    bool isDark,
  ) {
    switch (status) {
      case StatusFatura.paga:
        return (
          bg: AppColors.pastelSuccessContainer,
          border: AppColors.pastelSuccess,
          fg: AppColors.onPastelSuccessContainer,
        );
      case StatusFatura.parcial:
        return (
          bg: AppColors.pastelWarningContainer,
          border: AppColors.pastelWarning,
          fg: AppColors.onPastelWarningContainer,
        );
      case StatusFatura.fechada:
        return (
          bg: AppColors.pastelInfoContainer,
          border: AppColors.pastelInfo,
          fg: AppColors.onPastelInfoContainer,
        );
      case StatusFatura.aberta:
        return (
          bg: isDark
              ? AppColors.secondaryContainerDark
              : AppColors.secondaryContainerLight,
          border: isDark ? AppColors.secondaryDark : AppColors.secondaryLight,
          fg: isDark
              ? AppColors.onSecondaryContainerDark
              : AppColors.onSecondaryContainerLight,
        );
    }
  }

  Widget _buildCartoesTab(
    BuildContext context,
    AsyncSnapshot<dynamic> snapshot,
  ) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return Observer(
      builder: (context) {
        final cartoes = Core.financasController.cartoesList.toList()
          ..sort((a, b) {
            if (a.arquivado != b.arquivado) {
              return a.arquivado ? 1 : -1;
            }
            return a.nome.toLowerCase().compareTo(b.nome.toLowerCase());
          });
        final faturas = Core.financasController.faturasList.toList();
        final allTransacoes = Core.financasController.transacoesList.toList();
        final bool isSyncing = Core.financasController.isSyncing;

        final Widget bodyContent;
        if (cartoes.isEmpty) {
          if (snapshot.connectionState == ConnectionState.waiting ||
              isSyncing) {
            bodyContent = const Center(child: CircularProgressIndicator());
          } else {
            bodyContent = Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.credit_card_off_outlined,
                      size: 48,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                    const SizedBox(height: AppSpacing.mdSm),
                    Text(
                      'Nenhum cartão de crédito cadastrado.',
                      style: textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ElevatedButton.icon(
                      onPressed: () {
                        Routefly.pushNavigate(
                          routePaths.capacitacao.criarEditarCartao,
                          arguments: Routefly.currentUri.path,
                        );
                      },
                      icon: const Icon(Icons.add_card_rounded),
                      label: const Text('Cadastrar Cartão'),
                    ),
                  ],
                ),
              ),
            );
          }
        } else {
          bodyContent = GridView.builder(
            padding: const EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              top: AppSpacing.md,
              bottom: 80.0,
            ),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 480,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
              mainAxisExtent: 204,
            ),
            itemCount: cartoes.length,
            itemBuilder: (context, index) {
            final card = cartoes[index];
            final Color cardAccent = card.cor ?? AppColors.primaryLight;
            final matchingFaturas = faturas.where(
              (f) =>
                  f.cartaoId == card.id &&
                  f.ano == _appliedMonth.year &&
                  f.mes == _appliedMonth.month,
            );
            final cardMonthTxs = allTransacoes.where(
              (t) =>
                  t.cartaoCredito?.id == card.id &&
                  ((t.dataCompetencia.year == _appliedMonth.year &&
                          t.dataCompetencia.month == _appliedMonth.month) ||
                      (t.fatura?.ano == _appliedMonth.year &&
                          t.fatura?.mes == _appliedMonth.month)),
            ).toList();

            FaturaModel? faturaAtual = matchingFaturas.isNotEmpty
                ? matchingFaturas.first
                : null;
            if (faturaAtual == null && cardMonthTxs.isNotEmpty) {
              for (final t in cardMonthTxs) {
                final txFat = t.fatura;
                if (txFat != null && txFat.id.isNotEmpty) {
                  final byId = faturas.where((f) => f.id == txFat.id);
                  faturaAtual = byId.isNotEmpty
                      ? byId.first.copyWith(cartaoId: card.id)
                      : txFat.copyWith(cartaoId: card.id);
                  break;
                }
              }
            }
            if (cardMonthTxs.isNotEmpty &&
                (faturaAtual == null ||
                    (faturaAtual.valorTotal == 0 &&
                        faturaAtual.valorPago == 0))) {
              final ciclo = CartaoFaturaService.calcularDatasCiclo(
                cartao: card,
                ano: _appliedMonth.year,
                mes: _appliedMonth.month,
              );
              final base =
                  faturaAtual ??
                  FaturaModel(
                    id: 'virtual_${card.id}_${_appliedMonth.year}_${_appliedMonth.month}',
                    userId: card.userId,
                    cartaoId: card.id,
                    ano: _appliedMonth.year,
                    mes: _appliedMonth.month,
                    dataFechamento: ciclo.dataFechamento,
                    dataVencimento: ciclo.dataVencimento,
                  );
              faturaAtual = CartaoFaturaService.recalcularFatura(
                fatura: base,
                transacoes: cardMonthTxs,
              );
            }
            final double faturaTotal = faturaAtual?.valorTotal ?? 0.0;
            final double faturaPago = faturaAtual?.valorPago ?? 0.0;
            final StatusFatura faturaStatus =
                faturaAtual?.statusEnum ?? StatusFatura.aberta;
            final badgeColors = _cardStatusColors(faturaStatus, isDark);

            final double? limite = card.limite;
            final double usadoCalculado =
                CartaoFaturaService.calcularLimiteUtilizado(
                  cartaoId: card.id,
                  faturas: faturas,
                );
            final double usado =
                (usadoCalculado == 0 && (faturaAtual?.valorRestante ?? 0) > 0)
                ? faturaAtual!.valorRestante
                : usadoCalculado;
            final double limitProgress = (limite != null && limite > 0)
                ? (usado / limite).clamp(0.0, 1.0)
                : 0.0;

            return Container(
              decoration: AppDecorations.card(
                isDark: isDark,
                borderRadius: AppRadius.roundedLg,
                shadows: AppShadows.soft,
              ),
              child: InkWell(
                borderRadius: AppRadius.roundedLg,
                onTap: () => _openCartaoFaturaModal(card),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: cardAccent.withValues(alpha: 0.25),
                              borderRadius: AppRadius.roundedMd,
                            ),
                            child: Icon(
                              Icons.credit_card_rounded,
                              size: 20,
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  card.nome,
                                  style: textTheme.titleMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  card.arquivado
                                      ? 'Arquivado • Vence dia ${card.diaVencimento}'
                                      : 'Vence dia ${card.diaVencimento}',
                                  style: textTheme.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: AppDecorations.badge(
                              backgroundColor: badgeColors.bg,
                              borderColor: badgeColors.border,
                            ),
                            child: Text(
                              faturaStatus.label,
                              style: textTheme.labelSmall?.copyWith(
                                color: badgeColors.fg,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Fatura ${DateFormat('MM/yyyy').format(_appliedMonth)}',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  faturaTotal.toCurrency(),
                                  style: textTheme.titleLarge,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (faturaPago > 0) ...[
                                const SizedBox(width: AppSpacing.xs),
                                Flexible(
                                  child: Text(
                                    'Pago ${faturaPago.toCurrency()}',
                                    style: textTheme.labelSmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      if (limite != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: AppRadius.roundedFull,
                              child: LinearProgressIndicator(
                                value: limitProgress,
                                minHeight: 6,
                                backgroundColor: isDark
                                    ? AppColors.borderDark
                                    : AppColors.borderLight,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  limitProgress > 0.9
                                      ? AppColors.pastelError
                                      : cardAccent,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Disponível: ${(limite - usado).toCurrency()} de ${limite.toCurrency()}',
                              style: textTheme.labelSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        )
                      else
                        Text(
                          'Sem limite configurado',
                          style: textTheme.labelSmall,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
          );
        }

        return Column(
          children: [
            SeletorMesWidget(
              selectedMonth: _selectedMonth,
              onMonthChanged: _onMonthChanged,
            ),
            if (isSyncing || _isMonthChanging)
              const LinearProgressIndicator(minHeight: 2),
            Expanded(child: bodyContent),
          ],
        );
      },
    );
  }

  Widget _buildIndicatorChip(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: isDark ? color.withValues(alpha: 0.9) : color,
            ),
          ),
        ],
      ),
    );
  }
}
