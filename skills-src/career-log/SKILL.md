---
name: career-log
description: >
  Registra iniciativas de PM no portfólio de carreira da Ohana em ~/Documents/Career/.
  Lê o contexto da conversa atual, extrai a narrativa da iniciativa (dor → desejo →
  evolução → resultado → papel) e gera um arquivo YYYY-MM_slug.md no formato padrão
  do portfólio. Use APENAS quando a Ohana pedir explicitamente, com triggers como:
  "registrar no career", "documentar no portfólio", "criar entry de carreira",
  "adicionar ao portfólio", "salvar isso no career", "documenta essa iniciativa",
  "quero registrar isso", ou invocar /career. NÃO acionar proativamente ao final de
  conversas mesmo que pareça uma iniciativa concluída: o registro de portfólio é
  decisão consciente da Ohana, não automática.
---
<!-- version: 2026-05-21 -->

# career-log

Skill para registrar iniciativas de PM no portfólio de carreira da Ohana.

## Diretório alvo

```
~/Documents/Career/
```

Formato de nome de arquivo: `YYYY-MM_slug-da-iniciativa.md`
Onde `YYYY-MM` é o mês de entrega/conclusão (ou mês atual se em andamento).

## O que registrar

Uma entrada de portfólio merece existir quando a iniciativa:
- Teve dor real identificada e abordagem deliberada de PM
- Gerou decisões que poderiam ser diferentes (tradeoffs)
- Envolveu stakeholders, iterações ou pivots
- Produziu resultado mensurável (tempo, qualidade, capacidade)

Não é toda task — é o que merece narrativa.

## Processo

### 1. Extrair o contexto da conversa

Leia o histórico completo da conversa atual. Identifique:
- **O que foi construído/resolvido** — produto, feature, skill, processo, etc.
- **A dor original** — por que isso precisava existir? Qual o custo antes?
- **O desejo** — o estado ideal que se buscava
- **Como evoluiu** — iterações, decisões, pivots, descobertas pelo caminho
- **O resultado** — o que mudou concretamente (antes vs depois)
- **O papel da Ohana** — o que ela especificamente fez, decidiu, liderou

Se algum desses elementos não estiver claro na conversa, pergunte antes de gerar o draft.

### 2. Gerar o draft

Use exatamente este template:

```markdown
# [Nome da Iniciativa]

**Período:** [mês-mês/ano ou mês/ano]
**Status:** [entregue | em andamento | pausado | discovery concluída]
**Impacto:** [1-2 frases sobre o impacto real — específico, mensurável quando possível]

## A dor

[Descreva o problema real. O que estava acontecendo? Qual o custo/consequência?
Seja concreto — números, exemplos, citações quando houver.]

## O desejo

[O estado ideal buscado. O que deveria ser possível depois? Foco no outcome, não na solução.]

## Como evoluímos

[Itere em versões/fases se houver, ou descreva a jornada sequencialmente. Inclua:
- Decisões importantes e por que foram tomadas
- Pivots e o que os motivou
- Feedbacks de stakeholders que mudaram a direção
- Aprendizados técnicos ou de processo]

## O resultado

| Antes | Depois |
|---|---|
| [estado anterior] | [estado atual] |

[Adicione linhas conforme necessário. Seja específico.]

[Opcional: liste entregáveis concretos se relevante]

## Meu papel

[Liste bullets do que a Ohana especificamente fez — não o time, ela. Use verbos de
ação: "Liderei", "Decidi", "Identifiquei", "Conduzi", "Especifiquei", "Defendi".
Se houve momento em que ela foi contra uma decisão e argumentou, inclua. Se tomou
uma decisão que poderia ter ido diferente, explique o raciocínio.]

## Próximos passos

[Opcional — só se houver continuação planejada concreta. Omita se a iniciativa está fechada.]
```

### 3. Mostrar o draft para aprovação

Apresente o draft completo na conversa e pergunte:
- "Isso captura bem? Algo pra ajustar antes de salvar?"

Só salve após confirmação explícita da Ohana.

### 4. Salvar o arquivo

Nome do arquivo: `YYYY-MM_slug.md` onde:
- `YYYY-MM` = mês de entrega ou mês atual (se em andamento)
- `slug` = nome em kebab-case, curto, descritivo (ex: `fg-app-maternidade`, `ckl-knowledge`)

Salve em `~/Documents/Career/`.

### 5. Atualizar o README.md

Leia `~/Documents/Career/README.md` e adicione uma linha na tabela de Timeline
(seção do ano correto):

```markdown
| Mês/Ano | [Nome da Iniciativa](nome-do-arquivo.md) | Status | Impacto resumido em 1 frase |
```

Insira na posição cronológica correta (mais recente no topo da seção do ano).
Mostre a linha antes de atualizar — só aplica com confirmação.

## Dicas de qualidade

**A dor** deve ser específica o suficiente para que alguém de fora entenda o problema
sem contexto. Evite "o processo era ineficiente" — prefira "montar o report mensal
levava 3h de copia-cola entre 8 abas".

**O papel** é a seção mais importante para portfólio. Não documente o que o sistema
ou o time fez — documente o que a Ohana especificamente fez, decidiu, ou defendeu.
Inclua os momentos em que ela foi contra algo e por quê.

**O resultado** deve ter pelo menos uma linha de "antes vs depois" com números quando possível.

**Não invente.** Se um elemento não estiver claro na conversa, pergunte. É melhor
um draft com lacunas marcadas do que um draft com suposições.
