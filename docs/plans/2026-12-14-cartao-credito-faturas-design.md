# Design: Controle de Cartões de Crédito e Faturas (Opção C)

**Data:** 2026-12-14
**Status:** Aprovado

## 1. Objetivo e Decisão Arquitetural

Separar o controle de cartões de crédito das contas bancárias comuns, oferecendo uma experiência dedicada para cadastro de cartões, lançamento de compras (à vista e parceladas), cálculo automático de fechamento e vencimento de faturas, pagamentos totais ou parciais e visualização clara na lista de transações (com faturas colapsadas por padrão no dia do vencimento) e em uma nova aba **Cartões**.

**Decisão aprovada (Opção C):** Criar entidades explícitas `CartaoCredito` (`cartoes_credito`) e `Fatura` (`faturas`) no Appwrite e no Drift SQLite, completamente desacopladas de `Contas`, acompanhadas de um assistente de migração dentro do próprio aplicativo (*"Converter em Cartão de Crédito"*) para transformar contas-cartão legadas preservando todo o histórico, categorias, recorrências e divisões com contatos.

---

## 2. Modelo de Dados e Regras Contábeis

### 2.1. `CartaoCreditoModel` (`lib/models/cartao_credito_model.dart`)
- `id`: `String` (`$id` do Appwrite / `remoteId` no Drift)
- `userId`: `String`
- `nome`: `String`
- `modoFechamento`: `ModoFechamentoCartao` (`'dias_antes'` | `'dia_fixo'`)
- `diaFechamento`: `int` (quando `dia_fixo`: dia do mês 1–31; quando `dias_antes`: quantidade de dias corridos antes do vencimento, padrão `7`, faixa recomendada 1–28)
- `diaVencimento`: `int` (dia do mês 1–31)
- `limite`: `double?` (opcional, utilizado para exibir barra de uso e limite disponível)
- `contaPagamentoId`: `String?` (opcional, conta bancária sugerida ao registrar pagamento de fatura)
- `corHex`: `String?` (cor selecionada da cartela `AppColors.customizablePastelColors`)
- `arquivado`: `bool` (padrão `false`, permite desativar o cartão mantendo o histórico)

### 2.2. `FaturaModel` (`lib/models/fatura_model.dart`)
- `id`: `String` (`$id` do Appwrite / `remoteId` no Drift)
- `userId`: `String`
- `cartaoId`: `String` (relação `cartaoCredito` no Appwrite)
- `ano`: `int`
- `mes`: `int` (1–12; forma chave lógica única `cartaoId + ano + mes`)
- `dataFechamento`: `DateTime` (editável pontualmente por fatura)
- `dataVencimento`: `DateTime` (editável pontualmente por fatura)
- `status`: `StatusFatura` (`'aberta'` | `'fechada'` | `'parcial'` | `'paga'`)
- `valorTotal`: `double` (soma das despesas menos estornos/receitas vinculados à fatura)
- `valorPago`: `double` (soma dos pagamentos `pagamento_fatura` efetivados vinculados à fatura)
- Criação sob demanda (*lazy*): a fatura é criada automaticamente quando a primeira compra daquela competência é lançada ou quando um ajuste manual de data é salvo.

### 2.3. Extensão de `TransacaoModel` e `TipoTransacao`
- `TipoTransacao` (`lib/models/enums.dart`): adiciona `pagamentoFatura('pagamento_fatura', 'Pagamento de Fatura')`.
- `TransacaoModel` (`lib/models/transacao_model.dart`) ganha campos opcionais:
  - `cartaoCredito`: `CartaoCreditoModel?`
  - `fatura`: `FaturaModel?`
  - `dataCompra`: `DateTime?` (data real da compra; `dataCompetencia` continua espelhando `fatura.dataVencimento` para manter ordenação cronológica, curva de saldo e parcelamentos consistentes).

