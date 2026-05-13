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
<!-- version: 2026-05-12 -->

# /project — Consulta de Project Knowledge da CKL

Skill **somente-leitura** para responder perguntas sobre qualquer projeto da CKL, lendo o Drive corporativo.

## Como a skill funciona

1. **Registry no Drive** — file ID fixo: `1KfFMv5IQHDF2sNXC1LYYc4uYvDkYnqpH` (`CKL Projects Registry.md`). Contém a lista de projetos com seus folder IDs.
2. **Per-project knowledge folders** — cada projeto tem uma pasta "Project Knowledge" no Drive com `00-context.md`, `00-risks.md`, `00-decisions.md` e subpasta `weekly/`.
3. **Esta skill** é o router que (a) lê o registry, (b) casa o alias do usuário com o projeto certo, (c) lê os arquivos relevantes para a pergunta, (d) formata resposta enxuta.

## Regras críticas (sempre seguir)

1. **APENAS LEITURA.** Nunca criar, modificar ou deletar arquivos no Drive ou local. Para mudanças, é o PM quem edita os MDs diretamente.
2. **Drive é a fonte da verdade.** Nunca usar arquivos locais (`~/Documents/...`). Sempre Drive via MCP.
3. **Respostas enxutas.** Não despejar markdown bruto. Sumarizar, destacar, formatar.
4. **Sempre citar a fonte.** Ao final da resposta: `_fonte: 00-risks.md_` ou similar.
5. **Não inventar.** Se a informação não está nos arquivos, dizer claramente.
6. **PT por default** (responder no idioma da pergunta).

## Fluxo de invocação

### Passo 1: Identificar o projeto

| Comando do usuário | Comportamento |
|---|---|
| `/project` sem argumento | Listar todos os projetos do registry (1 linha por projeto). Perguntar qual quer. |
| `/project list` | Idem acima, mas sem pergunta no final. |
| `/project {alias}` | Snapshot do projeto. |
| `/project {alias} {pergunta}` | Resposta direta, sem perguntas adicionais. |
| `/project search "termo"` | Busca cross-projetos do termo. |
| `/project compare {alias1} {alias2} {dimensão}` | Comparativo (ex: `team`, `stack`, `engagement`). |

Se o alias é ambíguo ou desconhecido, listar os aliases válidos e perguntar.

### Passo 2: Ler o registry

Usar Drive MCP `read_file_content` no arquivo `1KfFMv5IQHDF2sNXC1LYYc4uYvDkYnqpH`. Parsear o bloco YAML dentro do markdown. Para cada projeto, extrair:

- `name`, `aliases`, `pm`, `engagement`, `client_since`
- `pk_folder_id`, `transcripts_folder_id`
- `status`, `one_liner`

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
- Emojis discretos para escanabilidade (🟢 🟡 🔴 ⚠️ 🎯 📅 👥)
- Citar fonte ao final: `_fonte: 00-risks.md (atualizado em 11/05)_`

## Edge cases

| Situação | O que fazer |
|---|---|
| Projeto não encontrado no registry | Listar os projetos válidos. Perguntar se quer adicionar (e explicar como — link pro registry). |
| Pasta Project Knowledge vazia | Avisar que faltam os 3 arquivos base. Sugerir copiar template de outro projeto. |
| Pergunta ambígua (intenção pouco clara) | Perguntar qual intenção: riscos? status? time? |
| Comparação cross-projeto sem dados em um dos lados | Fazer o melhor com o que tem, sinalizar gaps explicitamente. |
| Usuário pede para modificar algo | Recusar educadamente. Explicar que esta skill é só leitura. Sugerir editar o MD diretamente no Drive. |

## Sub-comandos (só os úteis — natural language para o resto)

- `/project` — listar projetos + perguntar qual
- `/project list` — listar projetos (sem pergunta)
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
3. Editar o `CKL Projects Registry.md` no Drive, adicionando a entrada do projeto novo no bloco YAML
4. Pronto — a skill já reconhece, sem precisar republicar

## Anti-patterns (não fazer)

- ❌ Despejar o markdown inteiro como resposta
- ❌ Listar todos os 8 riscos quando o usuário pediu "quais os riscos críticos?" (filtrar pelos blockers)
- ❌ Inventar informação que não está nos arquivos
- ❌ Ler arquivos locais (`~/Documents/...`)
- ❌ Sugerir modificar arquivos via skill (mandar PM editar no Drive)
- ❌ Usar jargão técnico sem explicar
- ❌ Esquecer de citar a fonte
