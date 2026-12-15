import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/app/capacitacao/financas/services/cartao_fatura_service.dart';
import 'package:ppvdigital/core.dart';
import 'package:ppvdigital/design_system/design_system.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/contato_model.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';
import 'package:ppvdigital/routes.g.dart';
import 'package:ppvdigital/util.dart';
import 'package:routefly/routefly.dart';

enum ModoParticipacao { individual, dividir, devedorCredor }

enum RelacaoContato { meDeve, euDevo }

Route routeBuilder(BuildContext context, RouteSettings settings) {
  final args = settings.arguments;
  String? lastRoute;
  TransacaoModel? editingItem;
  CartaoCreditoModel? initialCartaoCredito;
  FaturaModel? initialFatura;

  if (args is String) {
    lastRoute = args;
  } else if (args is Map) {
    lastRoute = args['lastRoute'] as String?;
    editingItem = args['transacao'] as TransacaoModel?;
    initialCartaoCredito = args['cartaoCredito'] as CartaoCreditoModel?;
    initialFatura = args['fatura'] as FaturaModel?;
  }
  lastRoute ??= routePaths.capacitacao.financas;

  return DialogRoute(
    context: context,
    settings: settings,
    builder: (context) => PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (lastRoute != null) {
          Routefly.navigate(lastRoute);
        }
      },
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 550),
          child: CriarEditarTransacaoPage(
            editingItem: editingItem,
            lastRoute: lastRoute,
            initialCartaoCredito: initialCartaoCredito,
            initialFatura: initialFatura,
          ),
        ),
      ),
    ),
  );
}

class CriarEditarTransacaoPage extends StatefulWidget {
  const CriarEditarTransacaoPage({
    super.key,
    this.editingItem,
    this.lastRoute,
    this.initialCartaoCredito,
    this.initialFatura,
  });

  final TransacaoModel? editingItem;
  final String? lastRoute;
  final CartaoCreditoModel? initialCartaoCredito;
  final FaturaModel? initialFatura;

  @override
  State<CriarEditarTransacaoPage> createState() =>
      _CriarEditarTransacaoPageState();
}

class _CriarEditarTransacaoPageState extends State<CriarEditarTransacaoPage> {
  final _formKey = GlobalKey<FormState>();
  final _descricaoController = TextEditingController();
  final _valorController = TextEditingController();
  final _descricaoFocusNode = FocusNode();
  final _valorFocusNode = FocusNode();
  bool _isLoading = false;

  String _tipo = 'despesa'; // despesa, receita, transferencia
  DateTime _dataCompetencia = DateTime.now();
  String? _selectedContaId;
  String? _selectedContaDestinoId;
  String? _selectedCategoriaId;
  bool _usarCartaoCredito = false;
  String? _selectedCartaoId;
  String? _selectedFaturaKey;
  ModoParticipacao _modoParticipacao = ModoParticipacao.individual;
  RelacaoContato _relacaoContato = RelacaoContato.meDeve;
  String? _selectedVinculoContatoId;
  bool _consolidada = false;

  // Recurrencia fields
  bool _recorrente = false;
  bool _recorrenciaIndeterminada = false;
  final _frequenciaController = TextEditingController(text: '1');
  final _totalParcelasController = TextEditingController(text: '12');
  final _parcelaInicioController = TextEditingController(text: '1');
  String _tipoRecorrencia = 'mês';

  // Divisao / Responsibles list
  final List<Map<String, dynamic>> _divisoes = [];
  String? _pagadorRecebedorId;

  @override
  void initState() {
    super.initState();

    if (Core.getIt.isRegistered<FinancasController>() &&
        Core.financasController.contasList.isEmpty &&
        Core.financasController.contatosList.isEmpty &&
        Core.financasController.categoriasList.isEmpty) {
      Core.financasController.loadDocuments();
    }

    if (widget.editingItem == null &&
        FinancasController.defaultDataCompetencia != null) {
      _dataCompetencia = FinancasController.defaultDataCompetencia!;
    }

    if (widget.editingItem != null) {
      final t = widget.editingItem!;
      _descricaoController.text = t.descricao;
      _valorController.text = t.valor.toPtBr();
      _tipo = t.tipo;
      _dataCompetencia = t.isCartaoCredito
          ? (t.dataCompra ?? t.dataCompetencia)
          : t.dataCompetencia;
      _selectedContaId = t.conta?.id;
      _selectedContaDestinoId = t.contaDestino?.id;
      _selectedCategoriaId = t.categoria?.id;
      _consolidada = !t.isCartaoCredito && t.consolidada;

      if (t.isCartaoCredito && t.cartaoCredito != null) {
        _usarCartaoCredito = true;
        _selectedCartaoId = t.cartaoCredito!.id;
        _selectedFaturaKey =
            t.fatura?.competenciaKey ??
            _computeSuggestedFaturaKey(t.cartaoCredito!, _dataCompetencia);
      }

      // Recurrence
      if (t.recorrencia != null) {
        _recorrente = true;
        _recorrenciaIndeterminada = t.recorrencia!.totalParcelas == null;
        _frequenciaController.text = (t.recorrencia!.frequencia ?? 1)
            .toString();
        _totalParcelasController.text = (t.recorrencia!.totalParcelas ?? 12)
            .toString();
        _parcelaInicioController.text = (t.recorrencia!.parcelaInicio ?? 1)
            .toString();
        _tipoRecorrencia = t.recorrencia!.tipoRecorrencia;

        // Parse (Parcela X/Y) se presente na descrição
        final match = RegExp(r'^(.*?)\s*\(Parcela\s+(\d+)/(\d+)\)$')
            .firstMatch(t.descricao);
        if (match != null) {
          _descricaoController.text = match.group(1)!.trim();
          final int? currentParcelFromDesc = int.tryParse(match.group(2)!);
          final int? totalParcelsFromDesc = int.tryParse(match.group(3)!);
          if (currentParcelFromDesc != null) {
            _parcelaInicioController.text = currentParcelFromDesc.toString();
          }
          if (totalParcelsFromDesc != null && !_recorrenciaIndeterminada) {
            _totalParcelasController.text = totalParcelsFromDesc.toString();
          }
        }
      }

      // Divisions
      for (final div in t.divisoes) {
        _divisoes.add({
          'contatoResponsavel': div.contatoResponsavel,
          'peso': div.peso,
        });
      }

      final userContatoId = _resolveUserContatoId();
      if (t.devedorContato != null || t.credorContato != null) {
        _modoParticipacao = ModoParticipacao.devedorCredor;
        if (t.devedorContato != null) {
          _selectedVinculoContatoId = t.devedorContato!.id;
          _relacaoContato = RelacaoContato.meDeve;
        } else {
          _selectedVinculoContatoId = t.credorContato!.id;
          _relacaoContato = RelacaoContato.euDevo;
        }
        if (_divisoes.isEmpty) {
          _initializeUserDivisao();
        }
      } else if (t.divisoes.length > 1 ||
          (t.divisoes.length == 1 &&
              t.divisoes.first.contatoResponsavel != userContatoId)) {
        _modoParticipacao = ModoParticipacao.dividir;
        _pagadorRecebedorId = userContatoId.isNotEmpty
            ? userContatoId
            : '__self__';
      } else {
        _modoParticipacao = ModoParticipacao.individual;
        if (_divisoes.isEmpty) {
          _initializeUserDivisao();
        } else {
          _pagadorRecebedorId = userContatoId.isNotEmpty
              ? userContatoId
              : '__self__';
        }
      }
    } else {
      if (widget.initialCartaoCredito != null) {
        _usarCartaoCredito = true;
        _selectedCartaoId = widget.initialCartaoCredito!.id;
        _consolidada = false;
        _selectedFaturaKey =
            widget.initialFatura?.competenciaKey ??
            _computeSuggestedFaturaKey(
              widget.initialCartaoCredito!,
              _dataCompetencia,
            );
      }
      _initializeUserDivisao();
    }

    _valorFocusNode.addListener(_onValorFocusChanged);
  }

