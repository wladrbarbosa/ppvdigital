# Controle de Cartões de Crédito e Faturas (Opção C) Implementation Plan

> **For Antigravity:** REQUIRED WORKFLOW: Use `.agent/workflows/execute-plan.md` to execute this plan in single-flow mode.

**Goal:** Implementar controle completo de cartões de crédito e faturas explícitas (`CartaoCredito` + `Fatura`) com fechamento dinâmico, pagamento total/parcial, aba dedicada mobile-safe com modal de faturas, visualização colapsada por padrão no dia do vencimento e assistente de migração in-app para contas legadas.

**Architecture:** As entidades `CartaoCredito` (`cartoes_credito`) e `Fatura` (`faturas`) são armazenadas de forma independente no Appwrite e no Drift SQLite (`schemaVersion: 7`), mantendo relacionamento opcional em `TransacaoModel` (`cartaoCredito`, `fatura`, `dataCompra`). A lógica de domínio pura fica isolada em `CartaoFaturaService` (cálculo dinâmico de fechamento/vencimento, alocação por `dataCompra`, recálculo de totais/status/limite, agrupamento colapsado e planejamento *dry-run* de migração), integrada ao `FinancasController`, `DriftFinancasRepository`, `AppwriteRealtimeService`, `FinancasDashboardLogic`, `BackupService`/`RestoreService` e às telas do módulo de Finanças usando exclusivamente tokens de `lib/design_system/`.

**Tech Stack:** Flutter (FVM), Dart 3, MobX (observables manuais), Drift (SQLite), Appwrite TablesDB & Realtime, Routefly, `material_ui`, Design System Pastel (`AppColors`, `AppSpacing`, `AppRadius`, `AppShadows`, `AppDecorations`, `AppTypography`, `AppIcons`).

---

### Task 1: Provisionamento de Schema no Appwrite e Constantes em `Core`

**Files:**
- Modify: `lib/core.dart:60-76`
- Test: `test/unit/transacao_model_test.dart` (verificação na Task 2)

**Step 1: Provisionar coleções e colunas no Appwrite**
Utilizar as ferramentas MCP do Appwrite (`appwrite-api`) ou console administrativo no database `Core.databaseId` (`671f6e1600022832cba5`) para criar:
1. Tabela `cartoes_credito` (ID `cartoes_credito`):
   - `userId` (`string`, required, size 255)
   - `nome` (`string`, required, size 255)
   - `modoFechamento` (`string`, required, size 32, default `'dias_antes'`)
   - `diaFechamento` (`integer`, required, default `7`)
   - `diaVencimento` (`integer`, required, default `10`)
   - `limite` (`float`, optional)
   - `contaPagamentoId` (`string`, optional, size 255)
   - `corHex` (`string`, optional, size 16)
   - `arquivado` (`boolean`, required, default `false`)
   - Índice em `userId`.
2. Tabela `faturas` (ID `faturas`):
   - `userId` (`string`, required, size 255)
   - `cartaoCredito` (`relationship` many-to-one para `cartoes_credito`, two-way off ou one-way)
   - `ano` (`integer`, required)
   - `mes` (`integer`, required)
   - `dataFechamento` (`datetime`, required)
   - `dataVencimento` (`datetime`, required)
   - `status` (`string`, required, size 32, default `'aberta'`)
   - `valorTotal` (`float`, required, default `0.0`)
   - `valorPago` (`float`, required, default `0.0`)
   - Índices em `userId` e composto (`cartaoCredito`, `ano`, `mes`).
3. Tabela `transacoes` (`Core.tableTransacoes` = `'671f7a6f000cb3ab17b9'`):
   - `cartaoCredito` (`relationship` many-to-one opcional para `cartoes_credito`)
   - `fatura` (`relationship` many-to-one opcional para `faturas`)
   - `dataCompra` (`datetime`, optional)

**Step 2: Adicionar constantes de tabela em `lib/core.dart`**
```dart
  static const String tableCartoesCredito = 'cartoes_credito';
  static const String tableFaturas = 'faturas';
```
Inserir logo após `static const String tableContatos = 'contatos';` em `lib/core.dart`.

**Step 3: Verificar análise estática**
Run: `fvm flutter analyze`
Expected: `No issues found!`

**Step 4: Commit**
```bash
git add lib/core.dart
git commit -m "feat(financas): register cartoes_credito and faturas table ids in Core"
```

---

### Task 2: Enums e Modelos de Domínio (`CartaoCreditoModel`, `FaturaModel`, `TransacaoModel`)

**Files:**
- Modify: `lib/models/enums.dart:1-89`
- Create: `lib/models/cartao_credito_model.dart`
- Create: `lib/models/fatura_model.dart`
- Modify: `lib/models/transacao_model.dart:1-230`
- Create: `test/unit/cartao_fatura_models_test.dart`
- Modify: `test/unit/transacao_model_test.dart`

