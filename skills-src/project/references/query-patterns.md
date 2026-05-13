# Query Patterns — /project skill

Templates de resposta para padronizar visual. Carregar este arquivo quando precisar formatar uma resposta da skill `/project`.

## Snapshot do projeto (`/project {alias}`)

```
**{Project name}** · {engagement} · cliente desde {client_since}

{one_liner do registry}

🟢 **Status:** {primeira linha do Current status do 00-context.md}

⚠️ **Riscos ativos** ({count_total}): {títulos dos top 3 riscos}

🎯 **Decisões recentes:**
• {date} — {title}
• {date} — {title}
• {date} — {title}

_fontes: 00-context.md, 00-risks.md, 00-decisions.md_
```

## Lista de projetos (`/project` ou `/project list`)

```
**Projetos da CKL ({count} ativos)**

🚜 **{nome canônico}** ({aliases}) — {pm} · {engagement} · desde {year}
   _{one_liner em 1 linha}_

🥋 **{nome canônico}** ({aliases}) — {pm} · {engagement} · desde {year}
   _{one_liner em 1 linha}_

(Sobre qual quer detalhes? Aceito alias ou pergunta livre.)
```

Para `/project list`, omitir a linha final de pergunta.

## Riscos (`/project {alias} riscos`)

```
⚠️ **Riscos ativos** — {Project} ({count})

🔴 **{Title}** ({status})
   {Description em 1 linha}
   Plano: {Mitigation resumida em 1 linha}

🟡 **{Title}** ({status})
   ...

🟢 **{Title}** ({status})
   ...

_fonte: 00-risks.md_
```

**Severity coloring (heurística):**
- 🔴 status contém "blocker" / "critical" / "high"
- 🟡 status contém "deadline" / "tight" / "medium"
- 🟢 status contém "open question" / "low" / "watch"

Default = 🟡 se ambíguo.

## Decisões (`/project {alias} decisões`)

```
🎯 **Decisões recentes** — {Project} (últimas {N})

**{YYYY-MM-DD}** — {Title}
{Decision em 1 linha}

**{YYYY-MM-DD}** — {Title}
{Decision em 1 linha}

_fonte: 00-decisions.md_
```

Default N = 5 mais recentes. Se o usuário pedir "todas", listar todas (até 15).

## Time (`/project {alias} time`)

```
👥 **Time** — {Project}

**Cliente:**
• {Nome principal} — {papel}
• {Outros nomes} ({total} pessoas)

**Time CKL:**
• {PM} — PM
• {Responsável técnico} — Tech lead
• {Engineers — listar com função abreviada}

{Se houver alertas (saídas, férias):}
⚠️ {alert em 1 linha}

_fonte: 00-context.md (seção Team)_
```

## Stack (`/project {alias} stack`)

```
🧱 **Stack** — {Project}

**Backend:** {value}
**Frontend:** {value}
**Mobile:** {value} (se aplicável)
**Infra:** {value}
**Integrações:** {lista resumida}

_fonte: 00-context.md (seção PM-level stack)_
```

## Última weekly (`/project {alias} semana passada`)

```
📅 **Última weekly** — {Project} ({WXX · datas})

**Highlights da Sprint/Backlog:**
• {bullet 1}
• {bullet 2}
• {bullet 3}

**Prioridade crítica:** {1 linha}

**Cliente:** {mood/status em 1 linha}

**Alocação:** {1 linha sobre time/férias/saídas se houver}

_fonte: weekly/{file name}_
```

## Engagement (`/project {alias} engagement`)

```
📋 **Engagement** — {Project}

**Modalidade:** {value}
**Cliente desde:** {year}
**Contrato:** {link ou "_a registrar_"}
**Cadência:** {value}

_fonte: 00-context.md (seção Engagement)_
```

## Busca cross-files (`/project {alias} busca "X"`)

```
🔍 **Busca: "{termo}"** — {Project}

**00-context.md** ({N} menções):
> "{quote 1 com contexto de 1-2 linhas}"
> "{quote 2}"

**00-risks.md** ({N} menções):
> "{quote}"

**00-decisions.md** ({N} menções):
> "{quote}"

**Última weekly** ({N} menções):
> "{quote}"

_fontes: arquivos do Drive_
```

Se nenhuma menção: "Nenhuma menção a `{termo}` encontrada nos arquivos do projeto."

## Busca cross-projetos (`/project search "X"`)

```
🔍 **Busca: "{termo}"** em todos os projetos

**fazenda-guanabara** ({N} menções)
> "{quote curta}"

**sossiety** ({N} menções)
> "{quote curta}"

_fontes: Project Knowledge de cada projeto_
```

## Comparação (`/project compare X Y [dimensão]`)

Default dimension se não especificada: snapshot lado-a-lado.

```
🔀 **Comparativo: {X} vs {Y}** — dimensão: {dimensão}

| | {X} | {Y} |
|---|---|---|
| Engagement | {valor X} | {valor Y} |
| Cliente desde | {ano X} | {ano Y} |
| Status | {status X} | {status Y} |
| Time CKL | {pessoas X} | {pessoas Y} |
| Riscos ativos | {count X} | {count Y} |

**Observação:** {1 linha de insight ou destaque comparativo}

_fontes: 00-context.md de cada projeto_
```

Se a dimensão for específica (`team`, `stack`, etc.), focar a tabela nela.

## Respostas livres (pergunta natural language)

Para perguntas ambíguas ou específicas que não casam com nenhum template acima:

1. Ler `00-context.md` primeiro (lightweight)
2. Identificar onde a resposta está (qual seção, qual arquivo)
3. Quote relevante (curto) + sumarização
4. Citar fonte

Exemplo: _"@ohana qual é o canal Slack do FG?"_

→ Ler 00-context.md, encontrar "Status Report Slack channel: `#client_fazenda_guanabara_business`"

→ Responder: "É `#client_fazenda_guanabara_business` _(via 00-context.md)_"

Exemplo: _"qual sprint atual do fazenda?"_

→ Ler 00-context.md, encontrar "Sprint 7, encerrando ~25/05"

→ Responder: "Sprint 7, encerrando ~25/05 _(via 00-context.md)_"

## Pedido para modificar algo (recusar com elegância)

Se o usuário pede pra "atualizar", "mudar", "deletar", "adicionar" em qualquer arquivo:

```
Essa skill é só de **leitura** — não modifica os arquivos no Drive. Para alterar
{o que ele pediu}, vá direto no Drive e edite `{nome do arquivo}` da pasta
Project Knowledge de {projeto}.

Se quiser, posso te mostrar o conteúdo atual antes de editar?
```

## Anti-patterns visuais

- ❌ Tabelas com 10+ colunas (preferir 3-5 colunas + linha de detalhe)
- ❌ Despejar conteúdo de arquivo inteiro
- ❌ Listar todos os riscos quando perguntaram só dos críticos
- ❌ Esquecer citação de fonte
- ❌ Resposta sem emoji-âncora (visual cue ajuda)
- ❌ Ignorar status do projeto (active/archived/paused) — mostrar visualmente
