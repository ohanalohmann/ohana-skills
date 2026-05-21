# Project Identifiers (editável sem republicar a skill)

Mapeamento de argumentos da CLI pra strings que serão casadas (case-insensitive) contra títulos de reuniões no Granola.

Adicionar/remover projetos: editar este arquivo direto. Não precisa republicar a skill.

## Mapping

| Argumento da CLI | Strings a casar |
|---|---|
| `fg`, `guanabara`, `fazenda` | "Fazenda Guanabara", "FG" |
| `sossiety` | "sOSSiety", "sossiety" |
| `trukkit` | "Trukkit" |
| `linkfin` | "LinkFin", "Linkfin" |

## Como funciona o casamento

1. Usuária passa `/weekly-todo fg sossiety`
2. Skill lê este arquivo e pega as strings de cada argumento
3. Lista todas as reuniões da semana via `mcp__claude_ai_Granola__list_meetings`
4. Filtro client-side: `meeting.title.lower() contains any(strings.lower())`
5. Reuniões que casam entram no processamento

## Quando um identificador é desconhecido

Se a usuária passar um argumento que não está mapeado:
1. Perguntar uma vez: "Não conheço `<arg>` — qual string buscar no título das reuniões?"
2. Não adicionar automaticamente aqui — pedir pra usuária editar este arquivo se quiser persistir

## Convenção

- Argumentos sempre lowercase
- Strings de casamento preservam grafia original (`sOSSiety` mantém o S minúsculo no início)
- Múltiplos aliases por projeto são esperados (atalhos pra digitação rápida)
