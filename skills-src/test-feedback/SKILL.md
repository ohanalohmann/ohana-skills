---
name: test-feedback
description: Automatiza o ciclo de QA de PM no Jira (board SOS, FG, ou outros). Tem 3 modos selecionáveis pelo usuário — (1) só análise de código vs spec, (2) código + vídeos juntos, ou (3) só vídeos vs spec. Cruza specs vs implementação e/ou evidência visual, compila gaps reais, redige comentários no tom da Ohana ("Tested and partially/not validated" + lista numerada de itens concretos, sem placeholders de Evidence — ela anexa as evidências manualmente depois) e posta nos cards correspondentes. Use SEMPRE que o usuário disser "testei a feature X", "retorno do teste de Y", "review do épico Z", "compila feedback de SOS-XXX", "auditar implementação", "comparar com a spec", ou anexar vídeos/imagens de teste manual junto com IDs de cards Jira. Use também quando o usuário pedir "/test-feedback" ou "/qa-feedback". NÃO use para criação de specs (use /spec), release notes (/release-notes), nem status reports (/status-report).
---
<!-- version: 2026-05-18 -->
<!-- environments: cli -->

# test-feedback — Ciclo de QA do PM (Ohana)

Workflow stateful e conversacional. **Sempre pede aprovação humana antes de postar.** Sempre roda Etapa 0 antes de auditar código (exceto Modo 3 sem code refs).

## Modos disponíveis

A skill pergunta no início qual modo rodar:

| Modo | Inputs | Quando usar |
|------|--------|-------------|
| **1. Code only** | Cards Jira | "Tá conforme a spec?" antes de testar manualmente. Pega bugs silenciosos: handler vazio, hardcode, rota quebrada, validação errada. |
| **2. Code + Videos** | Cards + vídeos/screenshots | Cobertura completa. Cruza visual + código, captura mais. Mais demorado. |
| **3. Videos only** | Cards + vídeos/screenshots | Já testou e quer interpretar vs spec sem audit de código. Útil pra UX/visual puro ou quando o repo é inacessível. |

**Detecção automática (sugestão, não imposição):**
- Sem anexo de vídeo/imagem → sugerir Modo 1
- Com anexo → sugerir Modo 2

Mas **sempre confirme com a usuária** — ela pode preferir 3 só pra olhar o que viu, mesmo tendo o código disponível.

## Quando triggerar

- Menção de testes manuais + IDs Jira: "testei SOS-314 e 315", "compilei feedback do épico X"
- Anexo de vídeos/screenshots + pedido de análise contra spec
- "/test-feedback", "/qa-feedback", ou frase clara de revisão de testes
- "o que tá faltando na feature X" / "tá conforme a spec?"

## Quando NÃO triggerar

- Só leitura de spec (use /spec)
- Release notes (use /release-notes)
- Planejamento de trabalho futuro (não auditar implementação)

---

## Workflow

### Etapa 1 — Resolver cards (sempre primeiro)

- Se usuária deu **épico**: `searchJiraIssuesUsingJql` com `parent = <EPIC>` filtrando status `Testing`.
- Se deu **features**: pular direto pra Etapa 1.5.
- Confirmar lista em formato tabela antes de prosseguir.

### Etapa 1.5 — Escolher modo (NOVO — CRÍTICO)

Antes de qualquer análise pesada, **perguntar à usuária qual modo rodar** (mesmo se a detecção automática sugerir um). Formato sugerido:

```
Tenho [N] cards mapeados. Como você quer que eu analise?

1. **Code only** — auditar implementação vs spec (mais rápido, sem vídeo)
2. **Code + Videos** — auditoria completa, cruzando código + evidência visual
3. **Videos only** — só comparar vídeos com spec (sem entrar no código)

Padrão sugerido: [1 ou 2 baseado em anexos]
```

**Decisão da modo determina quais etapas rodam:**

| Etapa | Modo 1 | Modo 2 | Modo 3 |
|-------|--------|--------|--------|
| 0 (worktree sync) | ✓ | ✓ | opcional (só se citar file:line) |
| 2 (specs) | ✓ | ✓ | ✓ |
| 3 (vídeo) | — | ✓ | ✓ |
| 4 (code audit) | ✓ | ✓ | — |
| 5 (reconcile) | — | ✓ | parcial (só vídeo vs spec) |
| 6-9 (filter, draft, approve, post) | ✓ | ✓ | ✓ |

### Etapa 0 — Sanity-check do worktree (CONDICIONAL)

**Skip se Modo 3 e usuária não pediu file:line refs.** Caso contrário, obrigatório:

Já caímos na armadilha de auditar branch velho. **Sempre antes de ler código:**

```bash
git fetch origin
git log HEAD..origin/<base-branch> --oneline | wc -l
```

