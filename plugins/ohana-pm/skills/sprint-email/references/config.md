# Sprint Email Config (editável sem republicar)

Constantes e IDs externos usados pela skill. Editar aqui quando time, cliente, ou board mudarem.

## Destinatários do email

| Campo | Valor |
|---|---|
| Para | `cbaccarat@fguanabara.com.br`, `victor@fguanabara.com.br` |
| CC | `cklguanabara@ckl.io` |
| Assunto template | `[CKL/GGuanabara] Planejamento Sprint {N}` |

Trocar Caio/Victor exige alinhar com o Account Manager antes — o email vai diretamente pro cliente final.

## Atlassian (Cheesecake Labs)

| Campo | Valor |
|---|---|
| Cloud ID | `b9e91038-c35a-4c0e-9326-f49612307864` |
| Project key | `FG` |
| Sprint custom field | `customfield_10008` |
| Story points custom field | `customfield_10026` |

## Confluence (Release Notes do FG)

| Campo | Valor |
|---|---|
| Space | `FG` |
| Parent page ID | `4576411650` |
| Title template | `DD/MM/YYYY - Grupo Guanabara` |

## JQL templates

**Issues da sprint (excluindo subtasks):**
```
project = FG AND sprint = {sprintId} AND issuetype not in subTaskIssueTypes() ORDER BY issuetype ASC
```

**Descobrir sprint ID a partir de uma issue de referência:** ler `customfield_10008[0].id` da issue. Buscar por nome de sprint falha quando há sprints homônimas de anos diferentes.

## Saudação

Padrão: `Boa tarde, Caio e Victor!`

Se a sprint começar pela manhã, ajustar pra `Bom dia, Caio e Victor!`.

## Como atualizar

Edite este arquivo direto. A skill lê esses valores em runtime via referência no SKILL.md. Sem necessidade de republish, exceto quando mudar a estrutura (adicionar novo campo).
