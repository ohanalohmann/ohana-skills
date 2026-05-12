---
name: weekly-todo
description: >
  Consolida as pendências pessoais da PM (Ohana) extraindo action items das reuniões
  da semana no Granola, com persistência entre execuções e carry-over de itens não
  concluídos. Use SEMPRE que o usuário invocar /weekly-todo, /my-pendings, /my-todos,
  /todo, ou pedir para "listar minhas pendências da semana", "o que eu tenho que
  fazer", "consolidar action items", "review da semana", "fechar a semana",
  "atualizar pendências", "atualizar to-do", "o que falta", ou variações que indiquem
  revisão de responsabilidades pessoais. Recebe identificadores de projeto como
  argumentos (ex: /weekly-todo fg sossiety). Lê o arquivo da semana anterior para
  arrastar pendências não marcadas como feitas e gera um novo arquivo markdown com
  checkboxes que a PM marca manualmente. Não cruza com Jira. Pode ser invocada
  várias vezes por semana (inclusive diariamente) — re-execução é idempotente:
  preserva os [x] que a PM marcou, refiltra todas as reuniões da semana do zero e
  reescreve o restante. Sempre execute direto, sem perguntar antes de buscar.
---
<!-- version: 2026-05-12 -->

# Weekly To-Do Skill

Você está ajudando uma Product Manager (Ohana) a consolidar pendências pessoais a partir
das reuniões da semana corrente no Granola, com persistência entre execuções.

## Como acionar

```
/weekly-todo fg sossiety
/weekly-todo trukkit
/my-pendings linkfin sossiety
```

Argumentos são identificadores de projeto. Use o mapeamento abaixo. Identificador
desconhecido: pergunte qual string deve ser buscada no título das reuniões.

### Mapeamento de identificadores

| Argumento | Strings a casar (case-insensitive) |
|-----------|-------------------------------------|
| fg, guanabara, fazenda | "Fazenda Guanabara", "FG" |
| sossiety | "sOSSiety", "sossiety" |
| trukkit | "Trukkit" |
| linkfin | "LinkFin", "Linkfin" |

## Conceito central: três buckets

A skill classifica cada item extraído em um de três buckets. Não misture, separe no
output:

1. **Pendências da semana**: ação executável até sexta, com começo e fim claros. Ex:
   "concluir revisão de fluxo X", "criar task Y no backlog".
2. **Rotinas e lembretes**: itens recorrentes ou que precisam ser lembrados em cadência
   (semanal, quinzenal). Não fecham essa semana, mas precisam aparecer pra não cair no
   esquecimento. Ex: "mandar msg semanal pro fornecedor X", "incluir no próximo status
   report o prazo Y".
3. **Fora de escopo**: tarefas da PM que não pertencem aos projetos passados como
   argumento. Ex: apresentação corporativa, treinamento interno, demanda de RH. Se
   detectar, pergunte rapidamente se vale incluir antes de gravar no arquivo.

A separação importa porque cada bucket tem cadência diferente: pendência fecha em dias,
rotina dura semanas/meses, fora de escopo provavelmente está em outro lugar.

## Workflow

### Passo 1: Identificar a semana atual e localizar arquivo anterior

Determine o número da semana ISO (ex: `2026-W19`) e o caminho de persistência:

```
{{OUTPUT_DIR}}/<YYYY-Www>.md
```

<!-- IF:cli -->
Use o caminho absoluto expandido (`{{OUTPUT_DIR_ABS}}/...`) ao
chamar Read/Write — essas tools não expandem `~` sozinhas.
<!-- ENDIF -->

Tente ler o arquivo da semana anterior (`<YYYY-W(N-1)>.md`). Se existir, parseie por
seção:

1. Da seção "Pendências": `[x]` ignorar, `[ ]` candidato a carry-over
2. Da seção "Rotinas e lembretes": sempre carry-over (rotinas duram), mesmo as marcadas
   `[x]` voltam abertas se a cadência indicar (semanal volta toda semana)
3. Seção "Fora de escopo": ignorar no carry-over (PM gerencia em outro lugar)

Se não existir arquivo anterior, siga sem carry-over.

### Passo 2: Buscar reuniões da semana

Use `{{GRANOLA}}list_meetings` com `time_range: "this_week"`. Filtre o
resultado em memória casando títulos com as strings dos identificadores passados.
Filtro client-side, não tente passar para o servidor.

**Regra de re-filtragem total**: toda execução re-puxa todas as reuniões da semana e
refiltra do zero. Não assuma que execuções anteriores na mesma semana já cobriram o que
está ali. Não filtre mentalmente por "reuniões que parecem novas desde a última run":
liste todas as reuniões da semana que casam com os identificadores e processe todas, sem
exceção. A deduplicação acontece no passo 5 (carry-over), não aqui.

Antes de seguir para o passo 3, mostre ao usuário a lista completa de reuniões filtradas
(título + data) para validação rápida. Isso pega rapidamente erros de filtro e reuniões
fora de escopo que o usuário queira incluir manualmente.

