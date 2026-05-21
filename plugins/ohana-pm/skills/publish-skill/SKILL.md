---
name: publish-skill
description: Publica skills locais (de ~/.claude/skills/<name>/) para o repo ohana-skills no GitHub com PRs padronizados em Conventional Commits. Detecta se é skill nova (feat) ou atualização (chore/fix), cria branch limpo a partir de main atualizada, valida estrutura mínima, copia arquivos (incluindo scripts/), bumpa as versões em plugin.json e marketplace.json pra notificar o marketplace, commita tudo num único commit, faz push e abre PR via `gh` com template estruturado. Use SEMPRE que o usuário pedir "publica essa skill", "manda pro repo ohana-skills", "abre PR dessa skill", "atualiza a skill X no repo", "publica a versão nova", ou "/publish-skill". Também use quando a usuária acabou de criar/editar uma skill em ~/.claude/skills/ e quer subir pro repo central. NÃO use para skills de plugins de terceiros (ckl-discovery, anthropic-skills, etc) — só skills próprias.
---

# publish-skill — Publica skills no ohana-skills com PRs padronizados

Skill stateful. **Sempre pede aprovação antes de criar branch / push / abrir PR.** Nunca atropela PR em andamento.

## Quando triggerar

- "publica essa skill", "manda essa skill pro repo", "abre PR da skill X"
- "atualiza skill Y no ohana-skills"
- "publica a versão nova da skill"
- "/publish-skill" ou "/publish"
- Após uma sessão de criação/edição de skill em `~/.claude/skills/`

## Quando NÃO triggerar

- Skill de plugin de terceiro (`anthropic-skills:*`, `ckl-*`, `ohana-pm:*` que já vem de plugin) — apenas skills criadas localmente em `~/.claude/skills/<name>/`
- Publicação genérica de código (use git/gh direto)
- Quando o usuário só quer ver o que mudou (use `git diff`)

---

## Workflow

### Etapa 0 — Identificar skill source

Determinar **qual skill publicar**:

1. Se a usuária especificou (ex: "publica `test-feedback`") → usar essa
2. Se não especificou mas há contexto claro na conversa (ex: acabamos de criar/editar X) → confirmar com ela: *"Você quer publicar `<X>`?"*
3. Se ambíguo → listar skills locais em `~/.claude/skills/*/SKILL.md` e perguntar

```bash
ls -1 ~/.claude/skills/ | xargs -I{} bash -c '[ -f ~/.claude/skills/{}/SKILL.md ] && echo {}' 2>/dev/null
```

### Etapa 1 — Validar a skill source

Antes de publicar, garantir que o source está saudável:

1. `SKILL.md` existe em `~/.claude/skills/<name>/SKILL.md`
2. Frontmatter tem `name:` e `description:` (ler primeiras 20 linhas e checar)
3. O `name:` no frontmatter bate com o nome do diretório
4. Listar arquivos extras que serão publicados (ex: `scripts/`, `templates/`)

**Se algo falhar:** mostrar o problema e abortar (não publicar skill malformada).

### Etapa 2 — Localizar o repo target (ohana-skills)

Tentar em ordem:

```bash
# Caminhos comuns
for path in \
  ~/Documents/GitHub/ohana-skills \
  ~/Documents/Github/ohana-skills \
  ~/GitHub/ohana-skills \
  ~/dev/ohana-skills \
  ~/code/ohana-skills \
  ~/repos/ohana-skills \
  ~/Repos/ohana-skills; do
  [ -d "$path" ] && echo "FOUND: $path" && break
done

# Fallback: usar gh para descobrir
gh repo view ohana-skills --json sshUrl,name 2>/dev/null
```

Se não achar: perguntar à usuária o caminho local. Se ela não tiver clonado, **NÃO clonar automaticamente** — explicar como fazer e abortar.

### Etapa 3 — Sanity-check do repo target (CRÍTICO)

**Nunca atropelar trabalho em andamento.** Verificar:

```bash
cd <ohana-skills-path>
git status --short              # uncommitted changes?
git branch --show-current        # qual branch?
gh pr list --author "@me" --state open --json number,headRefName,title  # PR em aberto?
```

**Decisões:**

| Situação | Ação |
|---|---|
| Branch atual é `main` e clean | ✅ Prosseguir |
| Branch atual é `main` mas com `git status` sujo | ⚠️ Avisar e perguntar: stash, commit, ou abortar |
| Branch atual NÃO é `main` (ex: `feat/some-pr`) | 🛑 Avisar que há trabalho em andamento naquela branch. Perguntar: (a) abortar e ela continua manual, ou (b) volta pra `main`, mas só se ela confirmar que o trabalho em outra branch tá seguro (commitado/pushed) |
| Há PR aberto da usuária no repo | ℹ️ Avisar quais (com links), confirmar que NÃO conflita com a publicação atual |

Quando aprovado a prosseguir:

```bash
git checkout main
git pull origin main
```

### Etapa 4 — Detectar tipo de publicação (new vs update)

Verificar se a skill já existe no repo target:

```bash
ls <ohana-skills-path>/skills/<name>/SKILL.md 2>/dev/null
```

**Convenção de commit (Conventional Commits):**

| Cenário | Type | Exemplo |
|---|---|---|
| Skill nova (não existe no repo) | `feat` | `feat(skills): add test-feedback skill` |
| Atualização funcional (novo comportamento) | `feat` | `feat(skills): add Mode 3 to test-feedback` |
| Correção de bug na skill | `fix` | `fix(skills): correct ffmpeg path detection in test-feedback` |
| Mudança de copy/docs/estrutura | `chore` ou `docs` | `chore(skills): tighten test-feedback description` |

**Perguntar à usuária** se a categorização não estiver óbvia. Mostrar diff resumido (`git diff` ou comparação de arquivos) pra ela decidir.

### Etapa 5 — Criar branch padronizado

Padrão de nomeação:

```
<type>/skill-<skill-name>[-<short-slug>]
```

Exemplos:
- `feat/skill-test-feedback`
- `feat/skill-test-feedback-mode-3`
- `fix/skill-publish-skill-path-detection`
- `chore/skill-test-feedback-docs`

```bash
git checkout -b <branch-name>
```

### Etapa 5.5 — Garantir README da skill

**Antes de copiar arquivos, checar se a skill tem README.** Se não tiver, criar.

```bash
ls ~/.claude/skills/<name>/README.md 2>/dev/null
```

**Se não existir**, gerar um README a partir do SKILL.md. Conteúdo padrão (curto, pra humanos que olham o repo, NÃO pra Claude):

```markdown
# <skill-name>

<one-liner — o que a skill faz, em uma frase. Vem da description do frontmatter, simplificada.>

## When to use

Phrases that activate the skill:

- "<trigger 1>"
- "<trigger 2>"
- "/<command-form>"

## How it works

<2-4 sentences describing the main flow in plain language. PM-readable, no Claude jargon.>

## Setup

<Optional. Only if the skill has dependencies (ffmpeg, gh, etc), required env vars, or first-time configuration. Otherwise omit this section entirely.>

## Notes

<Optional. Quirks, limitations, things the PM should know before using.>
```

**Sempre mostrar o README gerado à usuária antes de continuar** — ela pode editar antes de publicar.

Salvar em `~/.claude/skills/<name>/README.md` (no source, não direto no target — isso garante que a próxima vez já tenha).

### Etapa 6 — Copiar arquivos source → target

```bash
mkdir -p <target>/skills/<name>
cp -R ~/.claude/skills/<name>/. <target>/skills/<name>/
```

**Confirmar com a usuária** quais arquivos vão ser copiados antes de fazer (mostrar lista — deve incluir SKILL.md, README.md, e qualquer scripts/).

Cuidados:
- Não copiar `.DS_Store`
- Preservar permissões de execução de scripts (ex: `.sh`, `.swift`)
- Não copiar arquivos `*.local.md` ou outros marcados como locais (se houver convenção)