- Se > 0 commits atrás: avisar usuária, listar commits relevantes (`grep -iE "SOS-XX|FG-XX"`), pedir aprovação pra `git merge origin/<base>`.
- Worktrees `claude/*` quase sempre estão atrás. Checar antes, sempre.

- Se usuário deu **épico**: `searchJiraIssuesUsingJql` com `parent = <EPIC>` filtrando status `Testing`.
- Se deu **features**: pular direto pra Etapa 2.
- Confirmar lista em formato tabela antes de prosseguir.

### Etapa 2 — Puxar specs

Em paralelo, `getJiraIssue` pra todas as features. Extrair:

- Descrição completa
- **Behavior Rules**
- **Acceptance Criteria**
- **Edge Cases** (especialmente os marcados como críticos)
- Referências a arquivos na seção "Notes for Implementation"

**Ler comentários prévios da usuária** nos mesmos cards (ou cards irmãos do mesmo board) pra **calibrar tom** antes de redigir. Procurar tom da Ohana especificamente.

### Etapa 3 — Analisar vídeos/imagens (se anexados)

**Detectar ffmpeg** (tentar várias localizações por causa de PATH dessincronizado):

```bash
# Procurar em ordem de preferência
FFMPEG=""
for candidate in ffmpeg /opt/homebrew/bin/ffmpeg /usr/local/bin/ffmpeg; do
  if command -v "$candidate" >/dev/null 2>&1 || [ -x "$candidate" ]; then
    FFMPEG="$candidate"
    break
  fi
done
echo "FFMPEG=$FFMPEG"
```

- **Com ffmpeg** (preferido — sempre usar o caminho absoluto retornado acima):
  ```bash
  mkdir -p /tmp/sos-frames-<sessao>
  $FFMPEG -i "<video>" -vf "fps=1/6" -q:v 3 /tmp/sos-frames-<sessao>/<basename>_%03d.jpg
  # 1 frame a cada 6s, qualidade 3 (alta), JPEG
  ```

- **Sem ffmpeg** (fallback): usar Swift script salvo em `~/.claude/skills/test-feedback/scripts/extract_frames.swift`:
  ```bash
  swift ~/.claude/skills/test-feedback/scripts/extract_frames.swift "<video>" "<out_dir>" 16
  ```

Recomendar instalar ffmpeg uma vez se ainda não tiver (`brew install ffmpeg`). Se o Claude Code foi iniciado antes do install, pode ser preciso reiniciá-lo pra `ffmpeg` aparecer no PATH — mas o caminho absoluto `/opt/homebrew/bin/ffmpeg` funciona imediatamente.

Ler frames em paralelo com a Read tool. Anotar timestamps relevantes (ex: "frame 1:22 mostra topbar com sino+chat na ordem errada").

### Etapa 4 — Cruzar specs vs código

**Paralelo, um Agent por feature.** Prompt-padrão pro general-purpose agent:

> *"Audite SOS-XXX no repo `<path>`. Para cada Acceptance Criterion abaixo, cite **file:line** como evidência e atribua ✅/⚠️/❌. Não especular — apenas o que pode confirmar no código. Liste 'Top gaps to flag for return' no final, ordenados por severidade. Critérios: [colar AC do Jira]. Limite: ~250 linhas no relatório."*

Em paralelo: rodar 1 agent por feature.

### Etapa 5 — Reconciliar vídeo vs código

- Itens nos **dois** = high confidence, prioridade alta
- Só no **vídeo** = visual/UX (sticky, layout, copy visível, fluxo)
- Só no **código** = silent bugs (handler vazio, hardcode, lógica de filtro)
- **Não duplicar** registros que o usuário já listou (sempre checar a lista dele primeiro).

### Etapa 6 — Filtro de priorização (CRÍTICO — preferência da Ohana)

**Manter sempre** (são structural / impactam UX ou trust):

- Bugs funcionais: botão sem handler, rota quebrada, filtro no-op, validação errada, dado errado
- Bugs de integridade: total na tela ≠ amount cobrado, status verde quando in_progress, mensagem que diz X mas sistema faz Y
- i18n: hardcoded EN em UI PT (ou vice-versa)
- Layout: sticky bottom faltando, scroll quebrando, elemento sumindo atrás do teclado
- Spec violations explícitas em AC (especialmente em features de pagamento)
- "Look clickable, but isn't" (botão decorativo): essa é UX subjetiva, mas a Ohana liga
- Erros visuais que afetam mental model do usuário (status color contradictory, info hierarchy errada)

**Dropar por default** (a Ohana corta esses):