### 2.4. Cálculo Dinâmico de Fechamento e Regras Contábeis
- **Fechamento automático (`CartaoFaturaService`):**
  - Modo **`dias_antes`**: calcula `dataVencimento` da competência `(ano, mes)` (limitando ao último dia válido do mês, ex.: 28/29 em fevereiro) e subtrai `N` dias corridos (`Duration(days: N)`), reproduzindo naturalmente a variação de dia de fechamento entre meses de 28, 29, 30 e 31 dias e a virada de mês/ano.
  - Modo **`dia_fixo`**: fixa o fechamento no dia escolhido do mês anterior (ou do próprio mês, se `diaFechamento < diaVencimento`), ajustando para o último dia do mês quando necessário.
  - **Determinação da fatura pela `dataCompra`:** se `dataCompra` for anterior à `dataFechamento` do ciclo corrente (ou `<=` / `<` conforme regra de corte antes do fechamento: compras feitas **no dia do fechamento ou após** entram na próxima fatura; compras **estritamente anteriores** à `dataFechamento` entram na fatura do ciclo atual), a compra é alocada automaticamente na fatura correspondente; caso contrário, avança para a fatura do mês seguinte.
  - **Edição pontual de datas na fatura:** alterar `dataVencimento` ou `dataFechamento` de uma `FaturaModel` atualiza o registro da fatura; quando `dataVencimento` muda, todas as transações vinculadas àquela fatura têm sua `dataCompetencia` propagada em lote.
- **Regras específicas de transações de cartão de crédito:**
  - Compras (`despesa`) e estornos/cashback (`receita`) vinculados a `cartaoCredito` **não possuem consolidação/desconsolidação individual** (`consolidada` não é editável pelo usuário nem nas ações em lote); a quitação se dá exclusivamente pelo pagamento da fatura.
  - Alterar a data de uma transação de cartão (tanto no formulário individual quanto na ação em lote *"Trocar Data"*) altera **`dataCompra`** e recalcula/sugere a fatura correspondente — nunca altera `dataCompetencia` diretamente.
- **Pagamento de fatura (`pagamento_fatura`) e pagamento parcial:**
  - Vinculado a `conta` (conta bancária de origem), `cartaoCredito`, `fatura`, `valor` (total ou parcial) e `dataCompetencia` (data real do pagamento).
  - Na **conta bancária**: abate `-valor` do `saldoAtual` quando efetivado (`consolidada: true`).
  - Na **fatura**: soma `+valor` em `valorPago` (aceitando múltiplos pagamentos parciais de contas e datas diferentes) e atualiza o `status`:
    - `paga` se `valorPago >= valorTotal` (com tolerância decimal de `0.01` quando `valorTotal > 0`);
    - `parcial` se `0 < valorPago < valorTotal`;
    - `fechada` se `valorPago == 0` e hoje `>= dataFechamento`;
    - `aberta` caso contrário.
  - No **fluxo global** (todas as contas): `pagamento_fatura` tem impacto `0,0` (como `transferencia`), impedindo contagem dupla dos gastos já categorizados na fatura.

---

## 3. Experiência do Usuário (UX)

### 3.1. Nova Aba **Cartões** (Mobile-Safe)
- `FinancasLayout` (`lib/app/capacitacao/financas/financas_layout.dart`) passa a ter **6 abas**: `Dashboard`, `Transações`, `Contas`, **`Cartões`**, `Categorias`, `Contatos`.
- Responsividade no mobile: em larguras `< 600px`, o `TabBar` usa `isScrollable: true` e `tabAlignment: TabAlignment.start` para impedir quebra de labels ou overflow horizontal; em larguras maiores, mantém distribuição proporcional.
- `ExpandableFab` recebe a nova opção **`Cartão`** (`Icons.credit_card`).
- Grid responsivo de cartões exibe nome, ícone/faixa na cor pastel do cartão, resumo da **fatura atual** (valor total, vencimento, status) e barra de progresso de **limite utilizado** (quando `limite != null`), seguindo estritamente os tokens de `lib/design_system/`.