**Step 1: Escrever testes que falham para enums e novos modelos**
Criar `test/unit/cartao_fatura_models_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:ppvdigital/models/cartao_credito_model.dart';
import 'package:ppvdigital/models/enums.dart';
import 'package:ppvdigital/models/fatura_model.dart';
import 'package:ppvdigital/models/transacao_model.dart';

void main() {
  group('Enums de Cartão e Fatura', () {
    test('TipoTransacao reconhece pagamento_fatura', () {
      final tipo = TipoTransacao.fromString('pagamento_fatura');
      expect(tipo, TipoTransacao.pagamentoFatura);
      expect(tipo.isPagamentoFatura, isTrue);
      expect(tipo.value, 'pagamento_fatura');
    });

    test('ModoFechamentoCartao faz parse seguro com fallback diasAntes', () {
      expect(ModoFechamentoCartao.fromString('dia_fixo'), ModoFechamentoCartao.diaFixo);
      expect(ModoFechamentoCartao.fromString('dias_antes'), ModoFechamentoCartao.diasAntes);
      expect(ModoFechamentoCartao.fromString(null), ModoFechamentoCartao.diasAntes);
    });

    test('StatusFatura faz parse seguro com fallback aberta', () {
      expect(StatusFatura.fromString('fechada'), StatusFatura.fechada);
      expect(StatusFatura.fromString('parcial'), StatusFatura.parcial);
      expect(StatusFatura.fromString('paga'), StatusFatura.paga);
      expect(StatusFatura.fromString('desconhecido'), StatusFatura.aberta);
    });
  });

  group('CartaoCreditoModel & FaturaModel', () {
    test('CartaoCreditoModel serializa e desserializa corretamente', () {
      final card = CartaoCreditoModel.fromMap({
        r'$id': 'card1',
        'userId': 'u1',
        'nome': 'Nubank',
        'modoFechamento': 'dias_antes',
        'diaFechamento': 7,
        'diaVencimento': 10,
        'limite': 5000.0,
        'contaPagamentoId': 'conta1',
        'corHex': '#7CB9A8',
        'arquivado': false,
      });

      expect(card.id, 'card1');
      expect(card.nome, 'Nubank');
      expect(card.modoFechamentoEnum, ModoFechamentoCartao.diasAntes);
      expect(card.limite, 5000.0);
      expect(CartaoCreditoModel.fromJson(card.toJson()).nome, 'Nubank');
    });

    test('FaturaModel serializa e calcula valorRestante corretamente', () {
      final fatura = FaturaModel.fromMap({
        r'$id': 'fat1',
        'userId': 'u1',
        'cartaoCredito': {r'$id': 'card1'},
        'ano': 2026,
        'mes': 12,
        'dataFechamento': '2026-12-03T00:00:00.000',
        'dataVencimento': '2026-12-10T00:00:00.000',
        'status': 'parcial',
        'valorTotal': 1200.0,
        'valorPago': 450.0,
      });

      expect(fatura.cartaoId, 'card1');
      expect(fatura.competenciaKey, '2026-12');
      expect(fatura.valorRestante, closeTo(750.0, 0.001));
    });

    test('TransacaoModel parseia cartaoCredito, fatura e dataCompra', () {
      final tx = TransacaoModel.fromMap({
        r'$id': 'tx1',
        'descricao': 'Mercado',
        'valor': 150.0,
        'tipo': 'despesa',
        'dataCompetencia': '2026-12-10T00:00:00.000',
        'dataCompra': '2026-11-28T00:00:00.000',
        'consolidada': false,
        'cartaoCredito': {r'$id': 'card1', 'nome': 'Nubank', 'userId': 'u1'},
        'fatura': {
          r'$id': 'fat1',
          'userId': 'u1',
          'cartaoCredito': 'card1',
          'ano': 2026,
          'mes': 12,
          'dataFechamento': '2026-12-03T00:00:00.000',
          'dataVencimento': '2026-12-10T00:00:00.000',
        },
      });

      expect(tx.isCartaoCredito, isTrue);
      expect(tx.cartaoCredito?.id, 'card1');
      expect(tx.fatura?.id, 'fat1');
      expect(tx.dataCompra?.day, 28);
      expect(tx.dataCompra?.month, 11);
    });
  });
}
```

**Step 2: Executar teste para confirmar falha**
Run: `fvm flutter test test/unit/cartao_fatura_models_test.dart`
Expected: FAIL (arquivos/símbolos ainda não existem).

**Step 3: Atualizar `lib/models/enums.dart`**
Adicionar `pagamentoFatura('pagamento_fatura', 'Pagamento de Fatura')` e `bool get isPagamentoFatura => this == TipoTransacao.pagamentoFatura;` em `TipoTransacao`, além de `ModoFechamentoCartao` e `StatusFatura`:
```dart
enum ModoFechamentoCartao {
  diasAntes('dias_antes', 'Dias antes do vencimento'),
  diaFixo('dia_fixo', 'Dia fixo do mês');

  ModoFechamentoCartao(this.value, this.label);
  final String value;
  final String label;

  static ModoFechamentoCartao fromString(String? val) {
    if (val == null) return ModoFechamentoCartao.diasAntes;
    final normalized = val.trim().toLowerCase();
    for (final m in ModoFechamentoCartao.values) {
      if (m.value == normalized) return m;
    }
    return ModoFechamentoCartao.diasAntes;
  }
}

enum StatusFatura {
  aberta('aberta', 'Aberta'),
  fechada('fechada', 'Fechada'),
  parcial('parcial', 'Parcial'),
  paga('paga', 'Paga');

  StatusFatura(this.value, this.label);
  final String value;
  final String label;

  static StatusFatura fromString(String? val) {
    if (val == null) return StatusFatura.aberta;
    final normalized = val.trim().toLowerCase();
    for (final s in StatusFatura.values) {
      if (s.value == normalized) return s;
    }
    return StatusFatura.aberta;
  }

  bool get isPaga => this == StatusFatura.paga;
  bool get isParcial => this == StatusFatura.parcial;
}
```