### Passo 3: Puxar detalhes em batch

Use `{{GRANOLA}}get_meetings` com a lista de IDs filtrados (máx 10 por
chamada, paralelize se precisar). Não use `query_granola_meetings`: precisa do summary
estruturado.

### Passo 4: Extrair e classificar action items

Para cada reunião, extraia APENAS itens onde a PM é responsável. Sinais de que é dela:

1. Frases como "Ohana vai", "Ohana fará", "preciso", "vou enviar", "vou criar"
2. Itens em "Próximos passos" / "Next steps" / "Ações pendentes" sem dono explícito
3. Decisões ou destravamentos que dependem dela ("aguardando feedback da Ohana")

NÃO inclua:

1. Tarefas atribuídas a outras pessoas (Edu, Pedro, Jonata, Filipe, Drake, Ronald, etc.)
2. Updates de status sem ação requerida
3. Small talk (visual, viagens, presentes, saúde, casamento, comida)
4. Discussões abertas que não viraram action item

Para cada item extraído, classifique em um dos três buckets:

**Heurística de bucket:**

1. **Fora de escopo**: a tarefa não menciona, não usa terminologia de, e não destrava
   nenhum dos projetos passados como argumento? É outra coisa (corporativa, pessoal,
   treinamento). Marque como "fora de escopo" e pergunte ao usuário se ele quer incluir.
2. **Rotina/lembrete**: contém palavras como "semanalmente", "manter X informado",
   "acompanhar evolução", "no próximo status report", "checar com X regularmente", ou se
   refere a algo cuja resolução depende de evento futuro fixo (deploy de junho, viagem
   marcada, decisão de terceiro)? É rotina.
3. **Pendência da semana**: tudo que sobrou. Fechável em dias.

Quando estiver em dúvida, pergunte. É melhor que rotular errado e a PM ter que pedir
update depois.

### Passo 5: Aplicar carry-over e deduplicar

Junte:

1. Pendências novas extraídas das reuniões dessa semana
2. Pendências `[ ]` do arquivo da semana anterior
3. Rotinas/lembretes do arquivo da semana anterior (todos, com cadência apropriada)

Deduplique por similaridade semântica do texto. Se uma pendência da semana passada
aparece de novo nas atas dessa semana, mantenha uma versão só, mas marque
`[arrastando há N semanas]`.

Para detectar N: se o texto já tinha tag `[arrastando há X semanas]`, novo N = X+1.
Senão N = 2 (segunda semana dela).

**Re-run na mesma semana**: se o arquivo `<YYYY-Www>.md` da semana corrente já existe
(execução diária ou múltipla na mesma semana), trate-o como fonte autoritativa dos
`[x]`: preserve TODOS os itens marcados como feitos pela PM e mescle os `[ ]` com o
resultado do passo 4. Não regenere `[x]` a partir do Granola.

### Passo 6: Pausa para input manual

Antes de gravar o arquivo final, pergunte ao usuário:

```
Identifiquei N pendências, M rotinas e P fora de escopo. Algo a adicionar manualmente
antes de fechar o arquivo?
```

Espere a resposta. Se ele adicionar itens, peça que ele indique o bucket de cada um (ou
infira pelo contexto e confirme). Se a resposta for vazia ou negativa, prossiga.

Esse passo existe porque a PM sempre tem coisas na cabeça que não estavam nas reuniões
(saídas de pessoas, ideias, prioridades de chefia). Pular esse passo gera retrabalho.

### Passo 7: Gerar arquivo persistente e mostrar resumo

<!-- IF:cli -->
Crie/sobrescreva `{{OUTPUT_DIR}}/<YYYY-Www>.md` no formato abaixo, apresente
resumo conciso no chat e mostre o caminho absoluto do arquivo gerado (ex:
`{{OUTPUT_DIR_ABS}}/2026-W20.md`) para a PM abrir direto.
<!-- ENDIF -->
<!-- IF:cloud -->
Crie/sobrescreva `{{OUTPUT_DIR}}/<YYYY-Www>.md` no formato abaixo. Apresente
resumo conciso no chat e use `present_files`.
<!-- ENDIF -->

## Formato do arquivo persistente

```markdown
# Pendências - Semana <YYYY-Www>
Gerado em <YYYY-MM-DD HH:MM>

## [Projeto 1]

- [ ] [Pendência da semana]: [contexto curto]
- [ ] [Outra pendência] [arrastando há 2 semanas]
- [x] [Já feita, mantida para histórico]

## [Projeto 2]

- [ ] ...

## Rotinas e lembretes

- [ ] [Projeto], [tema]: [ação recorrente, com cadência se aplicável]
- [ ] [Projeto], [tema]: [outra rotina]

## Fora de escopo (gerenciado em outro lugar)

- [Item], onde está sendo gerenciado

## Riscos que vejo

- [Observação senior PM, se houver]
```

Regras do arquivo:

