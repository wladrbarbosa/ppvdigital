# Design: Seletor de Valor de Referência em Hábitos e Tarefas

**Data:** 2026-12-11
**Status:** Aprovado

## 1. Objetivo

Permitir que, ao cadastrar ou editar hábitos e tarefas (`CriarHabitoTarefaPage`), além de digitar manualmente o valor no campo de cada meta, o usuário possa abrir uma lista pesquisável para selecionar um hábito ou tarefa existente e copiar seu valor numérico de referência (sem criar vínculo permanente no banco de dados). Todos os hábitos e tarefas com o mesmo valor absoluto do item em criação/edição devem receber destaque visual harmônico com o Design System *Pastel & Leveza*.

## 2. Decisões Aprovadas

- **Semântica do valor de referência:** Cópia apenas do valor numérico absoluto para o campo de texto da meta (`valorController`), mantendo-o livremente editável e sem vínculo permanente no Appwrite/Drift.
- **Ordenação da lista:** Sempre ordenada do **menor valor absoluto para o maior**, com desempate alfabético por nome e índice da meta.
- **Abrangência e status:** Exibição de todos os hábitos e tarefas (ativos, tarefas concluídas e itens arquivados), com filtros rápidos (`Todos`, `Hábitos`, `Tarefas`), diferenciação visual clara para cada status e comparação pelo **valor absoluto** da meta.
- **Abordagem escolhida:** Botão `IconButton` no `suffixIcon` do campo `Valor` que abre o modal dedicado `ValorReferenciaPickerDialog` (alinhado ao padrão já consolidado de `AppIconPickerDialog`), apoiado pela lógica pura `ValorReferenciaHelper`.

## 3. Arquitetura e Componentes

### 3.1. `ValorReferenciaHelper` (`lib/app/capacitacao/tarefas_habitos/valor_referencia_helper.dart`)
- Modelos e enums puros:
  - `ValorReferenciaStatus`: `ativo`, `concluido`, `arquivado`.
  - `ValorReferenciaTipoFiltro`: `todos`, `habito`, `tarefa`.
  - `ValorReferenciaEntry`: representa uma meta individual de um `TarefaHabitoModel` (para suportar itens com múltiplas metas), expondo `valorAbsoluto`, `valorOriginal`, `isHabitoNegativo`, `status`, `isSameValue`, `isEditingItem`, metadados de categoria (`categoriaNome`, `categoriaCor`, `categoriaIcone`) e posição da meta (`metaIndex`, `totalMetas`).
- Funções puras:
  - `parseValorAtual`: interpreta o texto atual do campo via `evaluateMathExpression` retornando o valor absoluto (aceitando decimais com vírgula pt-BR, ponto ou expressões simples).
  - `formatValorParaCampo` / `formatValorDisplay`: formatação segura para edição no campo (sem separador de milhar com ponto, evitando ambiguidade no `evaluateMathExpression`) e exibição amigável em pt-BR na lista.
  - `normalizeSearchText`: normalização sem acentos e *case-insensitive*.
  - `buildEntries`: aplica filtros por tipo, busca multi-token (nome, categoria, status, tipo e valor), calcula `isSameValue` por tolerância decimal (`1e-6`) e `isEditingItem`, e ordena de forma estritamente crescente por `valorAbsoluto`.

### 3.2. `ValorReferenciaPickerDialog` (`lib/app/capacitacao/tarefas_habitos/valor_referencia_picker_dialog.dart`)
- Diálogo modal seguindo estritamente os tokens de `lib/design_system/` (`AppColors`, `AppSpacing`, `AppRadius`, `AppShadows`, `AppDecorations`, `AppIcons`) para temas Claro e Escuro:
  - Resumo no topo com pílula do valor atual e contador de itens com mesmo valor.
  - Indicador não bloqueante (`LinearProgressIndicator`) durante sincronização em segundo plano e `CircularProgressIndicator` se a lista local ainda estiver carregando vazia.
  - Campo de busca com botão de limpar, chips de filtro (`Todos`, `Hábitos`, `Tarefas` + filtro combinável `Ativos` para exibir apenas itens ativos e não concluídos) e indicador visual de ordenação `Menor → Maior`.
  - Cartões diferenciados por status (`Ativo` em azul informativo pastel, `Concluída` em verde sucesso pastel, `Arquivado` em amarelo suave e superfície mais discreta) e badge `Negativo` em rosa pastel para hábitos negativos.
  - Destaque visual imediato para todos os itens com `isSameValue == true` usando `AppColors.primaryContainerLight` / `primaryContainerDark`, borda destacada `AppColors.primaryLight` / `primaryDark` (`1.5dp`), sombra `AppShadows.soft`, selo `"Mesmo valor"` e pílula numérica em destaque.
  - Selo `"Em edição"` (`AppColors.secondaryContainerLight` / `secondaryContainerDark`) quando o item corresponde ao registro aberto para edição.

### 3.3. Integração em `CriarHabitoTarefaPage` (`lib/app/capacitacao/criar_editar_habito_tarefa_page.dart`)
- Aciona carregamento de `Core.maybeTarefasHabitosController?.loadDocuments()` no `initState` se a lista estiver vazia.
- Unifica o campo de valor de cada meta (hábito positivo, hábito negativo e tarefa) em `_buildValorField(MetaItem meta)` com `IconButton` (`Icons.manage_search_rounded`, tooltip `'Usar valor de referência'`).
- Alinha a inicialização e validação do campo de valor com `ValorReferenciaHelper.formatValorParaCampo` e `ValorReferenciaHelper.parseValorAtual`.

## 4. Estratégia de Testes

- Testes unitários em `test/unit/valor_referencia_helper_test.dart` cobrindo parsing, formatação pt-BR, normalização, ordenação crescente, comparação absoluta, múltiplas metas e status.
- Testes de widget em `test/widget/valor_referencia_picker_dialog_test.dart` cobrindo destaque de mesmo valor, diferenciação de status, filtros, busca, seleção, loading states, tema escuro e viewport estreita (360px).
- Testes de integração de widget em `test/app/capacitacao/criar_editar_habito_tarefa_page_test.dart` cobrindo criação/edição de hábitos (positivos/negativos), tarefas e múltiplas metas com o seletor.