**Step 4: Criar `lib/models/cartao_credito_model.dart` e `lib/models/fatura_model.dart`**
Implementar `CartaoCreditoModel` e `FaturaModel` com `fromMap`, `fromJson`, `toMap`, `toJson`, `copyWith`, `==` e `hashCode`:
- Em `CartaoCreditoModel`: expor `Color? get cor` (usando `HexColor.fromHex` de `lib/core.dart` quando `corHex` válido) e `ModoFechamentoCartao get modoFechamentoEnum`.
- Em `FaturaModel`: extrair `cartaoId` aceitando tanto `map['cartaoCredito']` como `String` ou `Map` (`$id`/`id`) quanto `map['cartaoId']`; expor `StatusFatura get statusEnum`, `String get competenciaKey` (`'$ano-${mes.toString().padLeft(2, '0')}'`) e `double get valorRestante => (valorTotal - valorPago).clamp(0.0, double.infinity)`.

**Step 5: Estender `lib/models/transacao_model.dart`**
Adicionar `cartaoCredito` (`CartaoCreditoModel?`), `fatura` (`FaturaModel?`) e `dataCompra` (`DateTime?`) com suporte em `fromMap` (aceitando Map ou ID string se necessário), `toMap`, `copyWith`, `==`, `hashCode` e getters convenientes:
```dart
bool get isPagamentoFatura => tipo == TipoTransacao.pagamentoFatura.value;
bool get isCartaoCredito => cartaoCredito != null && !isPagamentoFatura;
```
**Atenção ao `copyWith`:** permitir limpar campos opcionais quando necessário ou usar sentinela / método específico caso troca de conta→cartão limpe `conta` ou `cartaoCredito`.

**Step 6: Executar testes**
Run: `fvm flutter test test/unit/cartao_fatura_models_test.dart test/unit/transacao_model_test.dart`
Expected: PASS

**Step 7: Commit**
```bash
git add lib/models/enums.dart lib/models/cartao_credito_model.dart lib/models/fatura_model.dart lib/models/transacao_model.dart test/unit/cartao_fatura_models_test.dart
git commit -m "feat(financas): add CartaoCreditoModel, FaturaModel and transaction card fields"
```

---

### Task 3: Serviço Puro de Domínio `CartaoFaturaService` (TDD)

**Files:**
- Create: `lib/app/capacitacao/financas/services/cartao_fatura_service.dart`
- Create: `test/unit/cartao_fatura_service_test.dart`

**Step 1: Escrever testes unitários que falham cobrindo todas as regras de negócio**
Criar `test/unit/cartao_fatura_service_test.dart` cobrindo:
1. Cálculo de vencimento ajustando dias > último dia do mês (ex.: dia 31 em fevereiro -> 28 ou 29 em ano bissexto).
2. Cálculo de fechamento no modo `dias_antes` (ex.: vencimento dia 05 com 7 dias antes → 26/02 em mar/2026, 29/03 em abr/2026, 28/04 em mai/2026, além de virada de ano jan/2027 → 29/12/2026).
3. Cálculo de fechamento no modo `dia_fixo` (mesmo mês quando `diaFechamento < diaVencimento`; mês anterior quando `diaFechamento >= diaVencimento`, ajustando mês curto).
4. Determinação automática da competência `(ano, mes)` da fatura a partir de `dataCompra` (compra antes do fechamento entra no ciclo atual; compra no dia do fechamento ou depois avança para o próximo mês).
5. Recálculo de `FaturaModel` (`valorTotal` = soma despesas - receitas/estornos da fatura; `valorPago` = soma pagamentos efetivados `pagamento_fatura`; `status` = `paga`, `parcial`, `fechada` ou `aberta`).
6. Cálculo de limite utilizado e disponível do cartão (soma dos valores em aberto de faturas não pagas / saldo restante).
7. Agrupamento da aba Transações (`agruparTransacoesDiaComFaturas`): agrupa transações de uma mesma fatura no dia de vencimento, calcula contagem, `valorPago` / `valorTotal`, status, e aplica filtro de busca textual (expandindo automaticamente grupos compatíveis).
8. Planejador *dry-run* de migração (`planejarMigracaoContaParaCartao`): detecta dia de vencimento mais frequente, agrupa transações da conta por `YYYY-MM`, converte transferências `contaDestino == contaId` em `pagamento_fatura` da fatura do mês, separa exceções (ex.: transferência saindo da conta) e gera resumo numérico.

**Step 2: Executar teste para confirmar falha**
Run: `fvm flutter test test/unit/cartao_fatura_service_test.dart`
Expected: FAIL

**Step 3: Implementar `lib/app/capacitacao/financas/services/cartao_fatura_service.dart`**
Implementar classe pura `CartaoFaturaService` com métodos estáticos determinísticos e modelos auxiliares imutáveis (`CicloFaturaDatas`, `FaturaGrupoVisual`, `TransacoesDiaAgrupadas`, `MigracaoCartaoPlano`, `MigracaoFaturaPreview`, `MigracaoExcecaoItem`):
- `calcularDataVencimento(int ano, int mes, int diaVencimento)`
- `calcularDatasCiclo({required CartaoCreditoModel cartao, required int ano, required int mes})`
- `determinarCompetenciaParaCompra({required CartaoCreditoModel cartao, required DateTime dataCompra})`
- `listarCompetenciasProximas({required CartaoCreditoModel cartao, required DateTime referencia, int mesesAntes = 6, int mesesDepois = 18})`
- `recalcularFatura({required FaturaModel fatura, required List<TransacaoModel> transacoes, DateTime? hoje})`
- `calcularLimiteUtilizado({required String cartaoId, required List<FaturaModel> faturas, required List<TransacaoModel> transacoes})`
- `agruparTransacoesDiaComFaturas({required List<TransacaoModel> dayTransactions, required Map<String, FaturaModel> faturasById, required Map<String, CartaoCreditoModel> cartoesById, String query = '', Set<String> selectedContaIds = const {}})`
- `sugerirDiaVencimento(List<TransacaoModel> transacoesDaConta)`
- `planejarMigracaoContaParaCartao({required ContaModel contaOrigem, required List<TransacaoModel> todasTransacoesDaConta, required CartaoCreditoModel cartaoConfigurado})`