### Etapa 6.5 — Bump de versão do plugin (CRÍTICO pro marketplace)

**O Claude Code marketplace usa `plugin.json.version` pra detectar atualizações.** Sem bump, ninguém é notificado da skill nova/atualizada.

Regras de bump (semver simplificado):

| Tipo de mudança | Bump | Exemplo |
|---|---|---|
| `feat` — skill nova ou novo comportamento | **minor** | `0.2.0` → `0.3.0` |
| `fix` — correção de bug em skill existente | **patch** | `0.2.0` → `0.2.1` |
| `chore` / `docs` — ajuste de copy, refactor de doc | **patch** ou **sem bump** | perguntar à usuária |

**Como aplicar:**

```bash
# 1. Ler versão atual
CURRENT=$(jq -r '.version' plugins/ohana-pm/.claude-plugin/plugin.json)
echo "Versão atual: $CURRENT"

# 2. Calcular nova versão (manual ou via jq)
# Exemplos:
#   0.2.0 → minor → 0.3.0
#   0.2.0 → patch → 0.2.1
NEW="0.3.0"  # confirmar com a usuária antes

# 3. Atualizar os DOIS JSONs em sync
jq --arg v "$NEW" '.version = $v' plugins/ohana-pm/.claude-plugin/plugin.json > /tmp/plugin.json && mv /tmp/plugin.json plugins/ohana-pm/.claude-plugin/plugin.json
jq --arg v "$NEW" '.metadata.version = $v' .claude-plugin/marketplace.json > /tmp/mkt.json && mv /tmp/mkt.json .claude-plugin/marketplace.json
```

**Sempre confirmar com a usuária** o tipo de bump antes de aplicar. Mostrar:
- Versão atual
- Versão proposta
- Justificativa (qual tipo de mudança)

### Etapa 7 — Stage + commit

```bash
cd <target>
git add skills-src/<name>/ plugins/ohana-pm/skills/<name>/ \
        plugins/ohana-pm/.claude-plugin/plugin.json \
        .claude-plugin/marketplace.json
git status                       # confirmar que só o esperado tá staged
git diff --staged --stat         # mostrar à usuária resumo das mudanças
```

> **Inclui `references/`, `scripts/` e qualquer subdir automaticamente.** O `git add plugins/ohana-pm/skills/<name>/` recursiona — arquivos reutilizáveis (ex: `references/worktree-check.md`) entram no PR sem precisar listar manualmente.

**Mostrar para a usuária** antes de commitar:
- Arquivos novos
- Arquivos modificados (incluindo os JSONs de versão)
- Total de linhas adicionadas/removidas

**Convenção: 1 commit só.** A skill nova/atualizada + version bump entram juntos no mesmo commit — é a mesma mudança semântica ("adicionei skill X, então bumpei versão").

**Commit** (depois de aprovado):

```bash
git commit -m "$(cat <<'EOF'
<type>(skills): <imperative summary in present tense>

<optional body — 1-3 lines explaining the why, not the what>
EOF
)"
```

**Importante:** NÃO adicionar `Co-Authored-By: Claude...` no commit. A usuária prefere commits sem trailer de IA — manter sóbrio, igual ao tom do PR description.

### Etapa 8 — Push da branch

```bash
git push -u origin <branch-name>
```

### Etapa 9 — Abrir PR via gh

**Tom do PR description:** curto, direto, PM-readable. Sem emojis decorativos, sem "🤖 Generated with Claude Code", sem "Co-Authored-By" no commit ou PR, sem jargão de IA. Pense em "PR que um colega humano abriria pra um teammate revisar" — informativo mas sóbrio.

Template padronizado:

