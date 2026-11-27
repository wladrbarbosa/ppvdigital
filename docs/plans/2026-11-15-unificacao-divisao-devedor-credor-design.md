# Design Document: Unificação de Divisão de Valores e Devedor/Credor

Data: 2026-11-15  
Status: Aprovado

## 1. Visão Geral e Contexto

Na tela de criação/edição de transações (`CriarEditarTransacaoPage`) e no controlador financeiro (`FinancasController`), existiam anteriormente dois mecanismos paralelos para registrar transações envolvendo terceiros:
1. Dropdowns manuais de `Devedor Contato` e `Credor Contato` (sempre visíveis, permitindo combinações contraditórias).
2. Lista de `Divisão de Valores (Pesos)` + seletor `Quem pagou? / Quem recebeu?` (sempre ocupando espaço mesmo em transações individuais, sem feedback de valor calculado em `R$`/`%`, sem suporte a recorrências e gerando reembolsos consolidados quando a despesa original estava consolidada).

Este documento especifica a unificação conceitual e visual de ambos os recursos em um único fluxo guiado (**Participação na Transação**), preservando compatibilidade integral com o esquema atual do Appwrite e do Drift SQLite.

---

## 2. Regras de Negócio Unificadas

### 2.1. Os 3 Modos de Participação (Despesa e Receita)
Para transações do tipo `transferencia`, a seção de participação permanece oculta. Para `despesa` e `receita`, o usuário escolhe entre 3 modos:

1. **Individual (Padrão):**
   - Não exibe campos extras. Atribui 100% ao contato do próprio usuário (`Eu`).
2. **Dividir:**
   - Exibe o seletor **"Quem pagou?"** (Despesa) ou **"Quem recebeu?"** (Receita), a lista de participantes com campo `Peso` e visualização em tempo real do percentual e valor em `R$` (`50% • R$ 50,00`), além de um resumo do efeito ao salvar.
3. **Devedor / Credor (100% de terceiro ou para terceiro):**
   - Atalho direto para transações sem divisão fracionada: o usuário escolhe o **Contato** e a relação:
     - **Despesa:**
       - *Ele me deve (Eu paguei por ele)* → Cria a despesa principal (100% atribuída ao contato na divisão) e gera automaticamente a receita **Prevista** `"Reembolso: <descrição>"` com `devedorContato = Contato`.
       - *Eu devo a ele (Ele pagou por mim)* → Cria a despesa vinculada ao `credorContato = Contato`.
     - **Receita:**
       - *Ele me deve (Valor a receber dele)* → Cria a receita vinculada ao `devedorContato = Contato`.
       - *Eu devo repassar (Recebi por ele)* → Cria a receita principal (100% atribuída ao contato na divisão) e gera automaticamente a despesa **Prevista** `"Reembolso: <descrição>"` com `credorContato = Contato`.

### 2.2. Reembolsos Sempre Previstos (`consolidada: false`)
- Quando o usuário paga (ou recebe) por outra pessoa (total ou parcialmente), apenas a transação principal impacta o saldo da conta bancária (se marcada como `consolidada`).
- Todas as transações geradas de `"Reembolso: ..."` nascem obrigatoriamente com `consolidada: false` (**Prevista**) e **nunca** alteram o saldo da conta na criação. O usuário consolida ("efetiva") o reembolso quando o acerto financeiro realmente ocorrer.

### 2.3. Suporte a Recorrências Divididas
- Quando uma transação com participação de terceiros é criada como **Recorrente** (finita ou infinita):
  - **Usuário pagou/recebeu:** além da série recorrente principal, é criada uma série recorrente paralela de `"Reembolso: ..."` (também com `consolidada: false` em todas as parcelas e `devedorContato`/`credorContato` preenchidos), permitindo que a Cloud Function `process_recurrent_transactions` dê continuidade automática a ambas as séries nas recorrências infinitas.
  - **Outro contato pagou/recebeu:** gera a série recorrente de `"Partilha: ..."` apenas com o valor correspondente à cota do usuário e o vínculo de `credorContato`/`devedorContato`.

---

## 3. Governança de Design System
- Todos os novos componentes visuais em `CriarEditarTransacaoPage` devem aderir estritamente aos tokens de `lib/design_system/design_system.dart` (`AppColors`, `AppSpacing`, `AppRadius`, `AppDecorations`).
- Cores semânticas duras inline (`Colors.red`, `Colors.green`, `Colors.grey`) devem ser substituídas pelos tokens pastéis do Design System.