**Step 4: Executar testes e confirmar aprovação**
Run: `fvm flutter test test/unit/cartao_fatura_service_test.dart`
Expected: PASS (100% dos casos aprovados)

**Step 5: Commit**
```bash
git add lib/app/capacitacao/financas/services/cartao_fatura_service.dart test/unit/cartao_fatura_service_test.dart
git commit -m "feat(financas): add pure CartaoFaturaService with dynamic closing and migration planning"
```

---

### Task 4: Migração do Drift SQLite (`schemaVersion` 6 → 7)

**Files:**
- Modify: `lib/models/local/app_database.dart:158-395`
- Regenerate: `lib/models/local/app_database.g.dart`
- Create: `test/unit/app_database_v7_migration_test.dart`

**Step 1: Escrever teste de schema Drift v7 que falha**
Criar `test/unit/app_database_v7_migration_test.dart` usando `NativeDatabase.memory()` verificando:
- Inserção e leitura em `cartoesCredito` e `faturas`;
- Inserção em `transacaos` com `cartaoCreditoId`, `faturaId` e `dataCompra`;
- `clearAllUserData()` limpa `cartoesCredito` e `faturas` preservando `theme_mode`/`theme_palette`;
- Upgrade simulado de banco v6 para v7 executa sem exceções e preserva linhas existentes.

**Step 2: Executar teste para confirmar falha**
Run: `fvm flutter test test/unit/app_database_v7_migration_test.dart`
Expected: FAIL

**Step 3: Atualizar `lib/models/local/app_database.dart`**
1. Criar tabelas `CartoesCredito` (índices em `userId`, `arquivado`) e `Faturas` (índices em `userId`, `cartaoId`, `ano`, `mes`).
2. Adicionar em `Transacaos`:
   ```dart
   TextColumn get cartaoCreditoId => text().nullable()();
   TextColumn get faturaId => text().nullable()();
   DateTimeColumn get dataCompra => dateTime().nullable()();
   ```
   Com `@TableIndex` em `cartaoCreditoId` e `faturaId`.
3. Atualizar `@DriftDatabase(tables: [..., CartoesCredito, Faturas])` e `schemaVersion => 7`.
4. Implementar `if (from < 7)` em `onUpgrade` criando `cartoesCredito`, `faturas`, adicionando colunas em `transacaos` e criando índices com `try/catch`; adicionar fallback defensivo idempotente em `beforeOpen`.
5. Atualizar `clearAllUserData()` com `await delete(faturas).go(); await delete(cartoesCredito).go();`.

**Step 4: Regenerar código Drift**
Run: `fvm dart run build_runner build --delete-conflicting-outputs`
Expected: Geração concluída de `lib/models/local/app_database.g.dart` sem erros.

**Step 5: Executar testes e confirmar aprovação**
Run: `fvm flutter test test/unit/app_database_v7_migration_test.dart test/drift_financas_repository_test.dart`
Expected: PASS

**Step 6: Commit**
```bash
git add lib/models/local/app_database.dart lib/models/local/app_database.g.dart test/unit/app_database_v7_migration_test.dart
git commit -m "feat(db): bump Drift schema to v7 with CartoesCredito and Faturas"
```

---

### Task 5: Repositórios (`FinancasRepository`, `AppwriteFinancasRepository`, `DriftFinancasRepository`) e Realtime

**Files:**
- Modify: `lib/repositories/financas_repository.dart:1-129`
- Modify: `lib/repositories/appwrite_financas_repository.dart:1-663`
- Modify: `lib/repositories/drift_financas_repository.dart:1-1550`
- Modify: `lib/services/appwrite_realtime_service.dart:25-95`
- Modify: `test/drift_financas_repository_test.dart`
- Modify: `test/unit/financas_controller_test.dart` (atualizar fakes de `FinancasRepository` se houver)

**Step 1: Escrever testes que falham em `test/drift_financas_repository_test.dart`**
Adicionar testes cobrindo:
- `getCartoes` / `createCartao` / `updateCartao` / `deleteCartao` + stream `watchCartoes` + sync incremental `$updatedAt` + reconciliação de exclusões;
- `getFaturas` / `createFatura` / `updateFatura` / `deleteFatura` + stream `watchFaturas` + sync incremental `$updatedAt` + reconciliação de exclusões;
- `getTransacoes` aceitando `cartaoIds` além de `contaIds`, persistindo `cartaoCreditoId`, `faturaId` e `dataCompra` no SQLite e restaurando via `watchTransacoes`;
- `handleRealtimeEvent` para `Core.tableCartoesCredito` e `Core.tableFaturas` (create/update/delete).

**Step 2: Executar testes para confirmar falha**
Run: `fvm flutter test test/drift_financas_repository_test.dart`
Expected: FAIL

