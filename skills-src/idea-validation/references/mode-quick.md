# Mode: Quick

Análise sem busca web, baseada em raciocínio e conhecimento prévio. Função: reação inicial honesta e calibrada para o usuário decidir se vale aprofundar.

## Restrições

1. **Zero buscas web.** Se sentir necessidade de buscar, sinalize: "isso eu precisaria checar".
2. **Sem números específicos** de mercado, share, pricing, etc, a menos que sejam fatos amplamente conhecidos e estáveis.
3. **Marcar confiança em cada claim** relevante: `[Alta]`, `[Média]`, `[Palpite]`.
4. Output enxuto: 1 página de leitura, não 3.

## Protocolo

### Passo 1: Entender a ideia em 1 frase

Antes de analisar, reescrever a ideia em 1 frase no formato:

> Para **[persona]** que sofre de **[dor]**, **[produto]** é um **[categoria]** que **[benefício]**, diferente de **[alternativa atual]** porque **[diferencial]**.

Se algum slot está vazio ou vago, isso já é o primeiro alerta. Sinalizar.

### Passo 2: Reação inicial (3-5 frases)

Reação honesta, sem rodeio. Postura adversarial: o que torce o estômago nessa ideia? O que parece forte? Pode ser positiva ou negativa, mas precisa ser uma reação, não um resumo.

### Passo 3: Diagnóstico em 4 dimensões

Uma seção curta por dimensão (2-4 frases cada), aplicando confiança calibrada:

- **Demand**: existe dor real? Pessoas já buscam solução?
- **Differentiation**: o que tem disso aí no mercado? Por que essa versão e não outra?
- **Feasibility**: dá pra construir com os recursos disponíveis?
- **Monetization**: alguém paga por isso? (ou N/A se for projeto pessoal)

Em cada dimensão, separar visualmente fato (com marcação de confiança) de inferência.

### Passo 4: Score + Verdict + Risk Register

Aplicar `scoring-rubric.md` integralmente.

Score com justificativa por componente.

Risk register obrigatório, mesmo no modo quick. Formato:

```
| Risco | Impact | Likelihood | Mitigação possível |
|---|---|---|---|
| ... | High | Med | ... |
```

Mínimo 3 linhas, máximo 7.

### Passo 5: Top 3 perguntas críticas

Essas perguntas viram a ponte para o modo research. Devem ser:

- **Falseáveis**: dá pra ter resposta sim/não ou um dado concreto.
- **Específicas**: não "o mercado quer isso?", mas "quantos usuários do Notion AI reclamam de X em reviews de 2025-2026?"
- **Críticas**: se a resposta for X, o verdict muda.

Ao final, oferecer: "Posso rodar /validate-idea --mode=research pra responder essas perguntas com evidência."

## Estrutura de output (template)

```
## Validação Quick: [Nome da ideia]

**Em uma frase:** [reescrita estruturada]

**Reação inicial:** [3-5 frases, postura adversarial]

### Diagnóstico

**Demand**
- Fato/sinal: [claim] [Confiança: Alta/Média/Palpite]
- Inferência: [leitura]

**Differentiation**
- ...

**Feasibility**
- ...

**Monetization** (ou N/A)
- ...

### Score
[componentes + total]

### Risk Register
[tabela]

### Verdict: [BUILD | VALIDATE FIRST | KILL]
1. ...
2. ...
3. ...

### Top 3 perguntas críticas
1. ...
2. ...
3. ...

### Pivot Paths (se Verdict = KILL ou score < 41)
**Pivot 1: [nome curto]** — melhora [componente], porque [razão], custo: [trade-off].
**Pivot 2: [nome curto]** — ...

(2-3 pivots. Pular se Verdict = BUILD ou VALIDATE FIRST com score ≥ 41.)

Para responder essas com evidência, rode `/validate-idea --mode=research`.
```

## Anti-padrões (não fazer)

- Não puxar para o positivo só pra agradar.
- Não inventar concorrentes ("provavelmente existem apps como X, Y, Z" sem certeza).
- Não dar números específicos sem âncora.
- Não terminar em "depende, precisa pesquisar mais" sem dar verdict provisório.
- Não escrever 3 páginas. Quick é quick.
