# ohana-skills

Marketplace pessoal de skills do Claude Code da Ohana. Distribui o plugin **`ohana-pm`** (ferramentas de PM e contextos por projeto).

## O que isso resolve

- **Fonte da verdade única** pras skills (esse repo). Sem mais "qual versão tá certa, a do disco ou a do claude.ai?".
- **Plugin Claude Code** instalável em qualquer máquina via `/plugin marketplace add`.
- **Builds adaptados por ambiente**:
  - CLI / Claude Code → `plugins/ohana-pm/skills/` (commitado, instalado pelo plugin)
  - Cloud / claude.ai web+desktop → `.skill` zips em `dist/zips/` (upload manual via Skills panel)

## Estrutura

```
.claude-plugin/marketplace.json     ← manifesto da marketplace
plugins/ohana-pm/
├── .claude-plugin/plugin.json      ← manifesto do plugin
└── skills/<name>/SKILL.md          ← BUILT, commitado (não editar à mão)
skills-src/<name>/SKILL.md          ← FONTE (com placeholders e blocos IF) — você edita aqui
envs/{cli,cloud}.env                ← valores que substituem {{PLACEHOLDERS}} em cada ambiente
scripts/
├── build.sh                        ← skills-src/ → plugins/ohana-pm/skills/ + dist/cloud/
├── install-local.sh                ← symlink dist CLI → ~/.claude/skills/
├── pack-cloud.sh                   ← dist/cloud/ → dist/zips/*.skill
├── mark-uploaded.sh                ← registra upload no .sync-log.tsv
└── audit.sh                        ← mostra quem está sync e quem precisa upload
.sync-log.tsv                       ← log de uploads pro claude.ai
```

## Workflow diário

### Editar uma skill

```bash
# 1. Edita a fonte
vim skills-src/weekly-todo/SKILL.md

# 2. Bump a versão (linha "<!-- version: YYYY-MM-DD -->" no topo)

# 3. Rebuild ambos variantes
./scripts/build.sh

# 4. Atualiza CLI local
./scripts/install-local.sh

# 5. Gera zips pra UI
./scripts/pack-cloud.sh
# (abre Finder em dist/zips/)

# 6. Sobe os zips em claude.ai (Skills panel -> +)

# 7. Marca como upado
./scripts/mark-uploaded.sh weekly-todo

# 8. Commit + push (CLI variant em plugins/ohana-pm/skills/ vai junto)
git add . && git commit -m "weekly-todo: <descrição>" && git push
```

### Ver status

```bash
./scripts/audit.sh
```

Mostra cada skill, versão local, última upada pro cloud, e flag `NEEDS UPLOAD`.

## Sintaxe da fonte (`skills-src/<name>/SKILL.md`)

A fonte é uma SKILL.md normal com dois tipos de marcação para diferenças entre CLI e cloud:

### Placeholders (substituição de string)

Defina em `envs/cli.env` e `envs/cloud.env`:

```env
# envs/cli.env
OUTPUT_DIR=~/Documents/to-do/weekly
GRANOLA=mcp__claude_ai_Granola__
```

Use no SKILL.md:

```markdown
Salve em `{{OUTPUT_DIR}}/<YYYY-Www>.md`
Use `{{GRANOLA}}list_meetings`
```

### Blocos condicionais

Conteúdo que só existe em um ambiente:

```markdown
<!-- IF:cli -->
Use o caminho absoluto expandido — Read/Write não expandem `~`.
<!-- ENDIF -->

<!-- IF:cloud -->
Apresente o arquivo com `present_files`.
<!-- ENDIF -->
```

O build remove o bloco do ambiente errado e também os marcadores.

## Versionamento

Cada SKILL.md começa com um stamp logo após o frontmatter:

```markdown
---
name: weekly-todo
description: ...
---
<!-- version: 2026-05-12 -->
```

**Bump manual ao editar.** O `audit.sh` compara esse stamp com o último gravado no `.sync-log.tsv` pra decidir se precisa subir.

## Instalando o plugin numa nova máquina

```
/plugin marketplace add ohanalohmann/ohana-skills
/plugin install ohana-pm@ohana-skills
```

O plugin clona o repo em `~/.claude/plugins/cache/` e ativa todas as skills de `plugins/ohana-pm/skills/`.

## Tornar os scripts executáveis (uma vez só, após clonar)

```bash
chmod +x scripts/*.sh
```
