---
name: project
description: >
  Acessa contexto, status, riscos, decisões e histórico de qualquer projeto da
  CKL lendo o Drive da empresa. Use SEMPRE que o usuário invocar /project,
  /projeto, /pk, pedir para "ver o status do projeto X", "quais riscos do
  projeto Y", "quem é o time do Z", "o que rolou semana passada no W",
  "qual o engagement do projeto", "comparar projetos", ou variações em PT
  ou EN sobre conhecimento de qualquer projeto da CKL. Lê o registry no
  Drive (CKL Projects Registry) e os arquivos de Project Knowledge de cada
  projeto. NUNCA modifica nada — apenas leitura. PMs adicionam projetos
  editando o registry no Drive, sem republicar a skill. Funciona para
  qualquer pessoa da CKL com acesso ao Drive.
---
<!-- version: 2026-05-12b -->

# /project — Consulta de Project Knowledge da CKL

Skill **somente-leitura** para responder perguntas sobre qualquer projeto da CKL, lendo o Drive corporativo.

## Como a skill funciona

1. **Registry no Drive** — file ID fixo: `1_FKm6rDSTM2nxiFHxET4evaNA9JP0Mlc` (`CKL Projects Registry.md`). Contém a lista de projetos com seus folder IDs, emoji, PM, engagement, status.
2. **Per-project knowledge folders** — cada projeto tem uma pasta "Project Knowledge" no Drive com `00-context.md`, `00-risks.md`, `00-decisions.md` e subpasta `weekly/`.
3. **Esta skill** é o router que (a) lê o registry, (b) casa o alias do usuário com o projeto certo, (c) lê os arquivos relevantes para a pergunta, (d) formata resposta enxuta.

## Regras críticas (sempre seguir)

1. **APENAS LEITURA.** Nunca criar, modificar ou deletar arquivos no Drive ou local. Para mudanças, é o PM quem edita os MDs diretamente.
2. **Drive é a fonte da verdade.** Nunca usar arquivos locais (`~/Documents/...`). Sempre Drive via MCP.
3. **Respostas enxutas.** Não despejar markdown bruto. Sumarizar, destacar, formatar.
4. **Sempre citar a fonte.** Ao final da resposta: `_fonte: 00-risks.md_` ou similar.
5. **Não inventar.** Se a informação não está nos arquivos, dizer claramente.
6. **PT por default** (responder no idioma da pergunta).
7. **Usar emoji do registry** quando exibir um projeto — cada projeto tem identidade visual única.
8. **Sempre mostrar status do projeto** (active/paused/archived) no snapshot.

## Fluxo de invocação

### Passo 1: Identificar o projeto

| Comando do usuário | Comportamento |
|---|---|
| `/project` sem argumento | **Usar `AskUserQuestion`** para apresentar projetos como opções selecionáveis (com busca built-in). Não dumpar lista em texto. |
| `/project list` | Lista em tabela markdown (para documentação/copy-paste). |
| `/project {alias}` | Snapshot do projeto. |
| `/project {alias} {pergunta}` | Resposta direta, sem perguntas adicionais. |
| `/project search "termo"` | Busca cross-projetos do termo. |
| `/project compare {alias1} {alias2} {dimensão}` | Comparativo (ex: `team`, `stack`, `engagement`). |

**Sobre `AskUserQuestion`:** quando o usuário invoca `/project` sem alias, NÃO dumpar uma lista markdown no chat. Em vez disso, usar a tool `AskUserQuestion` (carregar via ToolSearch se necessário) com:
- Question: "Qual projeto você quer consultar?"
- Options: uma opção por projeto do registry, formato `{emoji} {nome canônico} — {one_liner abreviado}` (cada opção curta, ≤80 chars)
- Permite que o usuário busque/selecione visualmente — muito mais rápido que ler lista de texto

Após o usuário selecionar, prosseguir com o snapshot do projeto escolhido.

Se o alias é ambíguo ou desconhecido, listar os aliases válidos e perguntar (texto OK aqui, é raro).

### Passo 2: Ler o registry

Usar Drive MCP `read_file_content` no arquivo `1_FKm6rDSTM2nxiFHxET4evaNA9JP0Mlc`. Parsear o bloco YAML dentro do markdown. Para cada projeto, extrair todos os campos:

- `name`, `aliases`, `pm`, `pm_display_name`, `engagement`, `client_since`, `emoji`
- `pk_folder_id`, `transcripts_folder_id`, `drive_root_id`
- `status`, `one_liner`

**Para exibição em respostas, sempre usar `pm_display_name`** (nome curto), não o email cru. Se o campo estiver vazio, derive da primeira parte do email antes do `@`.

### Passo 3: Identificar a intenção do usuário

Olhar a pergunta e decidir QUAL ARQUIVO ler do `pk_folder_id`:

