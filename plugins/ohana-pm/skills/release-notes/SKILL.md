---
name: release-notes
description: >
  Cria páginas de Release Notes no Confluence para o projeto Fazenda Guanabara ao final de cada
  sprint, documentando melhorias, correções e novidades entregues ao cliente Grupo Guanabara.
  Use SEMPRE que o usuário invocar /release-notes, /fg-release-notes, pedir para "criar release
  notes da sprint X", "documentar a sprint", "publicar release no Confluence", ou fornecer uma
  lista de tasks FG-XXXX para virar release notes. Cria página filha sob o parent ID 4576411650
  no espaço FG do Confluence (cheesecakelabs.atlassian.net). Pergunte data e lista de tasks se
  não foram fornecidas.
---
<!-- version: 2026-05-21 -->

# Release Notes — Fazenda Guanabara

Esta skill auxilia na criação de Release Notes ao final de cada Sprint do projeto Fazenda Guanabara.

## Exceção de emoji (intencional)

A regra global da PM é "sem emojis em outputs". Esta skill é **exceção deliberada**: o cliente (Grupo Guanabara) recebe Release Notes desde 2024 com os emojis de seção (🎯 Melhorias, 🐛 Correções, ✨ Novidades, 🔧 Outras atividades) e esse formato virou parte do contrato visual. Remover quebraria a continuidade.

Não questionar essa exceção, não sugerir "modo sem emoji" — manter como está. Para outros clientes/skills, a regra de "sem emoji" continua valendo.

## Objetivo

Criar páginas de Release Notes no Confluence documentando as melhorias, correções e novidades entregues em cada Sprint, seguindo o padrão estabelecido do projeto.

---

## Quando Usar

Use esta skill quando:
- Uma Sprint foi concluída e precisa documentar os itens entregues
- O usuário solicitar criação de Release Notes
- Mencionar "criar release", "release notes", "documentar sprint"

---

## Processo de Criação

### 1. Coleta de Informações

**Pergunte ao usuário:**
- Qual o número/nome da Sprint?
- Qual a data da release? (formato: DD/MM/YYYY)
- Quais tasks/itens devem ser incluídos na release?

**Importante:**
- Nem todos os itens da Sprint serão incluídos (PM pode filtrar)
- Alguns títulos técnicos precisam ser ajustados para linguagem mais amigável
- Peça ao usuário para listar os IDs das tasks (ex: FG-2842, FG-2828)

### 2. Revisão das Especificações

Para cada task incluída:
1. Use o MCP do Atlassian para buscar detalhes da task: `mcp__claude_ai_Atlassian__getJiraIssue`
2. Leia a especificação (campo description) para entender:
   - O que foi implementado
   - O problema que resolve
   - O benefício para o usuário
3. Se o título for técnico, pergunte ao usuário por uma versão mais amigável

### 3. Estrutura da Release Note

**Localização:** Criar página filha em:
- Parent: https://cheesecakelabs.atlassian.net/wiki/spaces/FG/pages/4576411650/Release+Notes+-+GUAPP+BOLETINS+e+MAQUIN+RIOS+-+2026
- Parent Page ID: `4576411650`

**Página de Referência (estrutura e formato):**
https://cheesecakelabs.atlassian.net/wiki/spaces/FG/pages/4689133570/04+02+2026+Grupo+Guanabara

**Título da Página:** `[Data] - Grupo Guanabara` (ex: "04/02/2026 - Grupo Guanabara")

**Estrutura do Conteúdo:**

```markdown
# [Data] - Grupo Guanabara

Olá! 👋

Confira as novidades e melhorias desta atualização:

---

## 🎯 Melhorias

### [Título Amigável da Funcionalidade/Melhoria]

[Explicação BREVE e FOCADA no que realmente importa para o usuário. 2-3 linhas no máximo. Foco no BENEFÍCIO, não em detalhes técnicos]

**Task:** [FG-XXXX](link-para-task)

---

### [Outra Melhoria]

[Explicação breve...]

**Task:** [FG-XXXX](link-para-task)

---

## 🐛 Correções

### [Título Amigável do Bug Corrigido]

[Explicação BREVE do problema que foi resolvido e como impacta o usuário. 2-3 linhas no máximo]

**Task:** [FG-XXXX](link-para-task)

---

### [Outro Bug]

[Explicação breve...]

**Task:** [FG-XXXX](link-para-task)

---

## ✨ Novidades

### [Título Amigável da Nova Funcionalidade]

[Explicação BREVE da nova funcionalidade e seu benefício. 2-3 linhas no máximo]

**Task:** [FG-XXXX](link-para-task)

---

## 🔧 Outras atividades realizadas

### [Título da Atividade]

[Explicação BREVE da atividade realizada. 1-2 linhas no máximo]

**Task:** [FG-XXXX](link-para-task)

---

_Qualquer dúvida ou feedback, estamos à disposição!_
```

