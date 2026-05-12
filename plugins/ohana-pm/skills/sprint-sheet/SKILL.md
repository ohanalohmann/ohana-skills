---
name: sprint-sheet
description: Gera o bloco TSV pronto-pra-colar na planilha "Sprints - 2026" do projeto Fazenda Guanabara (FG), buscando as issues da sprint indicada no Jira (Cheesecake Labs) e formatando o output em 3 colunas (Código com fórmula HYPERLINK, Descrição, Pontos) prontas para colar na célula B7 da aba da sprint correspondente. Use SEMPRE que o usuário invocar /sprint-sheet, /populate-sprint, pedir para "puxar tarefas da sprint X pra planilha", "gerar TSV da sprint", "popular sprint no sheets", "listar issues da sprint do FG", ou mencionar copiar/colar issues de sprint na planilha de sprints — mesmo que não cite Jira ou TSV explicitamente. Esta skill automatiza o passo manual de listar issues do board, copiar códigos, descrições e pontos para a aba da sprint na planilha. Não pergunte nada antes de buscar — execute a busca direto e apresente o bloco para colar.
---
<!-- version: 2026-05-12 -->

# Sprint Sheet (FG)

Skill para gerar o bloco de tarefas de uma sprint do projeto **Fazenda Guanabara (FG)** em formato TSV pronto pra colar na planilha [Sprints - 2026](https://docs.google.com/spreadsheets/d/1vgf9GQuoLXWR-xfqDfT_Plteqywi87tp/edit), na célula B7 da aba da sprint correspondente.

## Quando usar

Sempre que o usuário pedir para popular uma sprint na planilha, listar tarefas de uma sprint do FG no formato da planilha, ou invocar `/sprint-sheet`. Trigger funciona com qualquer formato de input:
- "puxa as tarefas da Sprint 9 pra planilha"
- "/sprint-sheet 8"
- "gera o TSV da sprint atual"
- link ou key de uma issue da sprint (ex: FG-2939)

## Workflow

### 1. Identificar a sprint

A skill aceita 3 formas de input:

1. **Número da sprint** (ex: "Sprint 8", "sprint 9", "8"): buscar pelo nome `Sprint N` no Jira
2. **Link/key de uma issue** (ex: `FG-2939`, `https://cheesecakelabs.atlassian.net/browse/FG-2939`): buscar a issue, ler o campo `customfield_10008` e extrair o sprint ID e nome
3. **Sem input específico** ("sprint atual", "sprint ativa"): usar `sprint in openSprints()`

Para resolver o sprint ID corretamente (importante: existem sprints com mesmo nome em anos diferentes — "Sprint 8" pode ser de 2025 ou 2026), sempre prefira o **ID numérico** (ex: 5955) na query JQL final, que é único.

**Como obter o ID quando o usuário só dá o nome:**
- Buscar 1 issue qualquer com `project = FG AND sprint = "Sprint N"` (limit 1) e priorizar o resultado cujo `customfield_10008` tem `state = active` ou `state = future` (ignora sprints fechadas com mesmo nome de anos anteriores)
- Extrair o `id` do array em `customfield_10008`

### 2. Buscar as issues no Jira

cloudId fixo: `b9e91038-c35a-4c0e-9326-f49612307864` (Cheesecake Labs Atlassian)

Tool: `mcp__claude_ai_Atlassian__searchJiraIssuesUsingJql`

```
jql: project = FG AND sprint = <SPRINT_ID> ORDER BY issuetype, key
fields: ["summary", "status", "customfield_10026", "customfield_10008", "issuetype", "assignee"]
maxResults: 100
```

Campos relevantes:
- `customfield_10026` = Story Points (Pontos)
- `customfield_10008` = Sprint (array com objeto contendo `id`, `name`, `state`, `startDate`, `endDate`)
- `issuetype.name` = tipo (Feature, Improvement, Bug, Task, Sub-task)
- `status.name` = status (Backlog, Developing, Done, Archived, etc.)

### 3. Filtrar e ordenar

**Excluir** da listagem:
- Issues com `issuetype.name == "Sub-task"` (sub-tasks não entram na planilha — são detalhamento interno)
- Issues com `status.name == "Archived"` (saíram da sprint, não devem ser listadas)

**Manter mas sinalizar** ao usuário no preâmbulo:
- Issues com pontos null/vazio (entram com 0 pontos e vale alertar)
- Issues com `status.name` diferente de Backlog antes do `startDate` da sprint (adiantamento ou Jira desatualizado)

**Reportar separadamente** as issues Archived (não na lista principal, mas em um aviso final): listar quais foram removidas, para o usuário conferir se foi intencional.

**Ordenar por tipo nesta ordem fixa**, mantendo o key crescente dentro de cada grupo:
1. Improvement
2. Feature
3. Bug
4. Task
5. Outros (qualquer tipo não previsto, no final)

Esta ordem foi validada visualmente com o usuário e segue o padrão das sprints anteriores na planilha.

### 4. Gerar output

Apresentar **dois blocos** na resposta:

**Bloco 1: tabela markdown legível** com colunas Código (link clicável) | Descrição | Pontos | Tipo | Status — para o usuário conferir antes de colar.

**Bloco 2: TSV pronto pra colar**, dentro de bloco de código (```), com a coluna Código já como fórmula `=HYPERLINK("https://cheesecakelabs.atlassian.net/browse/<KEY>";"<KEY>")`. Separador entre colunas: **TAB literal** (não espaços). Uma linha por issue.

Formato exato de cada linha do TSV:
```
=HYPERLINK("https://cheesecakelabs.atlassian.net/browse/FG-XXXX";"FG-XXXX")<TAB>Descrição da issue<TAB>Pontos
```

**Importante sobre o separador da fórmula HYPERLINK:** o Google Sheets aceita `;` ou `,` dependendo do locale. Como o usuário usa locale pt-BR, gerar com `;` por padrão e mencionar no rodapé que se der erro ele troca pra `,`.

**Importante sobre aspas duplas em descrições:** se a descrição da issue contiver aspas duplas (ex: prefixo "GGUA"), manter normalmente — o paste no Sheets via TSV trata corretamente. Não escapar.

### 5. Sumário e alertas

Ao final, incluir:

1. **Total de pontos** vs. capacidade planejada (se conseguir extrair o `Tamanho (pontos)` da aba — usuário pode informar ou skill pode pular esta comparação)
2. **Datas da sprint** (`startDate` e `endDate` formatadas)
3. **Alertas** (lista numerada apenas se houver):
   - Issues Archived removidas da listagem (apenas reportar quais e os pontos delas)
   - Issues sem pontos definidos
   - Issues com status avançado antes do início da sprint
4. **Instrução de uso:** "Cole o bloco TSV acima na célula B7 da aba Sprint NN"

## Exemplo de output esperado

```
Sprint 8 (28/04 a 11/05/2026), 12 issues encontradas, total 30 pts.

| Código | Descrição | Pontos | Tipo | Status |
|---|---|---|---|---|
| [FG-2841](...) | Atualizar dependências... | 1 | Improvement | Backlog |
...

Bloco TSV pronto pra colar (cole em B7):

```
=HYPERLINK("https://cheesecakelabs.atlassian.net/browse/FG-2841";"FG-2841")	Atualizar dependências do projeto - Sprint 08	1
=HYPERLINK("https://cheesecakelabs.atlassian.net/browse/FG-2891";"FG-2891")	Configurar prefixo/sufixo "GGUA" no envio de CDN via integração ABCZ	3
...
```

Atenção:
1. FG-2893 (3 pts) está com status Archived e foi removida da listagem — confirme se foi intencional.
2. Se o paste der erro de fórmula, troque `;` por `,` no HYPERLINK (varia por locale).
```

## Observações importantes

- **Não criar arquivos de saída.** O usuário valida copiar/colar do chat (testado e aprovado). Apenas em pedido explícito ("gera o xlsx") gerar arquivo.
- **Não tentar editar o Sheets diretamente.** O arquivo é XLSX no Drive de outra pessoa, sem permissão de write via API. O fluxo aprovado é o usuário copiar do chat e colar no Sheets.
- **Sub-tasks ficam de fora.** Validado: a planilha lista apenas issues top-level. Sub-tasks são detalhamento e não consomem pontos próprios.
- **Sempre incluir o total no preâmbulo** para o usuário comparar com a capacidade planejada da sprint sem precisar somar manualmente.