### 3.2. Modal do Cartão e Seletor de Faturas (`CartaoFaturaModal`)
- Ao tocar no card de um cartão, abre um modal responsivo (`Dialog` no desktop/tablet, `BottomSheet` / diálogo full-width adaptado no mobile) com:
  1. **Cabeçalho:** nome do cartão, cor pastel, resumo de limite utilizado/disponível e atalhos para **Editar cartão** e **+ Nova compra** (pré-selecionando o cartão).
  2. **Seletor de Faturas:** navegação `< Mês/Ano >` para percorrer faturas passadas, atual e futuras (incluindo parcelas futuras).
  3. **Resumo da Fatura:** datas de **Fechamento** e **Vencimento** (com ação rápida para ajuste pontual da fatura), **Total**, **Pago**, **Restante**, badge de status (`Aberta`, `Fechada`, `Parcial`, `Paga`), botão **"Pagar fatura"** (pré-preenchido com o saldo restante, editável para pagamento parcial, com escolha de conta bancária e data) e listagem resumida dos pagamentos já efetuados.
  4. **Transações da Fatura:** lista de compras/estornos da fatura selecionada com categoria, `dataCompra`, badge de parcela (`X/Y`), chip de divisão e valor, com toque para editar.

### 3.3. Formulário de Transação (`CriarEditarTransacaoPage`)
- Para `despesa` e `receita`, o usuário escolhe o meio de pagamento via seletor segmentado **Conta** | **Cartão de Crédito**.
- Quando **Cartão de Crédito** está selecionado:
  - Oculta o switch/toggle de **Consolidada / Efetivada**.
  - Exibe **Data da Compra** (padrão: hoje) em vez de data de competência livre.
  - Exibe seletor **Fatura** calculado automaticamente a partir da `dataCompra` e das regras do cartão (ex.: `Dezembro/2026 • Venc. 05/12`), permitindo ajuste manual para outra fatura se necessário.
  - Mantém parcelamento e recorrência via `RecorrenciaService`, vinculando automaticamente cada parcela à fatura correspondente dos meses seguintes.

### 3.4. Fatura Colapsada na Aba **Transações**
- No dia do vencimento da fatura dentro da aba **Transações**, todas as transações daquela fatura são consolidadas visualmente em **um único item colapsado por padrão**:
  - **Colapsado:** ícone do cartão (cor pastel), título **"Fatura <Nome do Cartão>"**, subtítulo com quantidade de lançamentos e resumo de pagamento (ex.: `14 lançamentos • Pago R$ 600,00 / R$ 1.850,00`), badge de status (`Aberta` / `Fechada` / `Parcial` / `Paga`), valor total da fatura e ícone expandir (`expand_more` / `expand_less`).
  - **Expandido:** exibe todas as transações individuais da fatura em um bloco indentado, mantendo clique para editar, checkbox para seleção em lote (sem consolidar/desconsolidar), além de atalhos **"Ver fatura"** e **"Pagar fatura"**.
  - **Com busca por texto ativa:** exibe apenas as transações compatíveis e expande automaticamente o bloco para não ocultar o resultado encontrado.

---

## 4. Dashboard, Filtros, Exportação e Assistente de Migração

### 4.1. Dashboard (`FinancasDashboardLogic`)
- **Termômetro Mensal:** compras no cartão entram no mês da fatura (`dataCompetencia`); a parcela efetivada vs prevista segue a proporção paga da fatura (`paga` → 100% efetivada; `parcial` → `valorPago` efetivada + restante prevista; `aberta`/`fechada` → 100% prevista).
- **Fluxo e Curva de Saldo:** `pagamento_fatura` tem impacto `0,0` no fluxo global (sem filtro de conta) e impacto `-valor` quando o usuário filtra especificamente por uma conta bancária (refletindo a saída de caixa na data do pagamento).
- **Projeção de Contas:** mantém foco exclusivo nas contas bancárias reais (patrimônio em caixa), sem misturar saldo/limite de cartão.
- **Categorias, Rigidez, Evolução e Horizonte:** continuam funcionando nativamente sobre todas as compras/parcelas do cartão.

