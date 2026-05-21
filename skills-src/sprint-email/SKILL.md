---
name: sprint-email
description: >
  Automatiza a criação do rascunho de email de planejamento de sprint para o cliente Grupo Guanabara (projeto Fazenda Guanabara / FG).
  Use SEMPRE que o usuário invocar /sprint-email, pedir para "gerar o email de sprint", "avisar o cliente da sprint",
  "criar o email de planejamento", ou mencionar o início de uma sprint no contexto do FG — mesmo que não forneça IDs de tasks.
  Esta skill busca as issues automaticamente no Jira a partir de uma issue de referência ou do número da sprint.
  Não pergunte nada antes de buscar — execute a busca direto e apresente a lista para aprovação.
---
<!-- version: 2026-05-21 -->

# Sprint Email — Fazenda Guanabara

## Config (destinatários, IDs, JQL)

Todos os IDs externos (cloudId, parent page, custom fields), destinatários do email e templates de assunto estão em [references/config.md](references/config.md). Editar lá quando mudar time do cliente, board, ou estrutura.

---

## Passo 1 — Identificar a sprint e buscar as issues no Jira

O usuário fornece uma issue de referência (ex: `FG-2939`) ou o número da sprint. A partir disso, identifique o sprint ID e busque todas as issues.

### 1a — Descobrir o sprint ID a partir de uma issue de referência

Use `mcp__claude_ai_Atlassian__getJiraIssue` com `expand: "names"` na issue de referência. O campo `customfield_10008` retorna os dados da sprint:

```json
"customfield_10008": [
  {
    "id": 5955,
    "name": "Sprint 8",
    "state": "active",
    "boardId": 574
  }
]
```

Extraia o `id` numérico (ex: `5955`) — esse é o sprint ID para o JQL.

> **Atenção:** use sempre `customfield_10008[0].id`, não o nome da sprint. Buscar por nome falha se houver diferença de capitalização ou espaçamento.

### 1b — Buscar todas as issues da sprint (exceto subtasks) com descrição

```
project = FG AND sprint = {sprintId} AND issuetype not in subTaskIssueTypes() ORDER BY issuetype ASC
```

Use `maxResults: 100` e inclua o campo `description` além de `summary` e `issuetype`. A descrição é necessária para escrever itens precisos no email — não dependa apenas do título da issue.

---

## Passo 2 — Apresentar a lista e aguardar aprovação

Apresente as issues agrupadas por tipo com ID e título. Sinalize com ⚠️ **omitir** as issues que:
- São puramente técnicas: atualização de dependências, configuração de ambiente, automações internas de deploy
- São atividades internas sem impacto visível ao cliente: alinhamentos, spikes, investigações

Formato de apresentação:

```
**Features (N)**
1. FG-XXXX · Título

**Improvements (N)**
2. FG-XXXX · Título
3. FG-XXXX · Título ⚠️ técnica, omitir

**Bugs (N)**
4. FG-XXXX · Título

**Tasks (N)**
5. FG-XXXX · Título ⚠️ interna, omitir
```

**Aguarde confirmação do usuário antes de criar o rascunho.** Pergunte se há exclusões ou adições.

---

## Passo 3 — Categorização para o email

Mapeie cada issue aprovada para uma seção:

| Tipo no Jira | Seção no email |
|---|---|
| Feature | 🚀 Novas funcionalidades |
| Improvement | 📈 Melhorias |
| Bug | 🐛 Correções |
| Task | ❌ Omitir — não vai ao cliente |

**Regra fundamental:** omita seções sem conteúdo após a filtragem.

### Agrupamento por módulo dentro de cada seção

Módulos canônicos do projeto (use exatamente estes nomes, sempre no plural):

| Palavras-chave | Módulo |
|---|---|
| maquinário, manutenção, odômetro, horímetro, km, frota, equipamento, boletim administrativo de maquinário | `[Maquinários]` |
| animal, genealogia, reprodução, parto, rebanho, vaca, DG, inseminação, gestação, maternidade, GGUAP, app mobile, executor, permissão de acesso, ABCZ, CDN, protocolo reprodutivo | `[Rebanhos]` |
| boletim (de serviço), local, centro de custo, classificação, ordem de serviço | `[Boletins]` |

