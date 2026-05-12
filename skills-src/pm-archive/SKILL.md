---
name: pm-archive
description: >
  Move riscos resolvidos e decisões antigas dos arquivos ativos do projeto
  (`_pm/00-risks.md` e `_pm/00-decisions.md`) para a pasta de arquivo trimestral
  (`_pm/archive/YYYY-QX/`). Use SEMPRE que o usuário invocar /pm-archive,
  /archive-pm, ou pedir para "arquivar riscos resolvidos", "limpar pm", "mover
  decisões antigas", "rodar manutenção do PM", ou variações. Roda por projeto
  (default: fazenda-guanabara), ou em todos os projetos com flag `--all`.
  Critérios padrão: riscos com `Status:` contendo "resolved" há > 30 dias;
  decisões com data > 6 meses no `## YYYY-MM-DD: Title`. Modo dry-run disponível
  pra preview.
---
<!-- version: 2026-05-12 -->
<!-- environments: cli -->

# PM Archive — Skill

> Manutenção trimestral dos arquivos `_pm/00-risks.md` e `_pm/00-decisions.md`. Move conteúdo "frio" pro archive sem perder histórico.

## Quando usar

- **Trimestralmente**, ou quando algum dos arquivos `_pm/` passar de ~12 entradas
- `/pm-archive fg` ou `/pm-archive fazenda-guanabara`
- `/pm-archive sossiety`
- `/pm-archive --all` (todos os projetos detectados)
- `/pm-archive fg --dry-run` (mostra o que seria movido sem executar)
- "Arquiva riscos resolvidos do FG"
- "Limpa o PM do Fazenda"
- "Rodar manutenção do PM"

## O que faz

Executa o script:

```bash
python3 ~/.claude/skills/pm-archive/archive.py {PROJECT_PATH} [--dry-run]
```

Para cada projeto:

1. Lê `_pm/00-risks.md`
2. Identifica seções com `**Status:**` contendo `resolved` ou `mitigated` (configurável)
3. Move essas seções pra `_pm/archive/{YYYY-QX}/risks-resolved.md` (append com `Closed: YYYY-MM-DD` no topo)
4. Lê `_pm/00-decisions.md`
5. Identifica seções com título `## YYYY-MM-DD: ...` cuja data é > 6 meses atrás
6. Move essas seções pra `_pm/archive/{YYYY-QX}/decisions-old.md`
7. Reescreve os arquivos `00-risks.md` e `00-decisions.md` sem os itens arquivados
8. Imprime resumo: quantos itens foram movidos, em qual archive folder

## Projetos suportados (mapeamento)

| Alias | Path |
|---|---|
| `fg`, `fazenda`, `fazenda-guanabara` | `~/Documents/Clients/Fazenda-Guanabara` |
| `sossiety` | `~/Documents/Clients/sOSSiety` |
| `linkfin` | `~/Documents/Clients/LinkFin` |
| `trukkit` | `~/Documents/Clients/Trukkit` |
| `--all` | itera todos acima que tiverem `_pm/` |

## Convenções importantes

- **Sempre dry-run primeiro** se for a primeira vez do trimestre, pra você confirmar o que vai sair
- **Nunca deleta** — só move. Tudo fica em `archive/` searchable
- Trimestre é calculado pela data atual:
  - Jan-Mar → Q1
  - Abr-Jun → Q2
  - Jul-Set → Q3
  - Out-Dez → Q4
- Se a pasta `archive/YYYY-QX/` não existir, é criada
- Append no archive (não sobrescreve) — múltiplas execuções no mesmo trimestre são seguras

## Edge cases

- Risco sem `Status:` linha → mantém no ativo (não arquiva)
- Decisão sem data no título → mantém no ativo
- Item já no archive → não duplica (verificação por título)
- Arquivo `00-risks.md` ou `00-decisions.md` não existe → log de aviso, sem erro