  void _onValorFocusChanged() {
    if (!_valorFocusNode.hasFocus) {
      _evaluateAndFormatValor();
    }
  }

  void _evaluateAndFormatValor() {
    final text = _valorController.text.trim();
    if (text.isEmpty) return;
    final result = evaluateMathExpression(text);
    if (result != null) {
      final formatted = (result % 1 == 0)
          ? result.toInt().toString()
          : result.toPtBr();
      if (formatted != text) {
        _valorController.text = formatted;
      }
    }
  }

  String _resolveUserContatoId() {
    final currentUser = Core.maybeLoginController?.currentUser;
    if (currentUser == null) return '';
    final userContato = Core.financasController.contatosList.firstWhere(
      (c) => c.userId == currentUser.$id,
      orElse: () => ContatoModel(id: '', ownerId: '', nome: ''),
    );
    return userContato.id;
  }

  void _initializeUserDivisao() {
    if (_divisoes.isNotEmpty) return;
    final userContatoId = _resolveUserContatoId();
    _divisoes.add({'contatoResponsavel': userContatoId, 'peso': 1.0});
    _pagadorRecebedorId = userContatoId.isNotEmpty ? userContatoId : '__self__';
  }

  @override
  void dispose() {
    _valorFocusNode.removeListener(_onValorFocusChanged);
    _descricaoFocusNode.dispose();
    _valorFocusNode.dispose();
    _descricaoController.dispose();
    _valorController.dispose();
    _frequenciaController.dispose();
    _totalParcelasController.dispose();
    _parcelaInicioController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dataCompetencia,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() {
        _dataCompetencia = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _dataCompetencia.hour,
          _dataCompetencia.minute,
        );
        if (_usarCartaoCredito) {
          final cartao = _findSelectedCartao();
          if (cartao != null) {
            _selectedFaturaKey = _computeSuggestedFaturaKey(
              cartao,
              _dataCompetencia,
            );
          }
        }
      });
    }
  }

  CartaoCreditoModel? _findSelectedCartao() {
    final id = _selectedCartaoId;
    if (id != null && id.isNotEmpty) {
      final matches = Core.financasController.cartoesList.where(
        (c) => c.id == id,
      );
      if (matches.isNotEmpty) return matches.first;
      if (widget.initialCartaoCredito?.id == id) {
        return widget.initialCartaoCredito;
      }
      if (widget.editingItem?.cartaoCredito?.id == id) {
        return widget.editingItem!.cartaoCredito;
      }
    }
    return null;
  }

  String _computeSuggestedFaturaKey(
    CartaoCreditoModel cartao,
    DateTime dataCompra,
  ) {
    return CartaoFaturaService.determinarCompetenciaParaCompra(
      cartao: cartao,
      dataCompra: dataCompra,
    ).competenciaKey;
  }

  ({int ano, int mes}) _parseCompetenciaKey(String key) {
    final parts = key.split('-');
    if (parts.length == 2) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (y != null && m != null) {
        return (ano: y, mes: m);
      }
    }
    return (ano: _dataCompetencia.year, mes: _dataCompetencia.month);
  }

  List<({String key, String label, int ano, int mes})> _buildFaturaOptions(
    CartaoCreditoModel cartao,
  ) {
    final suggested = CartaoFaturaService.determinarCompetenciaParaCompra(
      cartao: cartao,
      dataCompra: _dataCompetencia,
    );
    final dateFmt = DateFormat('dd/MM/yyyy');
    final faturasMap = <String, FaturaModel>{
      for (final f in Core.financasController.faturasList)
        if (f.cartaoId == cartao.id) f.competenciaKey: f,
    };

    ({String key, String label, int ano, int mes}) buildOption(
      int ano,
      int mes,
    ) {
      final ciclo = CartaoFaturaService.calcularDatasCiclo(
        cartao: cartao,
        ano: ano,
        mes: mes,
      );
      final persisted = faturasMap[ciclo.competenciaKey];
      final vencimento = persisted?.dataVencimento ?? ciclo.dataVencimento;
      final mm = ciclo.mes.toString().padLeft(2, '0');
      return (
        key: ciclo.competenciaKey,
        label: 'Fatura $mm/${ciclo.ano} (Venc. ${dateFmt.format(vencimento)})',
        ano: ciclo.ano,
        mes: ciclo.mes,
      );
    }

    final List<({String key, String label, int ano, int mes})> options = [];
    for (int offset = -3; offset <= 12; offset++) {
      options.add(buildOption(suggested.ano, suggested.mes + offset));
    }

    final currentKey = _selectedFaturaKey;
    if (currentKey != null &&
        currentKey.isNotEmpty &&
        !options.any((o) => o.key == currentKey)) {
      final parsed = _parseCompetenciaKey(currentKey);
      options.insert(0, buildOption(parsed.ano, parsed.mes));
    }

    return options;
  }

  Future<String?> _showSaveRecurrenceDialog(BuildContext context) async {
    return await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar transação recorrente'),
        content: const Text(
          'Esta transação é recorrente. Como deseja aplicar as alterações?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop('only_current'),
            child: const Text('Apenas esta'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('current_and_future'),
            child: const Text('Esta e futuras'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('all'),
            child: const Text('Todas'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppColors.textSecondaryLight),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    String? optionRecorrencia;
    if (widget.editingItem != null) {
      if (widget.editingItem!.recorrencia != null) {
        optionRecorrencia = await _showSaveRecurrenceDialog(context);
        if (optionRecorrencia == null) return; // Cancelled
      } else if (_recorrente) {
        optionRecorrencia = 'new_recurrence';
      }
    }

    setState(() {
      _isLoading = true;
    });

    final String descricao = _descricaoController.text.trim();
    final double? evalValor = evaluateMathExpression(_valorController.text);
    final double valor =
        evalValor ?? double.tryParse(_valorController.text) ?? 0.0;

    final List<Map<String, dynamic>> divisaoToSave;
    final String? devedorId;
    final String? credorId;
    final String? pagadorId;

    if (_tipo == 'transferencia' ||
        _modoParticipacao == ModoParticipacao.individual) {
      divisaoToSave = const [];
      devedorId = null;
      credorId = null;
      pagadorId = null;
    } else if (_modoParticipacao == ModoParticipacao.dividir) {
      divisaoToSave = _divisoes;
      devedorId = null;
      credorId = null;
      pagadorId = _pagadorRecebedorId;
    } else {
      final bool isHundredPercentForOther =
          widget.editingItem == null &&
          ((_tipo == 'despesa' && _relacaoContato == RelacaoContato.meDeve) ||
              (_tipo == 'receita' && _relacaoContato == RelacaoContato.euDevo));
      final vinculoId = _selectedVinculoContatoId;
      if (isHundredPercentForOther &&
          vinculoId != null &&
          vinculoId.isNotEmpty) {
        final userContatoId = _resolveUserContatoId();
        divisaoToSave = [
          {'contatoResponsavel': vinculoId, 'peso': 1.0},
        ];
        pagadorId = userContatoId.isNotEmpty ? userContatoId : '__self__';
        devedorId = null;
        credorId = null;
      } else {
        divisaoToSave = const [];
        pagadorId = null;
        devedorId = _relacaoContato == RelacaoContato.meDeve
            ? _selectedVinculoContatoId
            : null;
        credorId = _relacaoContato == RelacaoContato.euDevo
            ? _selectedVinculoContatoId
            : null;
      }
    }

    final bool isCardFlow =
        _usarCartaoCredito && _tipo != 'transferencia';
    CartaoCreditoModel? selectedCartao;
    FaturaModel? selectedFatura;

    if (isCardFlow) {
      selectedCartao = _findSelectedCartao();
      if (selectedCartao == null) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Selecione o cartão de crédito.')),
          );
        }
        return;
      }
      final String targetKey =
          _selectedFaturaKey ??
          _computeSuggestedFaturaKey(selectedCartao, _dataCompetencia);
      final comp = _parseCompetenciaKey(targetKey);
      selectedFatura = await Core.financasController.obterOuCriarFatura(
        cartao: selectedCartao,
        ano: comp.ano,
        mes: comp.mes,
      );
    }

    final DateTime effectiveCompetencia = isCardFlow
        ? (selectedFatura?.dataVencimento ?? _dataCompetencia)
        : _dataCompetencia;
    final DateTime? effectiveDataCompra = isCardFlow ? _dataCompetencia : null;
    final String? effectiveContaId = isCardFlow ? null : _selectedContaId;
    final String? effectiveContaDestinoId = (!isCardFlow && _tipo == 'transferencia')
        ? _selectedContaDestinoId
        : null;
    final bool effectiveConsolidada = !isCardFlow && _consolidada;

    final bool success;
    if (widget.editingItem != null) {
      success = await Core.financasController.updateTransacao(
        id: widget.editingItem!.id,
        descricao: descricao,
        valor: valor,
        tipo: _tipo,
        dataCompetencia: effectiveCompetencia,
        contaId: effectiveContaId,
        contaDestinoId: effectiveContaDestinoId,
        consolidada: effectiveConsolidada,
        categoriaId: _selectedCategoriaId,
        divisao: divisaoToSave,
        optionRecorrencia: optionRecorrencia,
        devedorContatoId: devedorId,
        credorContatoId: credorId,
        parcelaInicio: int.tryParse(_parcelaInicioController.text) ?? 1,
        tipoRecorrencia: _recorrente ? _tipoRecorrencia : null,
        frequencia: _recorrente
            ? (int.tryParse(_frequenciaController.text) ?? 1)
            : null,
        totalParcelas: _recorrente
            ? (_recorrenciaIndeterminada
                  ? null
                  : (int.tryParse(_totalParcelasController.text) ?? 1))
            : null,
        cartaoCreditoId: selectedCartao?.id,
        faturaId: selectedFatura?.id,
        dataCompra: effectiveDataCompra,
      );
    } else {
      final int freq = int.tryParse(_frequenciaController.text) ?? 1;
      final int parcelas = int.tryParse(_totalParcelasController.text) ?? 1;
      final int startParcel = int.tryParse(_parcelaInicioController.text) ?? 1;

      success = await Core.financasController.createTransacao(
        descricao: descricao,
        valor: valor,
        tipo: _tipo,
        dataCompetencia: effectiveCompetencia,
        contaId: effectiveContaId,
        contaDestinoId: effectiveContaDestinoId,
        consolidada: effectiveConsolidada,
        categoriaId: _selectedCategoriaId,
        recorrente: _recorrente,
        recorrenciaIndeterminada: _recorrenciaIndeterminada,
        tipoRecorrencia: _tipoRecorrencia,
        frequencia: freq,
        totalParcelas: parcelas,
        parcelaInicio: startParcel,
        divisao: divisaoToSave,
        devedorContatoId: devedorId,
        credorContatoId: credorId,
        pagadorRecebedorId: pagadorId,
        cartaoCreditoId: selectedCartao?.id,
        faturaId: selectedFatura?.id,
        dataCompra: effectiveDataCompra,
      );
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transação salva com sucesso!')),
      );
      if (widget.lastRoute != null) {
        Routefly.navigate(widget.lastRoute!);
      } else if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao salvar transação.')),
      );
    }
  }

  Future<void> _delete() async {
    final String option;
    if (widget.editingItem!.recorrencia != null) {
      // Prompt deletion choices
      final selectedOption = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Remover transação recorrente'),
          content: const Text(
            'Esta transação faz parte de uma recorrência. Como deseja prosseguir?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop('only_current'),
              child: const Text('Apenas esta'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop('current_and_future'),
              child: const Text('Esta e futuras'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop('all'),
              child: const Text('Todas as parcelas'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: AppColors.textSecondaryLight),
              ),
            ),
          ],
        ),
      );
      if (selectedOption == null) return;
      option = selectedOption;
    } else {
      final bool? confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Remover transação'),
          content: const Text('Deseja realmente remover esta transação?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'Excluir',
                style: TextStyle(color: AppColors.pastelError),
              ),
            ),
          ],
        ),
      );
      if (confirm != true) return;
      option = 'only_current';
    }

    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    final bool success = await Core.financasController.deleteTransaction(
      transacao: widget.editingItem!,
      deleteOption: option,
    );

    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transação excluída com sucesso!')),
      );
      if (widget.lastRoute != null) {
        Routefly.navigate(widget.lastRoute!);
      } else {
        Navigator.of(context).pop();
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao excluir transação.')),
      );
    }
  }

  void _addResponsavel() {
    setState(() {
      _divisoes.add({'contatoResponsavel': '', 'peso': 1.0});
    });
  }

  void _removeResponsavel(int index) {
    if (_divisoes.length <= 1) return;
    setState(() {
      _divisoes.removeAt(index);
    });
  }

  void _onModoParticipacaoChanged(ModoParticipacao novoModo) {
    setState(() {
      _modoParticipacao = novoModo;
      if (novoModo == ModoParticipacao.dividir && _divisoes.length < 2) {
        if (_divisoes.isEmpty) {
          _initializeUserDivisao();
        }
        if (_divisoes.length < 2) {
          _divisoes.add({'contatoResponsavel': '', 'peso': 1.0});
        }
      }
      if (novoModo == ModoParticipacao.devedorCredor &&
          widget.editingItem == null &&
          ((_tipo == 'despesa' && _relacaoContato == RelacaoContato.euDevo) ||
              (_tipo == 'receita' &&
                  _relacaoContato == RelacaoContato.meDeve))) {
        _consolidada = false;
      }
    });
  }

  Widget _buildParticipacaoSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Participação na Transação',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: titleColor,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SegmentedButton<ModoParticipacao>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment<ModoParticipacao>(
              value: ModoParticipacao.individual,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Individual'),
              ),
            ),
            ButtonSegment<ModoParticipacao>(
              value: ModoParticipacao.dividir,
              label: FittedBox(fit: BoxFit.scaleDown, child: Text('Dividir')),
            ),
            ButtonSegment<ModoParticipacao>(
              value: ModoParticipacao.devedorCredor,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Devedor / Credor'),
              ),
            ),
          ],
          selected: {_modoParticipacao},
          onSelectionChanged: (selection) {
            if (selection.isNotEmpty) {
              _onModoParticipacaoChanged(selection.first);
            }
          },
        ),
        if (_modoParticipacao == ModoParticipacao.dividir) ...[
          const SizedBox(height: AppSpacing.md),
          _buildModoDividir(context),
        ] else if (_modoParticipacao == ModoParticipacao.devedorCredor) ...[
          const SizedBox(height: AppSpacing.md),
          _buildModoDevedorCredor(context),
        ],
      ],
    );
  }

  Widget _buildModoDividir(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? AppColors.primaryDark
        : AppColors.primaryLight;
    final primaryContainerColor = isDark
        ? AppColors.primaryContainerDark
        : AppColors.primaryContainerLight;
    final onPrimaryContainerColor = isDark
        ? AppColors.onPrimaryContainerDark
        : AppColors.onPrimaryContainerLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Observer(
      builder: (context) {
        final contatos = Core.financasController.contatosList;
        final userContatoId = _resolveUserContatoId();
        final labelText = _tipo == 'despesa' ? 'Quem pagou?' : 'Quem recebeu?';

        final payerItems = <DropdownMenuItem<String?>>[];
        if (userContatoId.isEmpty && !contatos.any((c) => c.id == '__self__')) {
          payerItems.add(
            const DropdownMenuItem<String?>(
              value: '__self__',
              child: Text('Você (Principal)', overflow: TextOverflow.ellipsis),
            ),
          );
        }
        final seenIds = <String>{};
        for (final c in contatos) {
          if (seenIds.add(c.id)) {
            payerItems.add(
              DropdownMenuItem<String?>(
                value: c.id,
                child: Text(
                  c.id == userContatoId ? '${c.nome} (Você)' : c.nome,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          }
        }

        final validPayerValues = payerItems.map((e) => e.value).toSet();
        final String? effectivePayer =
            validPayerValues.contains(_pagadorRecebedorId)
            ? _pagadorRecebedorId
            : (validPayerValues.isNotEmpty ? validPayerValues.first : null);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String?>(
              key: ValueKey('payer_${effectivePayer}_$_tipo'),
              isExpanded: true,
              initialValue: effectivePayer,
              decoration: InputDecoration(
                labelText: labelText,
                border: const OutlineInputBorder(),
              ),
              items: payerItems,
              onChanged: (val) {
                setState(() {
                  _pagadorRecebedorId = val;
                  if (widget.editingItem == null &&
                      val != null &&
                      val != '__self__' &&
                      val != userContatoId) {
                    _consolidada = false;
                  }
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Selecione uma opção';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _valorController,
              builder: (context, value, child) {
                final double totalValor =
                    evaluateMathExpression(value.text.trim()) ?? 0.0;
                final double totalPeso = _divisoes.fold<double>(
                  0.0,
                  (sum, d) => sum + ((d['peso'] as num?)?.toDouble() ?? 0.0),
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Participantes e Pesos',
                            style: TextStyle(fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _addResponsavel,
                          icon: const Icon(Icons.add),
                          label: const Text('Participante'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (int index = 0; index < _divisoes.length; index++)
                      Builder(
                        builder: (context) {
                          final div = _divisoes[index];
                          final double peso =
                              (div['peso'] as num?)?.toDouble() ?? 0.0;
                          final double ratio = totalPeso > 0
                              ? (peso / totalPeso)
                              : 0.0;
                          final double pct = ratio * 100.0;
                          final double share = totalValor * ratio;
                          final String? currentResp =
                              div['contatoResponsavel'] as String?;
                          final bool hasValidResp =
                              currentResp != null &&
                              currentResp.isNotEmpty &&
                              contatos.any((c) => c.id == currentResp);

                          return Padding(
                            key: ObjectKey(div),
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: DropdownButtonFormField<String?>(
                                        key: ValueKey(
                                          'resp_${identityHashCode(div)}_${hasValidResp ? currentResp : ''}',
                                        ),
                                        isExpanded: true,
                                        initialValue: hasValidResp
                                            ? currentResp
                                            : null,
                                        decoration: const InputDecoration(
                                          labelText: 'Responsável',
                                          border: OutlineInputBorder(),
                                        ),
                                        items: contatos.map((c) {
                                          return DropdownMenuItem<String?>(
                                            value: c.id,
                                            child: Text(
                                              c.nome,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (val) {
                                          setState(() {
                                            div['contatoResponsavel'] =
                                                val ?? '';
                                          });
                                        },
                                        validator: (val) {
                                          if (val == null ||
                                              val.trim().isEmpty) {
                                            return 'Selecione';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.mdSm),
                                    Expanded(
                                      flex: 2,
                                      child: TextFormField(
                                        initialValue: peso % 1 == 0
                                            ? peso.toInt().toString()
                                            : peso.toString(),
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                              decimal: true,
                                            ),
                                        decoration: const InputDecoration(
                                          labelText: 'Peso',
                                          border: OutlineInputBorder(),
                                        ),
                                        onChanged: (val) {
                                          final parsed = double.tryParse(
                                            val.replaceAll(',', '.').trim(),
                                          );
                                          setState(() {
                                            div['peso'] = parsed ?? 0.0;
                                          });
                                        },
                                        validator: (val) {
                                          final parsed = double.tryParse(
                                            (val ?? '')
                                                .replaceAll(',', '.')
                                                .trim(),
                                          );
                                          if (parsed == null || parsed <= 0) {
                                            return 'Peso inválido';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Remover participante',
                                      icon: Icon(
                                        Icons.remove_circle_outline,
                                        color: _divisoes.length > 1
                                            ? AppColors.pastelError
                                            : borderColor,
                                      ),
                                      onPressed: _divisoes.length > 1
                                          ? () => _removeResponsavel(index)
                                          : null,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: AppSpacing.xxs,
                                  ),
                                  decoration: AppDecorations.badge(
                                    backgroundColor: primaryContainerColor,
                                    borderColor: primaryColor.withValues(
                                      alpha: 0.25,
                                    ),
                                  ),
                                  child: Text(
                                    '${pct.toStringAsFixed(0)}% • ${share.toCurrency()}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: onPrimaryContainerColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    _buildDividirSummaryBanner(
                      context,
                      effectivePayer: effectivePayer,
                      userContatoId: userContatoId,
                    ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildDividirSummaryBanner(
    BuildContext context, {
    required String? effectivePayer,
    required String userContatoId,
  }) {
    final bool isUserPayer =
        effectivePayer == null ||
        effectivePayer == '__self__' ||
        (userContatoId.isNotEmpty && effectivePayer == userContatoId);
    final String summaryText;
    if (widget.editingItem != null) {
      summaryText = 'Os pesos atualizados recalculam a cota de cada participante nesta transação.';
    } else if (isUserPayer) {
      final tipoReembolso = _tipo == 'despesa' ? 'receita' : 'despesa';
      summaryText =
          'Ao salvar, será criada automaticamente a $tipoReembolso Prevista "Reembolso" para os demais participantes.';
    } else {
      summaryText = 'Ao salvar, será criada apenas a sua "Partilha" proporcional vinculada ao pagador/recebedor.';
    }

    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.mdSm),
      decoration: AppDecorations.card(
        backgroundColor: AppColors.pastelInfoContainer,
        borderColor: AppColors.pastelInfo,
        borderRadius: AppRadius.roundedMd,
        shadows: const [],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            size: 18,
            color: AppColors.onPastelInfoContainer,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              summaryText,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.onPastelInfoContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModoDevedorCredor(BuildContext context) {
    return Observer(
      builder: (context) {
        final contatos = Core.financasController.contatosList;
        final userContatoId = _resolveUserContatoId();
        final selectableContatos = contatos
            .where(
              (c) => c.id != userContatoId || c.id == _selectedVinculoContatoId,
            )
            .toList();
        final String? effectiveVinculo =
            selectableContatos.any((c) => c.id == _selectedVinculoContatoId)
            ? _selectedVinculoContatoId
            : null;

        const String meDeveTitle = 'Ele me deve';
        final String meDeveSubtitle = _tipo == 'despesa'
            ? 'Eu paguei por ele • Gera reembolso previsto a receber'
            : 'Valor a receber diretamente deste contato';
        final String euDevoTitle = _tipo == 'despesa'
            ? 'Eu devo a ele'
            : 'Eu devo repassar';
        final String euDevoSubtitle = _tipo == 'despesa'
            ? 'Ele pagou por mim • Registra valor devido a pagar'
            : 'Recebi por ele • Gera reembolso previsto a pagar';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String?>(
              key: ValueKey('vinculo_$effectiveVinculo'),
              isExpanded: true,
              initialValue: effectiveVinculo,
              decoration: const InputDecoration(
                labelText: 'Contato',
                border: OutlineInputBorder(),
              ),
              items: selectableContatos.map((c) {
                return DropdownMenuItem<String?>(
                  value: c.id,
                  child: Text(c.nome, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  _selectedVinculoContatoId = val;
                });
              },
              validator: (val) {
                if (val == null || val.isEmpty) {
                  return 'Selecione um contato';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.mdSm),
            _buildRelacaoCard(
              context,
              value: RelacaoContato.meDeve,
              title: meDeveTitle,
              subtitle: meDeveSubtitle,
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildRelacaoCard(
              context,
              value: RelacaoContato.euDevo,
              title: euDevoTitle,
              subtitle: euDevoSubtitle,
            ),
          ],
        );
      },
    );
  }

  Widget _buildRelacaoCard(
    BuildContext context, {
    required RelacaoContato value,
    required String title,
    required String subtitle,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bool selected = _relacaoContato == value;
    final primaryColor = isDark
        ? AppColors.primaryDark
        : AppColors.primaryLight;
    final primaryContainerColor = isDark
        ? AppColors.primaryContainerDark
        : AppColors.primaryContainerLight;
    final surfaceColor = isDark
        ? AppColors.surfaceDark
        : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textPrimary = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;
    final textSecondary = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

    return InkWell(
      borderRadius: AppRadius.roundedMd,
      onTap: () {
        setState(() {
          _relacaoContato = value;
          if (widget.editingItem == null &&
              ((_tipo == 'despesa' && value == RelacaoContato.euDevo) ||
                  (_tipo == 'receita' && value == RelacaoContato.meDeve))) {
            _consolidada = false;
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.mdSm),
        decoration: AppDecorations.card(
          isDark: isDark,
          backgroundColor: selected ? primaryContainerColor : surfaceColor,
          borderColor: selected ? primaryColor : borderColor,
          borderRadius: AppRadius.roundedMd,
          shadows: const [],
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? primaryColor : textSecondary,
            ),
            const SizedBox(width: AppSpacing.mdSm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.editingItem == null
                        ? 'Nova Transação'
                        : 'Editar Transação',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    if (widget.lastRoute != null) {
                      Routefly.navigate(widget.lastRoute!);
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descricaoController,
              focusNode: _descricaoFocusNode,
              decoration: const InputDecoration(
                labelText: 'Descrição',
                border: OutlineInputBorder(),
                suffixIcon: Tooltip(
                  triggerMode: TooltipTriggerMode.tap,
                  message: 'Nome ou identificação da transação.',
                  child: Icon(Icons.info_outline, size: 20),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Insira uma descrição.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _valorController,
                    builder: (context, value, child) {
                      final text = value.text.trim();
                      String? helperText;
                      if (text.contains('+') ||
                          text.contains('-') ||
                          text.contains('*') ||
                          text.contains('/') ||
                          text.contains('x') ||
                          text.contains('X') ||
                          text.contains('÷')) {
                        final result = evaluateMathExpression(text);
                        if (result != null) {
                          helperText = '= ${result.toCurrency()}';
                        }
                      }

                      return TextFormField(
                        controller: _valorController,
                        focusNode: _valorFocusNode,
                        keyboardType: TextInputType.text,
                        decoration: InputDecoration(
                          labelText: 'Valor (R\$)',
                          helperText: helperText,
                          helperStyle: const TextStyle(
                            color: AppColors.pastelSuccess,
                            fontWeight: FontWeight.bold,
                          ),
                          border: const OutlineInputBorder(),
                          suffixIcon: const Tooltip(
                            triggerMode: TooltipTriggerMode.tap,
                            message: 'Valor financeiro. Aceita expressões como 10+5 ou 100/2.',
                            child: Icon(Icons.info_outline, size: 20),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Insira o valor.';
                          }
                          if (evaluateMathExpression(val) == null) {
                            return 'Valor ou expressão matemática inválida.';
                          }
                          return null;
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _tipo,
                    decoration: const InputDecoration(
                      labelText: 'Tipo',
                      border: OutlineInputBorder(),
                      suffixIcon: Tooltip(
                        triggerMode: TooltipTriggerMode.tap,
                        message: 'Despesa (saída), Receita (entrada) ou Transferência.',
                        child: Icon(Icons.info_outline, size: 20),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'despesa',
                        child: Text('Despesa', overflow: TextOverflow.ellipsis),
                      ),
                      DropdownMenuItem(
                        value: 'receita',
                        child: Text('Receita', overflow: TextOverflow.ellipsis),
                      ),
                      DropdownMenuItem(
                        value: 'transferencia',
                        child: Text(
                          'Transferência',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _tipo = val;
                          if (_tipo == 'transferencia') {
                            _usarCartaoCredito = false;
                          }
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            if (_tipo != 'transferencia')
              Observer(
                builder: (context) {
                  final cartoes = Core.financasController.cartoesList;
                  final activeCartoes = cartoes
                      .where((c) => !c.arquivado || c.id == _selectedCartaoId)
                      .toList();
                  if (activeCartoes.isEmpty && !_usarCartaoCredito) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.mdSm),
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Meio:',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        ChoiceChip(
                          key: const Key('meio_conta_chip'),
                          label: const Text('Conta'),
                          selected: !_usarCartaoCredito,
                          onSelected: (_) {
                            setState(() {
                              _usarCartaoCredito = false;
                            });
                          },
                        ),
                        ChoiceChip(
                          key: const Key('meio_cartao_chip'),
                          label: const Text('Cartão de Crédito'),
                          selected: _usarCartaoCredito,
                          onSelected: (_) {
                            setState(() {
                              _usarCartaoCredito = true;
                              _consolidada = false;
                              if ((_selectedCartaoId == null ||
                                      !activeCartoes.any(
                                        (c) => c.id == _selectedCartaoId,
                                      )) &&
                                  activeCartoes.isNotEmpty) {
                                _selectedCartaoId = activeCartoes.first.id;
                              }
                              final cartao = _findSelectedCartao();
                              if (cartao != null) {
                                _selectedFaturaKey ??=
                                    _computeSuggestedFaturaKey(
                                      cartao,
                                      _dataCompetencia,
                                    );
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('transacao_data_button'),
                    onPressed: _selectDate,
                    icon: const Icon(Icons.calendar_today, size: 16),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                    ),
                    label: Text(
                      (_usarCartaoCredito && _tipo != 'transferencia')
                          ? 'Data da Compra: ${DateFormat('dd/MM/yyyy').format(_dataCompetencia)}'
                          : 'Data: ${_dataCompetencia.day}/${_dataCompetencia.month}/${_dataCompetencia.year}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (!(_usarCartaoCredito && _tipo != 'transferencia')) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Flexible(
                          child: Text(
                            'Consolidada:',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                        Switch(
                          value: _consolidada,
                          onChanged: (val) {
                            setState(() {
                              _consolidada = val;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            if (_usarCartaoCredito && _tipo != 'transferencia')
              Observer(
                builder: (context) {
                  final cartoes = Core.financasController.cartoesList
                      .where((c) => !c.arquivado || c.id == _selectedCartaoId)
                      .toList();
                  if (widget.initialCartaoCredito != null &&
                      !cartoes.any(
                        (c) => c.id == widget.initialCartaoCredito!.id,
                      )) {
                    cartoes.add(widget.initialCartaoCredito!);
                  }
                  final CartaoCreditoModel? effectiveCartao =
                      cartoes.any((c) => c.id == _selectedCartaoId)
                      ? cartoes.firstWhere((c) => c.id == _selectedCartaoId)
                      : (cartoes.isNotEmpty ? cartoes.first : null);
                  final String? effectiveCartaoId = effectiveCartao?.id;
                  final options = effectiveCartao != null
                      ? _buildFaturaOptions(effectiveCartao)
                      : <({String key, String label, int ano, int mes})>[];
                  final String? effectiveFaturaKey =
                      (_selectedFaturaKey != null &&
                          options.any((o) => o.key == _selectedFaturaKey))
                      ? _selectedFaturaKey
                      : (effectiveCartao != null
                            ? _computeSuggestedFaturaKey(
                                effectiveCartao,
                                _dataCompetencia,
                              )
                            : null);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KeyedSubtree(
                        key: ValueKey('cartao_subtree_$effectiveCartaoId'),
                        child: DropdownButtonFormField<String>(
                          key: const Key('transacao_cartao_dropdown'),
                          isExpanded: true,
                          initialValue: effectiveCartaoId,
                          decoration: const InputDecoration(
                            labelText: 'Cartão de Crédito',
                            border: OutlineInputBorder(),
                          ),
                          items: cartoes
                              .map(
                                (c) => DropdownMenuItem<String>(
                                  value: c.id,
                                  child: Text(
                                    c.nome,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val == null) return;
                            setState(() {
                              _selectedCartaoId = val;
                              final chosen = _findSelectedCartao();
                              if (chosen != null) {
                                _selectedFaturaKey = _computeSuggestedFaturaKey(
                                  chosen,
                                  _dataCompetencia,
                                );
                              }
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Selecione o cartão de crédito.';
                            }
                            return null;
                          },
                        ),
                      ),
                      if (effectiveCartao != null) ...[
                        const SizedBox(height: 16),
                        KeyedSubtree(
                          key: ValueKey(
                            'fatura_subtree_${effectiveCartaoId}_$effectiveFaturaKey',
                          ),
                          child: DropdownButtonFormField<String>(
                            key: const Key('transacao_fatura_dropdown'),
                            isExpanded: true,
                            initialValue: effectiveFaturaKey,
                            decoration: const InputDecoration(
                              labelText: 'Fatura',
                              border: OutlineInputBorder(),
                            ),
                            items: options
                                .map(
                                  (o) => DropdownMenuItem<String>(
                                    value: o.key,
                                    child: Text(
                                      o.label,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedFaturaKey = val;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ],
                  );
                },
              )
            else
              Observer(
                builder: (context) {
                  final accounts = Core.financasController.contasList;
                  return DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedContaId,
                    decoration: InputDecoration(
                      labelText: _tipo == 'transferencia'
                          ? 'Conta de Origem'
                          : 'Conta',
                      border: const OutlineInputBorder(),
                      suffixIcon: const Tooltip(
                        triggerMode: TooltipTriggerMode.tap,
                        message: 'Conta de onde sairá ou entrará o recurso.',
                        child: Icon(Icons.info_outline, size: 20),
                      ),
                    ),
                    items: accounts.map((c) {
                      return DropdownMenuItem(
                        value: c.id,
                        child: Text(
                          '${c.name} (Saldo: ${c.saldoAtual.toCurrency()})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedContaId = val;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Selecione a conta.';
                      }
                      return null;
                    },
                  );
                },
              ),
            if (_tipo == 'transferencia') ...[
              const SizedBox(height: 16),
              Observer(
                builder: (context) {
                  final accounts = Core.financasController.contasList;
                  return DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedContaDestinoId,
                    decoration: const InputDecoration(
                      labelText: 'Conta de Destino',
                      border: OutlineInputBorder(),
                      suffixIcon: Tooltip(
                        triggerMode: TooltipTriggerMode.tap,
                        message: 'Conta que receberá o valor da transferência.',
                        child: Icon(Icons.info_outline, size: 20),
                      ),
                    ),
                    items: accounts.map((c) {
                      return DropdownMenuItem(
                        value: c.id,
                        child: Text(
                          '${c.name} (Saldo: ${c.saldoAtual.toCurrency()})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedContaDestinoId = val;
                      });
                    },
                    validator: (value) {
                      if (_tipo == 'transferencia' && value == null) {
                        return 'Selecione a conta de destino.';
                      }
                      return null;
                    },
                  );
                },
              ),
            ],
            const SizedBox(height: 16),
            Observer(
              builder: (context) {
                final categories = Core.financasController.categoriasList;
                return DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _selectedCategoriaId,
                  decoration: const InputDecoration(
                    labelText: 'Categoria (Opcional)',
                    border: OutlineInputBorder(),
                    suffixIcon: Tooltip(
                      triggerMode: TooltipTriggerMode.tap,
                      message: 'Classificação para organização financeira e relatórios.',
                      child: Icon(Icons.info_outline, size: 20),
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<String>(child: Text('Nenhuma')),
                    ...categories.map((cat) {
                      final IconData icon = AppIcons.resolve(cat.icone);
                      return DropdownMenuItem(
                        value: cat.id,
                        child: Row(
                          children: [
                            Icon(icon, color: cat.cor, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                cat.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                  onChanged: (val) {
                    setState(() {
                      _selectedCategoriaId = val;
                    });
                  },
                );
              },
            ),
            if (widget.editingItem == null ||
                widget.editingItem!.recorrencia == null) ...[
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text('Repetir esta transação (Recorrência)'),
                subtitle: const Text(
                  'Permite transformar ou criar uma transação com parcelas.',
                ),
                value: _recorrente,
                onChanged: (val) {
                  setState(() {
                    _recorrente = val ?? false;
                  });
                },
              ),
              if (_recorrente) ...[
                const SizedBox(height: 8),
                _buildRecurrenceFields(),
              ],
            ] else ...[
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Recorrência',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const SizedBox(height: 8),
              _buildRecurrenceFields(),
            ],
            if (_tipo != 'transferencia') ...[
              const SizedBox(height: AppSpacing.md),
              const Divider(),
              const SizedBox(height: AppSpacing.sm),
              _buildParticipacaoSection(context),
            ],
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (widget.editingItem != null)
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _delete,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(
                                AppColors.onPastelError,
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.delete,
                            color: AppColors.onPastelError,
                          ),
                    label: const Text('Excluir'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.pastelError,
                      foregroundColor: AppColors.onPastelError,
                    ),
                  )
                else
                  const Spacer(),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _save,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Salvar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecurrenceFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          title: const Text('Recorrência indeterminada (Infinita)'),
          value: _recorrenciaIndeterminada,
          onChanged: (val) {
            setState(() {
              _recorrenciaIndeterminada = val;
            });
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _frequenciaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Frequência',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (_recorrente &&
                      (value == null || int.tryParse(value) == null)) {
                    return 'Frequência inválida.';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _tipoRecorrencia,
                decoration: const InputDecoration(
                  labelText: 'Período',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'dia', child: Text('Dias')),
                  DropdownMenuItem(value: 'semana', child: Text('Semanas')),
                  DropdownMenuItem(value: 'mês', child: Text('Meses')),
                  DropdownMenuItem(value: 'ano', child: Text('Anos')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _tipoRecorrencia = val;
                    });
                  }
                },
              ),
            ),
          ],
        ),
        if (!_recorrenciaIndeterminada) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _parcelaInicioController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: widget.editingItem != null
                        ? 'Parcela Atual'
                        : 'Parcela Inicial',
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (_recorrente && !_recorrenciaIndeterminada) {
                      if (value == null || int.tryParse(value) == null) {
                        return widget.editingItem != null
                            ? 'Parcela atual inválida.'
                            : 'Parcela inicial inválida.';
                      }
                      final parsed = int.tryParse(value)!;
                      if (parsed < 1) {
                        return 'Deve ser no mínimo 1.';
                      }
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _totalParcelasController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nº Parcelas',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (_recorrente && !_recorrenciaIndeterminada) {
                      if (value == null || int.tryParse(value) == null) {
                        return 'Parcelas inválidas.';
                      }
                      final total = int.tryParse(value)!;
                      final start =
                          int.tryParse(_parcelaInicioController.text) ?? 1;
                      if (total < 1) {
                        return 'Deve ser no mínimo 1.';
                      }
                      if (total < start) {
                        return widget.editingItem != null
                            ? 'Total não pode ser menor que a parcela atual.'
                            : 'Total não pode ser menor que a parcela inicial.';
                      }
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