**Atenção:** o módulo `[Rebanhos]` engloba tudo que é relativo ao gado e ao app móvel (GGUAP), incluindo integração ABCZ e funcionalidades de maternidade. Não criar `[GGUAP]`, `[Animais]`, `[ABCZ]` ou `[Geral]` como módulos separados.

Se uma issue não se encaixar em nenhum módulo, use o mais próximo por contexto. Crie um novo módulo entre colchetes (sempre no plural) somente em último caso.

---

## Passo 4 — Redação dos itens

Para cada issue, leia o título **e a descrição** buscados no Jira antes de redigir. O item no email deve refletir o que a issue realmente faz — não apenas parafraseie o título.

### Formato de cada item

```
**Título limpo**: descrição curta orientada ao cliente.
```

- Título em negrito, seguido de dois pontos
- Remova prefixos técnicos do título: `[Mobile]`, `[Backend]`, `[Web]`, `[Fluxo]`, `Validação:`, etc.
- Descrição separada por dois pontos, na mesma linha

### Tom: sempre futuro / presente

O email comunica o que **será feito** na sprint — nunca use passado.

| ❌ Passado (errado) | ✅ Futuro/presente (correto) |
|---|---|
| "corrigida a falha que impedia..." | "corrigir a falha que impede..." |
| "o sistema passou a impedir..." | "o sistema passa a impedir..." |
| "foi adicionado suporte a..." | "adicionar suporte a..." |
| "foram ajustados os campos..." | "os campos passam a..." |

**Exemplos completos:**

- ❌ `Campo "Km Inicial" somente leitura — O campo agora é exibido apenas para leitura, eliminando edição indevida.`
- ✅ `**Campo "Km Inicial" somente leitura**: o campo passa a ser exibido apenas para leitura no formulário de boletim, evitando edição indevida do odômetro.`

- ❌ `Erro ao atualizar boletim — corrigida falha que impedia a edição do local ou serviço.`
- ✅ `**Erro ao atualizar local/serviço de boletim**: corrigir falha que não atualiza a sugestão de Centro de Custo e Classificação ao editar o local ou serviço em boletins já registrados.`

---

## Passo 5 — Criar o rascunho no Gmail

Use `mcp__claude_ai_Gmail__create_draft` com `htmlBody`. Não peça aprovação adicional — o usuário já aprovou a lista no Passo 2.

### Template HTML

```html
<!DOCTYPE html>
<html>
<body style="font-family: Arial, sans-serif; font-size: 14px; color: #333; line-height: 1.6;">

<p>Boa tarde, Caio e Victor!</p>

<p>Hoje inicia-se a <strong>Sprint {N}</strong>, em que elencamos as seguintes demandas a serem executadas:</p>

<br>

<p>🚀 <strong>Novas funcionalidades</strong></p>
<p><strong>[Módulo]</strong></p>
<ul>
  <li><strong>Título do item</strong>: descrição curta orientada ao cliente no tom futuro/presente.</li>
</ul>

<br>

<p>📈 <strong>Melhorias</strong></p>
<p><strong>[Módulo]</strong></p>
<ul>
  <li><strong>Título do item</strong>: descrição curta orientada ao cliente no tom futuro/presente.</li>
</ul>

<br>

<p>🐛 <strong>Correções</strong></p>
<p><strong>[Módulo]</strong></p>
<ul>
  <li><strong>Título do item</strong>: descrição curta orientada ao cliente no tom futuro/presente.</li>
</ul>

<br>

<p>Para quaisquer dúvidas ou pontos, estamos à disposição!</p>

<p>Obrigado,</p>

</body>
</html>
```

**Regras:**
- Inclua apenas as seções que tiverem itens.
- Dentro de cada seção, agrupe por módulo — cada módulo aparece uma vez com seu cabeçalho em negrito.
- Não inclua assinatura pessoal — o rascunho será enviado pelo PM com sua própria assinatura.

---

## Passo 6 — Confirmar ao usuário

Informe que o rascunho foi criado no Gmail e está pronto para revisão e envio manual.