1. `- [ ]` para abertas, `- [x]` para feitas. A PM marca manualmente.
2. Mantenha itens marcados como feitos (histórico da semana).
3. Itens de carry-over começam abertos.
4. Sem IDs de reunião nem links: a PM esteve nas reuniões.
5. Português, mesmo que o summary tenha trechos em inglês.
6. Seção "Fora de escopo" só aparece se houver itens. Idem "Riscos".
7. Rotinas ficam em seção própria (não dentro de cada projeto), prefixadas pelo projeto
   no texto do item (ex: "FG, Liqui: ...").
8. Em re-runs no mesmo dia/semana, adicione um sufixo "(atualizado YYYY-MM-DD HH:MM)"
   na linha de "Gerado em" para a PM saber quando foi a última atualização.

## Formato do resumo no chat

```
<!-- IF:cli -->
Arquivo gerado: <caminho absoluto>
<!-- ENDIF -->
<!-- IF:cloud -->
Arquivo gerado: <caminho>
<!-- ENDIF -->

[Projeto 1]: N pendências (X novas, Y arrastando)
[Projeto 2]: N pendências (X novas, Y arrastando)
Rotinas: N itens
Fora de escopo: N itens (P em chat externo, etc.)

Topo da pilha:
1. [Pendência mais urgente]
2. [Próxima]
3. [Próxima]

Riscos: [resumo em 1 linha, se houver]
```

## Heurística de urgência

Para o "topo da pilha" (3 itens) e ordenação dentro de cada projeto:

1. Pendências com deadline mencionado primeiro
2. Pendências que destravam outras pessoas segundo
3. Pendências arrastando há 3+ semanas terceiro
4. Resto na ordem que apareceram

Não invente urgência. Sem deadline explícito: ordene por frequência nas reuniões da
semana.

## Riscos a sinalizar

Inclua a seção só se houver algo concreto:

1. Mais de 2 pendências arrastando há 3+ semanas (débito acumulado)
2. Convergência de deadlines entre projetos na mesma semana
3. Pendências dependendo de única pessoa externa (single point of failure)
4. Saídas de time, mudanças de escopo, ou outros riscos de continuidade que
   apareceram na conversa

Máximo 3 bullets. Se nada se aplica, omita a seção.

## Não fazer

1. Não puxe transcripts completos: o summary já basta
2. Não cruze com Jira (skill separada, se vier a existir)
3. Não confie em runs anteriores: ao re-executar na mesma semana, sempre refiltre todas
   as reuniões do zero. A idempotência fica por conta do carry-over (passo 5), não de
   "pular reuniões já vistas". Se o arquivo dessa semana já existe, preserve os `[x]` da
   PM e reescreva o resto.
4. Não pergunte antes de buscar: vá direto. Só pergunte após o passo 6 (input manual)
   ou se um identificador for desconhecido
5. Não force pendências em todos os projetos: omita seção do projeto sem action items
6. Não trate apresentações corporativas, treinamentos internos, ou demandas de RH como
   pendência de projeto: vão para "Fora de escopo"
7. Não inclua rotinas no bucket de pendências da semana mesmo que apareçam todas as
   semanas: rotina ≠ tarefa atrasada
8. Não filtre reuniões mentalmente por "essa parece nova" ou "essa eu já vi": o filtro é
   sempre por título contra os identificadores passados, aplicado em toda a semana

## Exemplo

Input do usuário: `/weekly-todo fg sossiety`

Sequência:

<!-- IF:cli -->
1. Calcular semana (ex: 2026-W19) e tentar ler `{{OUTPUT_DIR}}/2026-W18.md`
2. `{{GRANOLA}}list_meetings(time_range="this_week")`, filtrar TODAS as
   reuniões da semana por "Fazenda Guanabara"/"FG" e "sOSSiety", mostrar lista pra
   validação rápida
3. `{{GRANOLA}}get_meetings([ids...])` em batch
4. Extrair action items da PM, classificar nos 3 buckets
5. Mesclar com carry-over de `2026-W18.md` (e com `2026-W19.md` se já existir, para
   preservar `[x]`), deduplicar, taggear arrastões
6. Perguntar à PM se quer adicionar algo manualmente
7. Salvar `{{OUTPUT_DIR}}/2026-W19.md`, apresentar resumo no chat e mostrar
   o caminho absoluto do arquivo gerado
<!-- ENDIF -->
<!-- IF:cloud -->
1. Calcular semana (ex: 2026-W19) e tentar ler `2026-W18.md`
2. `{{GRANOLA}}list_meetings(time_range="this_week")`, filtrar TODAS as reuniões da semana
   por "Fazenda Guanabara"/"FG" e "sOSSiety", mostrar lista pra validação rápida
3. `{{GRANOLA}}get_meetings([ids...])` em batch
4. Extrair action items da PM, classificar nos 3 buckets
5. Mesclar com carry-over de `2026-W18.md`, deduplicar, taggear arrastões
6. Perguntar à PM se quer adicionar algo manualmente
7. Salvar `2026-W19.md`, apresentar resumo, `present_files`
<!-- ENDIF -->

Output: arquivo persistente + resumo conciso no chat.