**Step 3: Atualizar `FinancasRepository` (`lib/repositories/financas_repository.dart`)**
Adicionar métodos:
- `getCartoes`, `createCartao`, `updateCartao`, `deleteCartao`, `watchCartoes`
- `getFaturas`, `createFatura`, `updateFatura`, `deleteFatura`, `watchFaturas`
- Estender `getTransacoes`, `getActiveTransacaoIdsInMonth` e `watchTransacoes` com `List<String> cartaoIds = const []` (parâmetro opcional com default para manter compatibilidade com chamadas existentes!).

**Step 4: Implementar em `AppwriteFinancasRepository`**
- CRUD completo de `cartoes_credito` e `faturas` (`createCartao` retornando `CartaoCreditoModel`, `createFatura` retornando `FaturaModel`).
- Em `getTransacoes`: **respeitar regra #1** listando explicitamente os campos raiz no `Query.select`:
  ```dart
  final List<String> selectFields = [
    'descricao',
    'valor',
    'tipo',
    'dataCompetencia',
    'dataCompra',
    'consolidada',
    'conta.*',
    'contaDestino.*',
    'cartaoCredito.*',
    'fatura.*',
    'categoria.*',
    'recorrencia.*',
    'devedorContato.*',
    'credorContato.*',
  ];
  ```
- Consultar em chunks de 100 tanto `conta`, `contaDestino` quanto `cartaoCredito` (deduplicando por `$id`), tanto em `getTransacoes` quanto em `getActiveTransacaoIdsInMonth`.

**Step 5: Implementar em `DriftFinancasRepository` e `AppwriteRealtimeService`**
- Conversores `CartaoCredito` / `Fatura` ↔ modelos de domínio, `_upsertCartoes`, `_upsertFaturas`, sync incremental por `$updatedAt`, reconciliação de exclusões protegendo fila offline (`pendingIds`), `_applyBatchLocally` suportando `Core.tableCartoesCredito`, `Core.tableFaturas` e campos `cartaoCredito`/`fatura`/`dataCompra` em `Core.tableTransacoes`.
- Em `watchTransacoes`: juntar `CartoesCredito` e `Faturas` locais para reconstruir `TransacaoModel.cartaoCredito` e `TransacaoModel.fatura`.
- Em `AppwriteRealtimeService.startSubscription`: adicionar canais de `Core.tableCartoesCredito` e `Core.tableFaturas`.

**Step 6: Executar testes**
Run: `fvm flutter test test/drift_financas_repository_test.dart`
Expected: PASS

**Step 7: Commit**
```bash
git add lib/repositories/financas_repository.dart lib/repositories/appwrite_financas_repository.dart lib/repositories/drift_financas_repository.dart lib/services/appwrite_realtime_service.dart test/drift_financas_repository_test.dart
git commit -m "feat(financas): implement credit card and invoice sync in repositories and realtime"
```

---

### Task 6: `FinancasController` — CRUD, Faturas Lazy, Pagamento Parcial, Lote e Migração (TDD)

**Files:**
- Modify: `lib/app/capacitacao/financas/financas_controller.dart:1-1917`
- Modify: `test/unit/financas_controller_test.dart`

**Step 1: Escrever testes unitários que falham em `test/unit/financas_controller_test.dart`**
Cobrir:
1. Observables manuais `cartoesList` e `faturasList` carregados via streams e sync em `_syncRemoteDataInBackground` (passando `cartaoIds` para `getTransacoes`).
2. `createCartao`, `updateCartao`, `deleteCartao` (arquivar/remover).
3. `obterOuCriarFatura`: cria fatura *lazy* com datas calculadas por `CartaoFaturaService`, reutiliza existente para `(cartaoId, ano, mes)`.
4. `atualizarDatasFatura`: altera `dataFechamento` / `dataVencimento` da fatura e propaga nova `dataCompetencia` para todas as transações daquela fatura em lote.
5. `createTransacao` / `updateTransacao` para compras e parcelas no cartão: calcula fatura de cada parcela, força `consolidada: false`, grava `dataCompra` + `dataCompetencia = fatura.dataVencimento` e recalcula `fatura.valorTotal` + `status`.
6. `registrarPagamentoFatura` (e `excluirPagamentoFatura`): cria `TransacaoModel` tipo `pagamento_fatura`, abate saldo da conta bancária (`contaId`), aceita múltiplos pagamentos parciais, recalcula `valorPago` e `status` (`parcial` / `paga`) da fatura.
7. `batchUpdateTransactions`:
   - `consolidar`: ignora transações com `isCartaoCredito == true`;
   - `dataCompetencia`: para transações de cartão, atualiza `dataCompra` (mantendo `dataCompetencia` na fatura ou movendo para nova fatura quando informado);
   - `cartao`: move entre cartões e recalcula faturas de origem e destino.
8. `migrarContaParaCartao`: executa em lotes de forma idempotente, preserva `$id` e relacionamentos das transações, cria faturas e pagamentos, e remove ou zera a conta antiga conforme opção.

**Step 2: Executar testes para confirmar falha**
Run: `fvm flutter test test/unit/financas_controller_test.dart`
Expected: FAIL

**Step 3: Implementar em `lib/app/capacitacao/financas/financas_controller.dart`**
Seguir estritamente a regra de MobX manual (`mobx.ObservableList`, mutações sempre dentro de `mobx.runInAction`).
Extrair helper `_recalcularFaturaOps(String faturaId)` para reutilização consistente após criar/editar/excluir compra ou pagamento de fatura.

**Step 4: Executar testes e confirmar aprovação**
Run: `fvm flutter test test/unit/financas_controller_test.dart`
Expected: PASS

**Step 5: Commit**
```bash
git add lib/app/capacitacao/financas/financas_controller.dart test/unit/financas_controller_test.dart
git commit -m "feat(financas): add credit card, invoice, partial payment and migration flows to FinancasController"
```