- Copy minutiae: "Criar conta" vs "Criar minha conta", "1º" vs "primeiro", subtitles um pouco diferentes
- Naming de ícone/componente (SocialMattIcon que deveria virar SossialIcon)
- Ordering de tabs (a menos que mude semântica)
- Dead code que não é importado
- Sugestões de "v2" / futuras melhorias
- Defaults de schema (ex: end_time 18:00 vs 17:00) a menos que afete UX visível

**Quando estiver em dúvida**, pergunte: *"Esse item afeta a percepção ou mental model do usuário?"* Se sim, mantém. Se não, dropa.

### Etapa 7 — Redigir os comentários

**Tom Ohana:**

```
Tested and {partially validated / not validated / fully validated}.

To fix:

1. {Descrição em inglês plano, sem jargão dev. Pode citar file:line quando ajuda o desenvolvedor encontrar, mas o enunciado é em linguagem de produto, não técnica.}

2. {Próximo item, na mesma estrutura.}

3. {…}
```

**Regras absolutas:**

- **NÃO incluir "Evidence:" no fim de cada item.** A Ohana anexa as evidências manualmente.
- **Inglês** mesmo se a conversa for em PT (o board SOS usa EN nos comments).
- **Frases curtas** e específicas. Verbos de ação.
- **"Per the spec"** pra justificar quando relevante.
- **Severity ordering**: bloqueador → estrutural → UX → cosmético.
- Cite **file:line** quando o dev precisa encontrar (`src/foo.tsx:123`), mas não use linguagem técnica no enunciado.

### Etapa 8 — Aprovação humana (CRÍTICO)

**Nunca postar sem ok explícito.** Apresentar drafts agrupados por card:

```
## SOS-XXX — Tested and partially validated (N itens)

1. ...
2. ...
3. ...
```

Pedir explicitamente: *"Posso postar? Quer ajustar/cortar/adicionar algum item?"*

Se ela cortar itens, **reflexionar:** anotar que tipo de item ela cortou (geralmente copy/cosmetic). Aprender pra próxima sessão — refinar o filtro da Etapa 6.

### Etapa 9 — Postar + transitar

- `addCommentToJiraIssue` em paralelo pra todos os cards aprovados.
- Retornar comment IDs + links focados (`?focusedCommentId=XXX`).
- Perguntar se quer **transitar** os cards que NÃO precisam de retorno:
  - Board SOS: `Testing → Ready for Homolog (21) → Ready to Release (11) → Done (211)` (3 transições)
  - Outros boards: usar `getTransitionsForJiraIssue` pra descobrir.
- Listar quais cards manteve em Testing (os que receberam retorno) vs quais foram pra Done.

### Etapa 10 — Slack-ready (opcional)

Se a usuária pedir mensagem pro Slack, gerar texto curto em **português coloquial**, com:
- Saudação amigável ("Oie!")
- Lista de cards revisados com links diretos
- Tom: "deixei retornos, qualquer dúvida me chama"
- Emoji discreto (🤙 no final OK)

---

## Anti-patterns (NUNCA fazer)

- ❌ Auditar branch velho (Etapa 0 não é opcional)
- ❌ Inventar paths/linhas — só cite o que viu no código
- ❌ Postar sem aprovação
- ❌ Reportar copy minutiae que não impacta UX
- ❌ Escrever comentário em PT (board SOS usa EN)
- ❌ Duplicar itens que o usuário já reportou
- ❌ Incluir "Evidence:" no template (a Ohana anexa manual)
- ❌ Postar 10+ itens sem filtrar — Etapa 6 existe pra isso

## Heurísticas específicas do board SOS

- Comentários em inglês mesmo que o produto seja PT
- Bugs i18n (PT/EN mixing) **são sempre válidos** — manter
- Sticky bottom de botão é reclamação recorrente — checar especificamente em CreatePost, Onboarding, OTP screens
- `optional_fields_completed` aparenta gap mas é trigger legítimo de SOS-315/316 (spec contradiz SOS-327) — **não reportar** como bug
- Spec de pricing (Roll Review) — sempre validar que total exibido = amount cobrado pelo Stripe
- Comissão sOSSiety = 10% sobre instructor price; é INVISÍVEL pro practitioner
- Vídeos vêm geralmente de WhatsApp no `~/Downloads`; screen recordings vêm do `~/Desktop`
- Pedir confirmação antes de transitar cards — nunca presumir
- A Ohana é PM, escreve em English nos cards do SOS, em PT na conversa com Claude

## Outputs esperados

1. Tabela de cards auditados com verdict + nº de itens
2. Drafts dos comentários por card (filtrados pela Etapa 6)
3. Pós-aprovação: comment IDs + links focados
4. Opcional: mensagem Slack
5. Opcional: status transitions aplicadas
6. Reflexão final: itens que a Ohana cortou nesta sessão (pra refinar o filtro futuro)