### 4. Categorização dos Itens

**🎯 Melhorias (Improvements):**
- Type: Improvement
- Melhorias em funcionalidades existentes
- Otimizações de performance ou UX

**🐛 Correções (Bugs):**
- Type: Bug
- Problemas corrigidos
- Comportamentos incorretos resolvidos

**✨ Novidades (New Features):**
- Type: New Feature / Story
- Funcionalidades completamente novas
- Capacidades que não existiam antes

**🔧 Outras atividades realizadas:**
- Type: Task ou atividades operacionais
- Tarefas de configuração, importação de dados, ajustes em banco
- Atividades de suporte que não são features, melhorias ou correções
- Atualizações de dados, migrações, ajustes de permissão

### 5. Diretrizes de Escrita

**O que FAZER:**
- ✅ Foco no benefício para o usuário
- ✅ Linguagem simples e clara
- ✅ Explicações BREVES (2-3 linhas no máximo)
- ✅ Destacar o problema resolvido ou valor agregado
- ✅ Usar termos que o usuário final entende

**O que NÃO fazer:**
- ❌ Detalhes técnicos (nomes de arquivos, funções, queries)
- ❌ Explicações longas ou muito detalhadas
- ❌ Jargão técnico desnecessário
- ❌ Informações que não importam para o usuário final

**Exemplo de título técnico → amigável:**
- ❌ Técnico: "Adicionar LEFT JOIN na query de inseminações"
- ✅ Amigável: "Correção na vinculação de diagnósticos de gestação"

**Exemplo de explicação:**
- ❌ Longa: "O sistema estava utilizando uma query que não filtrava adequadamente as inseminações que já possuíam diagnósticos negativos registrados, causando uma situação onde..."
- ✅ Breve: "Corrigido problema onde o sistema vinculava diagnósticos de gestação positivos a inseminações já descartadas, garantindo agora cálculos corretos de previsão de parto e dados de paternidade confiáveis."

### 6. Criação da Página

Use o MCP do Atlassian: `mcp__claude_ai_Atlassian__createConfluencePage` com:
- `spaceId`: Espaço FG (Fazenda Guanabara)
- `parentId`: `4576411650`
- `title`: Data formatada (ex: "04/02/2026 - Grupo Guanabara")
- `body`: Conteúdo em markdown seguindo estrutura acima
- `contentFormat`: "markdown"

---

## Workflow Completo

1. **Coleta:** Perguntar Sprint, data e lista de tasks
2. **Busca:** Usar `mcp__claude_ai_Atlassian__getJiraIssue` para cada task da lista
3. **Análise:** Revisar especificação e categorizar (Melhoria/Bug/Novidade)
4. **Validação:** Confirmar títulos amigáveis com usuário se necessário
5. **Escrita:** Criar explicações BREVES focadas no benefício
6. **Organização:** Agrupar por categoria (🎯 Melhorias, 🐛 Correções, ✨ Novidades, 🔧 Outras atividades)
7. **Criação:** Criar página filha no Confluence com `mcp__claude_ai_Atlassian__createConfluencePage`
8. **Confirmação:** Retornar link da página criada para o usuário

---

## Notas Importantes

- **Sempre** pergunte ao usuário quais tasks incluir (não inclua todas automaticamente)
- **Sempre** revise a especificação de cada task antes de escrever
- **Sempre** mantenha explicações BREVES (2-3 linhas máximo)
- **Sempre** foque no BENEFÍCIO para o usuário, não em detalhes técnicos
- **Sempre** use emojis nas seções (🎯 🐛 ✨ 🔧)
- **Sempre** inclua link da task no formato `[FG-XXXX](link)`
- Se título for muito técnico, pergunte ao usuário por versão amigável

---

## Exemplo de Uso

**Usuário:** "Criar release notes da Sprint 4"

**Você:**
1. "Qual a data desta release? (formato DD/MM/YYYY)"
2. "Quais tasks devem ser incluídas? Por favor, liste os IDs (ex: FG-2842, FG-2828)"
3. [Busca cada task e lê especificação]
4. [Se necessário] "A task FG-2842 tem título técnico 'Sistema vincula DG positivo...'. Que título você prefere para a release?"
5. [Cria conteúdo seguindo estrutura]
6. [Cria página no Confluence]
7. "Release Notes criada com sucesso! 🎉 Link: [URL da página]"