---

### Task 7: Backup e Restore (`BackupPayloadModel`, `BackupService`, `RestoreService`)

**Files:**
- Modify: `lib/models/backup/backup_payload_model.dart:1-225`
- Modify: `lib/services/backup/backup_service.dart:65-257`
- Modify: `lib/services/backup/restore_service.dart:100-339`
- Modify: `test/unit/models/backup_payload_model_test.dart`
- Modify: `test/unit/services/backup_service_test.dart`
- Modify: `test/unit/services/restore_service_test.dart`

**Step 1: Escrever testes que falham para backup/restore de cartões e faturas**
- `BackupPayloadModel`: reconhece chaves `'cartoesCredito'` e `'faturas'`, mantém retrocompatibilidade quando JSON antigo não contém essas chaves.
- `BackupService.generateBackup`: coleta `Core.tableCartoesCredito` e `Core.tableFaturas` filtrados por `userId`.
- `RestoreService`: limpa (no `cleanReplace`) e restaura `cartoesCredito` antes de `faturas`, e `faturas` antes de `transacoes`, preservando integridade referencial.

**Step 2: Executar testes para confirmar falha**
Run: `fvm flutter test test/unit/models/backup_payload_model_test.dart test/unit/services/backup_service_test.dart test/unit/services/restore_service_test.dart`
Expected: FAIL

**Step 3: Implementar alterações em `BackupPayloadModel`, `BackupService` e `RestoreService`**
Manter contagem/resumo retrocompatível em `BackupSummary` e ordem de restauração respeitando dependências (`contas`, `cartoesCredito` → `faturas` → `transacaoRecorrencias` → `transacoes` → `divisaoTransacoes`).

**Step 4: Executar testes e confirmar aprovação**
Run: `fvm flutter test test/unit/models/backup_payload_model_test.dart test/unit/services/backup_service_test.dart test/unit/services/restore_service_test.dart`
Expected: PASS

**Step 5: Commit**
```bash
git add lib/models/backup/backup_payload_model.dart lib/services/backup/backup_service.dart lib/services/backup/restore_service.dart test/unit/models/backup_payload_model_test.dart test/unit/services/backup_service_test.dart test/unit/services/restore_service_test.dart
git commit -m "feat(backup): include cartoesCredito and faturas in backup and restore"
```

---

### Task 8: Dashboard Financeiro (`FinancasDashboardLogic`) e Exportação (`TransactionExportService`)

**Files:**
- Modify: `lib/app/capacitacao/financas/services/financas_dashboard_logic.dart:530-1700`
- Modify: `lib/app/capacitacao/financas/services/transaction_export_service.dart:1-198`
- Modify: `test/unit/financas_dashboard_logic_test.dart`
- Modify: `test/unit/transaction_export_service_test.dart`

**Step 1: Escrever testes unitários que falham**
Em `test/unit/financas_dashboard_logic_test.dart`:
- Compras de cartão entram no termômetro do mês pelo status da fatura: `paga` (100% efetivada), `aberta`/`fechada` (100% prevista), `parcial` (proporcional a `valorPago / valorTotal`, ou `valorPago` efetivado + restante previsto).
- `pagamento_fatura` tem impacto `0,0` quando `selectedContaIds` está vazio (sem duplicar despesa), e impacto `-valor` quando filtrado especificamente pela conta bancária pagadora.
- Filtro por `selectedCartaoIds` isola apenas compras daqueles cartões.
Em `test/unit/transaction_export_service_test.dart`:
- Exportação (WhatsApp e CSV/texto) inclui nome do cartão/fatura e `dataCompra` quando transação é de cartão.

**Step 2: Executar testes para confirmar falha**
Run: `fvm flutter test test/unit/financas_dashboard_logic_test.dart test/unit/transaction_export_service_test.dart`
Expected: FAIL

**Step 3: Implementar em `FinancasDashboardLogic` e `TransactionExportService`**
- Adicionar parâmetro opcional `Set<String> selectedCartaoIds = const {}` e `Map<String, FaturaModel> faturasById = const {}` em `FinancasDashboardLogic.buildSnapshot` (mantendo assinaturas existentes retrocompatíveis).
- Atualizar `matchesSelectedContas` / `_impactoTransacao` / cálculo do termômetro para tratar `pagamento_fatura` e faturas parciais/pagas.
- Atualizar `TransactionExportService` para incluir cartão, fatura e data da compra formatada (`dd/MM/yyyy`).

**Step 4: Executar testes e confirmar aprovação**
Run: `fvm flutter test test/unit/financas_dashboard_logic_test.dart test/unit/transaction_export_service_test.dart`
Expected: PASS

**Step 5: Commit**
```bash
git add lib/app/capacitacao/financas/services/financas_dashboard_logic.dart lib/app/capacitacao/financas/services/transaction_export_service.dart test/unit/financas_dashboard_logic_test.dart test/unit/transaction_export_service_test.dart
git commit -m "feat(financas): support credit cards and partial invoice payments in dashboard and export"
```

---

### Task 9: Tela de Cartão (`CriarEditarCartaoPage`) e Modal de Faturas (`CartaoFaturaModal`)

**Files:**
- Create: `lib/app/capacitacao/criar_editar_cartao_page.dart`
- Modify: `lib/routes.g.dart` (via `fvm dart run routefly` ou registro da rota `/capacitacao/criar_editar_cartao`)
- Create: `lib/app/capacitacao/financas/widgets/cartao_fatura_modal.dart`
- Create: `test/widget/criar_editar_cartao_page_test.dart`
- Create: `test/widget/cartao_fatura_modal_test.dart`