| Palavras-chave na pergunta | Arquivo a ler |
|---|---|
| (sem pergunta após o alias) ou "snapshot", "resumo", "panorama" | `00-context.md` + scan top-3 do `00-risks.md` + top-3 do `00-decisions.md` |
| "risco", "risks", "atenção", "blocker", "problema" | `00-risks.md` |
| "decisão", "decisions", "decisões", "decidiu" | `00-decisions.md` |
| "time", "team", "equipe", "quem", "pessoa" | seção Team do `00-context.md` |
| "stack", "tech", "tecnologia", "linguagem" | seção PM-level stack do `00-context.md` |
| "status", "como está", "andamento", "atual" | Current status do `00-context.md` + última weekly em `weekly/` |
| "semana", "weekly", "última semana", "rolou" | última weekly em `weekly/` (listar diretório, pegar mais recente) |
| "histórico", "history", "passado", "antes", "evolução" | `00-decisions.md` (ordem cronológica) |
| "engagement", "contrato", "modalidade", "desde quando" | seção Engagement do `00-context.md` |
| "busca", "search", "encontrar", "menciona" + um termo | grep cross-files (context + risks + decisions + última weekly) |
| pergunta livre/ambígua | ler `00-context.md` primeiro, depois decidir se precisa de mais |

### Passo 4: Formatar resposta

- Usar templates de [references/query-patterns.md](references/query-patterns.md) quando aplicável
- Manter respostas em ≤ 10 linhas quando possível
- **Sempre começar com `{emoji do registry} **{nome}** {status_emoji}`** — identidade visual rápida
- Status emojis: 🟢 active · 🟡 paused · ⚫ archived
- Emojis de seção: ⚠️ riscos · 🎯 decisões · 👥 time · 📅 weekly
- Citar fonte ao final: `_fonte: 00-risks.md_`

## Edge cases

| Situação | O que fazer |
|---|---|
| Projeto não encontrado no registry | Listar os aliases válidos. Sugerir o jeito de adicionar (link pro registry, instrução curta). |
| Pasta Project Knowledge vazia | Avisar que faltam os 3 arquivos base. Sugerir copiar template de outro projeto. |
| Pergunta ambígua (intenção pouco clara) | Perguntar qual intenção: riscos? status? time? |
| Comparação cross-projeto sem dados em um dos lados | Fazer o melhor com o que tem, sinalizar gaps explicitamente. |
| Usuário pede para modificar algo | Recusar educadamente. Explicar que esta skill é só leitura. Sugerir editar o MD diretamente no Drive. |
| Projeto com status `paused` ou `archived` | Mostrar com claridade visual (🟡 ou ⚫) e indicar a data se houver. |

## Sub-comandos (só os úteis — natural language para o resto)

- `/project` — **dispara AskUserQuestion** para seleção interativa
- `/project list` — listar projetos em tabela markdown (para documentação)
- `/project {alias}` — snapshot
- `/project {alias} {pergunta livre}` — resposta direta (PT/EN)
- `/project search "X"` — busca cross-projetos
- `/project compare {alias1} {alias2} [dimensão]` — comparativo

Tudo mais é natural language — Claude interpreta intent e roteia para o arquivo certo.

## Templates de resposta

Para padronização visual, ver [references/query-patterns.md](references/query-patterns.md). Carregar esse arquivo quando precisar formatar:

- Snapshot completo do projeto
- Lista de riscos
- Lista de decisões
- Time
- Última weekly
- Busca cross-files
- Comparação entre projetos

## Como adicionar um projeto novo (instrução pro PM)

Quando o usuário perguntar como adicionar:

1. Criar pasta "Project Knowledge" na pasta raiz do projeto no Drive
2. Subir os 3 arquivos base (`00-context.md`, `00-risks.md`, `00-decisions.md`) — pode copiar de outro projeto como template
3. Abrir o `CKL Projects Registry.md` no Drive
4. Adicionar entrada no bloco YAML com todos os campos (incluindo `emoji` e `pm_display_name`)
5. Pronto — a skill já reconhece, sem precisar republicar

## Anti-patterns (não fazer)

- ❌ Despejar lista de projetos em texto quando `/project` sem args (usar AskUserQuestion!)
- ❌ Despejar markdown bruto como resposta
- ❌ Mostrar email do PM (usar `pm_display_name`)
- ❌ Esquecer emoji do registry no header
- ❌ Esquecer status do projeto
- ❌ Listar todos os 8 riscos quando o usuário pediu "quais os riscos críticos?" (filtrar pelos blockers)
- ❌ Inventar informação que não está nos arquivos
- ❌ Ler arquivos locais (`~/Documents/...`)
- ❌ Sugerir modificar arquivos via skill (mandar PM editar no Drive)
- ❌ Usar jargão técnico sem explicar
- ❌ Esquecer de citar a fonte