```bash
gh pr create --title "<type>(skills): <summary>" --body "$(cat <<'EOF'
## What

<1 frase clara descrevendo o que esta skill faz ou — se update — o que mudou.>

## Why

<1-2 frases sobre o problema/workflow que ela resolve. Linguagem de produto, não técnica.>

## How it triggers

<2-4 exemplos curtos de frases ou comandos que ativam a skill.>

## Changes

- `skills/<name>/SKILL.md`
- `skills/<name>/README.md`
- `skills/<name>/scripts/<file>` (se houver)

## Test plan

- [ ] Reload skills (restart Claude Code)
- [ ] Skill aparece na lista de disponíveis
- [ ] Triggera com frase natural
- [ ] Roda end-to-end em um caso real
EOF
)"
```

**Regras de redação:**
- Sem emojis (exceto se a usuária pedir explicitamente)
- Sem "🤖 Generated with [Claude Code]"
- Sem `Co-Authored-By: Claude...` (nem no PR, nem no commit)
- Sem termos como "AI-powered", "intelligent", "automation magic"
- Frases na voz ativa
- Bullets curtos
- Se for um update menor (typo, ajuste de copy), o body pode ser ainda mais enxuto — só "What" + "Changes" basta

**Retornar para a usuária:**
- URL do PR
- Branch name
- Resumo do que foi feito
- Próximos passos (ex: "merge quando aprovar — depois rode `git pull origin main` localmente pra atualizar")

### Etapa 10 — Pós-PR (opcional)

Perguntar:
- *"Quer que eu volte pra main local agora? (vai fazer `git checkout main`)"*
- *"Quer mensagem pro Slack avisando que abriu o PR?"*

---

## Anti-patterns (NUNCA fazer)

- ❌ Push direto pra `main` (sempre via PR)
- ❌ Force push em branch compartilhada
- ❌ Mudar de branch sem confirmar que trabalho em aberto tá seguro
- ❌ Copiar arquivos sem mostrar lista antes
- ❌ Commitar `.DS_Store` ou arquivos temporários
- ❌ Abrir PR sem `gh pr create` (não dar `git push` e mandar a usuária abrir manual)
- ❌ Inventar commit message — sempre Conventional Commits + claro
- ❌ Atropelar PR em aberto — sempre detectar e perguntar
- ❌ Adicionar `Co-Authored-By: Claude...` no commit ou PR
- ❌ "🤖 Generated with Claude Code" ou frases similares no PR body
- ❌ Encher de emojis o PR description (a usuária prefere PR sóbrio)
- ❌ Publicar skill sem README — se faltar, criar antes (Etapa 5.5)
- ❌ **Publicar sem version bump** — toda mudança de skill precisa bumpar `plugin.json` + `marketplace.json` (Etapa 6.5). Sem bump, o marketplace não detecta update.
- ❌ Bumpar só um dos JSONs — sempre os dois em sync (`plugin.json` e `marketplace.json`)

## Convenções do repo ohana-skills

- Estrutura: `skills/<skill-name>/SKILL.md` + opcional `skills/<name>/scripts/`
- Branch protection na `main` — sempre via PR
- Conventional Commits: `feat|fix|chore|docs(skills): <summary>`
- PRs têm template estruturado (What / Why / Triggers / Files / Test plan)
- Skills são versionadas no git, sem semver explícito (basta o histórico de commits)

## Heurísticas

- Se a usuária acabou de editar uma skill (visto na conversa), oferecer publicar — mas confirmar antes
- Se ela tá num projeto específico (sossiety, FG), mencionar contexto no body do PR se relevante
- Skills com `scripts/` precisam preservar `+x` em arquivos `.sh` e `.swift` se aplicável
- Se o source tem mudanças não óbvias (deletou um arquivo, renomeou step), explicar no body do PR
- A usuária prefere PR descriptions **diretas e curtas**, não verbose (ler estilo dela em PRs anteriores se possível)

## Outputs esperados

1. Confirmação da skill source identificada
2. Status do repo target (clean/sujo, branch atual, PRs em aberto)
3. Lista de arquivos que vão ser publicados (antes de copiar)
4. Versão atual → nova (bump aplicado em plugin.json + marketplace.json)
5. Diff staged antes de commitar
6. URL do PR criado
7. Branch name + resumo final

<!-- version: 2026-05-21 -->