**Step 1: Escrever testes de widget que falham**
- `criar_editar_cartao_page_test.dart`: valida criação/edição de cartão, alternância `Dias antes do vencimento` vs `Dia fixo`, prévia em tempo real do fechamento calculado para o mês atual, seleção de cor da cartela `AppColors.customizablePastelColors`, limite opcional, conta de pagamento padrão e arquivar/excluir.
- `cartao_fatura_modal_test.dart`: valida abertura do modal com seletor `< Mês/Ano >` de faturas, exibição de datas de fechamento/vencimento com botão de edição pontual, barra de progresso pago/restante, lista de transações da fatura, abertura do diálogo **"Pagar fatura"** pré-preenchido com `valorRestante` e aceitando pagamento parcial, e layout sem overflow em viewport `360x720` e `1280x800`.

**Step 2: Executar testes para confirmar falha**
Run: `fvm flutter test test/widget/criar_editar_cartao_page_test.dart test/widget/cartao_fatura_modal_test.dart`
Expected: FAIL

**Step 3: Implementar `CriarEditarCartaoPage` e `CartaoFaturaModal`**
**Obrigatório:** consultar `docs/design_system.md` e usar exclusivamente `AppColors`, `AppSpacing`, `AppRadius`, `AppShadows`, `AppDecorations` e `AppTypography` (zero cores saturadas hardcoded).
- `CriarEditarCartaoPage` segue o mesmo padrão `DialogRoute` + `routeBuilder` das demais telas `criar_editar_*`.
- `CartaoFaturaModal` apresenta:
  - Cabeçalho com resumo de limite e botões **Editar cartão** e **+ Nova compra**;
  - Seletor `< Mês/Ano >` reutilizando estética do `SeletorMesWidget`;
  - Card resumo da fatura (Fechamento, Vencimento editável, Total, Pago, Restante, Badge de status, botão **Pagar fatura** e lista de pagamentos já realizados com opção de estornar/excluir pagamento);
  - Lista de compras/estornos da fatura com categoria, `dataCompra`, parcela e toque para editar.

**Step 4: Executar geração de rotas (se aplicável) e testes**
Run: `fvm flutter test test/widget/criar_editar_cartao_page_test.dart test/widget/cartao_fatura_modal_test.dart`
Expected: PASS

**Step 5: Commit**
```bash
git add lib/app/capacitacao/criar_editar_cartao_page.dart lib/routes.g.dart lib/app/capacitacao/financas/widgets/cartao_fatura_modal.dart test/widget/criar_editar_cartao_page_test.dart test/widget/cartao_fatura_modal_test.dart
git commit -m "feat(financas): add CriarEditarCartaoPage and CartaoFaturaModal with pastel design system"
```

---

### Task 10: Adaptação de `CriarEditarTransacaoPage` para Cartão de Crédito (TDD)

**Files:**
- Modify: `lib/app/capacitacao/criar_editar_transacao_page.dart:1-1641`
- Modify: `test/app/capacitacao/criar_editar_transacao_page_test.dart`

**Step 1: Escrever testes de widget que falham em `test/app/capacitacao/criar_editar_transacao_page_test.dart`**
- Ao selecionar `Despesa` ou `Receita` (estorno) e alternar para **Cartão de Crédito**:
  - Toggle de `Consolidada / Efetivada` é ocultado;
  - Campo de data exibe rótulo **Data da Compra**;
  - Dropdown **Fatura** é calculado automaticamente a partir da `dataCompra` + fechamento do cartão e permite troca manual para outra fatura;
  - Ao alterar `dataCompra` após a data de fechamento, a fatura sugerida atualiza automaticamente para o mês seguinte;
  - Parcelamento cria parcelas vinculadas às faturas subsequentes.
- Aceita argumento inicial `cartaoCredito` (vindo do botão `+ Nova compra` dentro do `CartaoFaturaModal`).

**Step 2: Executar testes para confirmar falha**
Run: `fvm flutter test test/app/capacitacao/criar_editar_transacao_page_test.dart`
Expected: FAIL

**Step 3: Implementar suporte a cartão em `CriarEditarTransacaoPage`**
Manter 100% compatível o fluxo atual de Conta e Transferência. Ao salvar compra/estorno no cartão, chamar o fluxo de cartão no `FinancasController` garantindo `consolidada: false`, `dataCompra` e `fatura`.

**Step 4: Executar testes e confirmar aprovação**
Run: `fvm flutter test test/app/capacitacao/criar_editar_transacao_page_test.dart`
Expected: PASS

**Step 5: Commit**
```bash
git add lib/app/capacitacao/criar_editar_transacao_page.dart test/app/capacitacao/criar_editar_transacao_page_test.dart
git commit -m "feat(financas): support credit card purchases and automatic invoice selection in transaction form"
```

---

### Task 11: Aba `Cartões` (Mobile-Safe) e Fatura Colapsada em `FinancasLayout`

**Files:**
- Modify: `lib/app/capacitacao/financas/financas_layout.dart:1-1903`
- Create: `lib/app/capacitacao/financas/widgets/fatura_colapsada_tile.dart`
- Create: `test/widget/financas_layout_cartoes_test.dart`