### 4.2. Filtros, Ações em Lote e Exportação
- **Filtros (`FinancasLayout`):** adiciona filtro multi-seleção de **Cartões de Crédito** persistido em `financas_filters`. Na visão global, `pagamento_fatura` fica refletido na fatura colapsada (e aparece como item próprio quando filtrado pela conta bancária de origem ou pelo tipo `Pagamento de Fatura`).
- **Ações em lote:**
  - *Consolidar / Desconsolidar:* ignoram transações de cartão, exibindo mensagem clara ao usuário caso a seleção contenha transações de cartão.
  - *Trocar Data:* para transações de cartão, altera `dataCompra` e atualiza a fatura vinculada.
  - *Trocar Conta/Cartão:* permite mover transações entre cartões ou contas.
- **Exportação (`TransactionExportService`):** inclui identificação de **Cartão / Fatura** e **Data da Compra** nas exportações.

### 4.3. Assistente de Migração ("Converter em Cartão de Crédito")
- Acessível na edição de conta (`CriarEditarContaPage`) por meio do botão **"Converter em Cartão de Crédito"**:
  1. **Configuração:** pré-preenche o nome da conta, detecta e sugere o dia de vencimento mais frequente das transações dessa conta, solicita modo de fechamento (`dias_antes` ou `dia_fixo`), limite opcional, conta padrão de pagamento e cor pastel.
  2. **Prévia (*Dry-Run*):** busca todas as transações da conta diretamente no Appwrite (cobrindo histórico fora do cache local do mês), agrupa compras/estornos por `YYYY-MM` em faturas, identifica transferências `contaDestino == contaId` como `pagamento_fatura` da fatura do mês, lista eventuais exceções (ex.: transferências saindo da conta do cartão), oferece atalho para gerar backup (`BackupService`) e permite escolher entre excluir a conta antiga ou mantê-la zerada.
  3. **Execução idempotente em lotes:** cria o cartão e as faturas (verificando `cartaoId + ano + mes` para evitar duplicidade em caso de retomada), atualiza as transações via `executeBatchOperations` preservando `$id`, `categoria`, `recorrencia`, `divisoes`, `devedorContato` e `credorContato`, recalcula totais/status das faturas e força ressincronização no Drift SQLite.

---

## 5. Arquitetura Técnica, Sync, Backup e Testes

- **Appwrite:** novas coleções `cartoes_credito` e `faturas` registradas em `Core` (`lib/core.dart`); extensão da tabela `transacoes` com `cartaoCredito`, `fatura` e `dataCompra`; `Query.select` sempre listando atributos raiz explicitamente (sem `*` junto a relacionamentos); `getTransacoes` consultando por `contaIds` ou `cartaoIds`.
- **Drift SQLite (`lib/models/local/app_database.dart`):** incremento de `schemaVersion` (`6 → 7`), tabelas `CartoesCredito` e `Faturas` com índices, colunas nullable `cartaoCreditoId`, `faturaId` e `dataCompra` em `Transacaos` e limpeza em `clearAllUserData()`.
- **Sync, Realtime e MobX:** streams reativos `watchCartoes` e `watchFaturas`, sync incremental por `$updatedAt` com reconciliação de exclusões em `DriftFinancasRepository`, assinatura dos 2 novos canais no `AppwriteRealtimeService`, e observables manuais MobX no `FinancasController` com mutações dentro de `mobx.runInAction`.
- **Backup & Restore:** inclusão retrocompatível de `cartoesCredito` e `faturas` em `BackupPayloadModel`, `BackupService` e `RestoreService`.
- **Testes (~100% de cobertura):** testes unitários para modelos, `CartaoFaturaService`, migração Drift, repositórios, `FinancasController`, `FinancasDashboardLogic`, `TransactionExportService` e `BackupService`/`RestoreService`, além de testes de widget para aba **Cartões** (incluindo viewport 360px), modal de fatura, cadastro de cartão/transação, bloco colapsado na aba Transações e assistente de migração, validados por `fvm flutter analyze` e `fvm flutter test --coverage`.
