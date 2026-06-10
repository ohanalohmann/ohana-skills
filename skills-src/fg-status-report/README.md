# fg-status-report

Pipeline mensal e semanal de status report para o cliente Grupo Guanabara (projeto Fazenda Guanabara).

## When to use

Phrases that activate the skill:

- "gerar o report do FG do mês de maio"
- "rodar a pipeline do dashboard mensal"
- "gerar weekly do FG"
- "atualizar riscos e decisões do FG"
- "/fg-status-report" / "/fg-report" / "/fg-weekly"

## How it works

Tem dois modos.

**Mensal** (`/fg-status-report YYYY-MM`): coleta tarefas do Jira e chamados do Gmail do mês, monta um rascunho de relatório (review.md) onde a PM revisa investimento e classificações, ingere no histórico (fg-history.yaml), gera dashboard HTML com gráficos via Chart.js e exporta PDF de página única pronto pra enviar ao cliente.

**Weekly** (`/fg-status-report weekly`): analisa transcripts do Granola da semana, propõe atualizações em `_pm/00-risks.md` e `_pm/00-decisions.md`, salva o weekly em `_pm/00-weekly/YYYY-WXX.md` e gera mensagem pronta pro Slack `#client_fazenda_guanabara_business`.

## Setup

Os 3 scripts Python da pipeline (`generate_review.py`, `ingest.py`, `render_dashboard.py`) e o `export_pdf.py` ficam em `~/Documents/Work/Clients/Fazenda-Guanabara/status-reports/dashboard/`. A skill referencia eles por path absoluto.

Dependências:
- `pip install pyyaml playwright`
- `playwright install chromium` (pra geração do PDF)

## Notes

- Os scripts Python não são copiados pra dentro do plugin — moram no projeto FG. A skill orquestra a chamada deles.
- A skill **não envia nada externamente**. Tudo roda local. Pra entregar ao cliente, a PM pega o PDF gerado e envia por email manualmente.
- Riscos e Próximos Passos do review.md são pré-preenchidos a partir de `_pm/00-risks.md` e `_pm/00-decisions.md`. A PM revisa o tom (cliente-facing) antes de seguir.
- A heurística de classificação aprende: depois que uma task com epic é classificada manualmente uma vez, o mapping `epic_to_module` é persistido no YAML e a próxima ingestão classifica automaticamente.