**Step 1: Escrever testes de widget que falham em `test/widget/financas_layout_cartoes_test.dart`**
Cobrir:
1. `TabBar` com 6 abas (`Dashboard`, `Transações`, `Contas`, `Cartões`, `Categorias`, `Contatos`) renderiza sem overflow/quebra em viewport mobile (`360x720`) e desktop (`1280x800`).
2. Aba **Cartões** lista os cartões com fatura atual, barra de limite e abre `CartaoFaturaModal` ao tocar no card.
3. Na aba **Transações**, no dia do vencimento da fatura, múltiplas compras do mesmo cartão aparecem **colapsadas por padrão** em `FaturaColapsadaTile` (exibindo nome da fatura, contagem, pago/total, badge de status e valor total).
4. Ao tocar no card da fatura colapsada, expande revelando as transações individuais com checkbox, categoria e clique para editar; atalho **"Pagar fatura"** abre o fluxo de pagamento; busca por texto expande automaticamente o grupo compatível.
5. Ações em lote com transações de cartão selecionadas: oculta ou desabilita `Consolidar`/`Desconsolidar` (ou exibe aviso ao usuário) e `Trocar Data` altera `dataCompra`.
6. Painel de filtros inclui filtro multi-seleção por **Cartões**.

**Step 2: Executar testes para confirmar falha**
Run: `fvm flutter test test/widget/financas_layout_cartoes_test.dart`
Expected: FAIL

**Step 3: Criar `FaturaColapsadaTile` e atualizar `FinancasLayout`**
- `TabController(length: 6, ...)` com `isScrollable: isNarrowMobile` (`MediaQuery.of(context).size.width < 600`) e `tabAlignment: isNarrowMobile ? TabAlignment.start : null`.
- `ExpandableFab` com botão adicional **`Cartão`** (`Icons.credit_card`).
- Usar `CartaoFaturaService.agruparTransacoesDiaComFaturas` para montar os slivers do dia na aba Transações e manter `Set<String> _expandedFaturaKeys` para estado expandir/colapsar (colapsado por padrão, auto-expandido quando `_descricaoQuery.trim().isNotEmpty`).
- Utilizar exclusivamente tokens do Design System (`AppColors`, `AppSpacing`, `AppRadius`, `AppShadows`, `AppDecorations`).

**Step 4: Executar testes e confirmar aprovação**
Run: `fvm flutter test test/widget/financas_layout_cartoes_test.dart`
Expected: PASS

**Step 5: Commit**
```bash
git add lib/app/capacitacao/financas/financas_layout.dart lib/app/capacitacao/financas/widgets/fatura_colapsada_tile.dart test/widget/financas_layout_cartoes_test.dart
git commit -m "feat(financas): add mobile-safe Cartoes tab and collapsible invoice groups in FinancasLayout"
```

---

### Task 12: Assistente de Migração ("Converter em Cartão de Crédito")

**Files:**
- Create: `lib/app/capacitacao/financas/widgets/migrar_conta_cartao_dialog.dart`
- Modify: `lib/app/capacitacao/criar_editar_conta_page.dart:170-288`
- Create: `test/widget/migrar_conta_cartao_dialog_test.dart`

**Step 1: Escrever testes de widget que falham em `test/widget/migrar_conta_cartao_dialog_test.dart`**
- Botão **"Converter em Cartão de Crédito"** visível apenas ao editar uma conta existente em `CriarEditarContaPage`.
- Etapa 1 (Configuração): pré-preenche nome da conta, sugere dia de vencimento detectado, permite escolher modo de fechamento, limite, conta de pagamento e cor pastel.
- Etapa 2 (Prévia *Dry-Run*): exibe contagem de faturas a gerar, transações a migrar, pagamentos detectados (`contaDestino == contaId`), eventuais exceções, botão de atalho de backup e switch "Excluir conta antiga após migrar".
- Etapa 3 (Execução): dispara `migrarContaParaCartao`, exibe progresso e conclui com feedback de sucesso.

**Step 2: Executar testes para confirmar falha**
Run: `fvm flutter test test/widget/migrar_conta_cartao_dialog_test.dart`
Expected: FAIL

**Step 3: Implementar `MigrarContaCartaoDialog` e integrar em `CriarEditarContaPage`**
Seguir estritamente `docs/design_system.md` e tokens de `lib/design_system/`.

**Step 4: Executar testes e confirmar aprovação**
Run: `fvm flutter test test/widget/migrar_conta_cartao_dialog_test.dart`
Expected: PASS

**Step 5: Commit**
```bash
git add lib/app/capacitacao/financas/widgets/migrar_conta_cartao_dialog.dart lib/app/capacitacao/criar_editar_conta_page.dart test/widget/migrar_conta_cartao_dialog_test.dart
git commit -m "feat(financas): add in-app wizard to migrate legacy accounts to credit cards"
```

---

### Task 13: Documentação (`README.md`), Análise Estática e Cobertura Final

**Files:**
- Modify: `README.md`
- Modify: `docs/plans/task.md`

**Step 1: Avaliar e atualizar `README.md`**
Documentar as novas coleções (`cartoes_credito`, `faturas`), o schema Drift v7, as regras de cálculo dinâmico de fechamento/pagamento parcial e o fluxo do assistente de migração.

**Step 2: Rodar análise estática completa**
Run: `fvm flutter analyze`
Expected: `No issues found!`

**Step 3: Rodar suíte completa de testes com cobertura**
Run: `fvm flutter test --coverage`
Expected: Todos os testes passando e cobertura dos novos arquivos próxima de 100%.

**Step 4: Atualizar `docs/plans/task.md` e commitar**
```bash
git add README.md docs/plans/task.md
git commit -m "docs(financas): document credit card and invoice architecture and verification"
```
