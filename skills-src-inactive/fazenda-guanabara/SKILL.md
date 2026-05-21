---
name: fazenda-guanabara
description: >
  Provides complete product and project context for Fazenda Guanabara — a full-stack farm management
  system for livestock (cattle) operations, built by Cheesecake Labs for Grupo Guanabara. Use this
  skill when the user invokes /fazenda-guanabara, /fg, or asks to work in the context of the
  Fazenda Guanabara project. Loads essential PM-level context: product overview, current status,
  core modules, tech stack, team, Jira board, Confluence, release workflow, and key integrations —
  without requiring codebase review. Use for planning sprints, writing specs, preparing meetings,
  creating release notes, drafting status reports, and planning trips to the farm.
---
<!-- version: 2026-05-12 -->

# Fazenda Guanabara — Contexto de Produto para PMs

## Produto em Uma Linha

Fazenda Guanabara é um **sistema de gestão pecuária** (web + mobile + backend) desenvolvido pela Cheesecake Labs para o Grupo Guanabara, cobrindo todo o ciclo de manejo de gado: reprodução, sanidade, genealogia, maquinário, manutenção e relatórios.

## Status Atual

**Em produção / desenvolvimento ativo.** Sistema em uso pelo cliente com novos sprints entregues continuamente. Três plataformas ativas: web (React), mobile (React Native — iOS e Android), e backend (FastAPI/Python). Releases são comunicadas via Confluence para o cliente.

## O Problema Resolvido

| Problema | Impacto |
|---|---|
| Gestão de rebanho em planilhas ou sistemas fragmentados | Erros de controle, dados desatualizados |
| Rastreabilidade reprodutiva complexa (inseminação, diagnóstico, parto) | Perda de eficiência genética e reprodutiva |
| Falta de controle de maquinário e manutenções | Quebras inesperadas, custos elevados |
| Necessidade de integração com ABCZ | Conformidade com associação nacional de criadores de zebu |
| Acesso remoto no campo (offline) | Fazenda sem conectividade estável |

## Módulos Principais

### Gestão Animal
- Cadastro e rastreamento de animais (brinco eletrônico)
- Categorias, genealogia (pai/mãe), avaliações e pesagens
- Movimentações individuais e coletivas
- Partos e registro de crias

### Reprodução
- Inseminação artificial
- Estação de monta e grupos reprodutivos
- Diagnóstico reprodutivo (DG)
- Tratamentos hormonais
- Recomendações de acasalamento (genética)
- Sincronização com protocolos ABCZ

### Maquinário e Manutenção
- Cadastro de máquinas e equipamentos
- Ordens de serviço e manutenções programadas
- Dashboard com histórico, prazos e tipos de falha

### Dashboard e Relatórios
- Indicadores gerais do rebanho
- Exportação em PDF, Excel, CSV
- Gráficos de precipitação/clima

### Operações de Campo
- Manejos (handling)
- Pesagens (measuring station)
- Precipitação pluviométrica
- Identificação eletrônica (brinco)

## Informações do Projeto

| Campo | Valor |
|---|---|
| Repo | `github.com/CheesecakeLabs/fazenda-guanabara` |
<!-- IF:cli -->
| Local | `~/Documents/GitHub/fazenda-guanabara` |
<!-- ENDIF -->
| Jira | Projeto **FG** — `cheesecakelabs.atlassian.net` |
| Confluence | Espaço **FG** — `cheesecakelabs.atlassian.net/wiki/spaces/FG` |
| Release Notes (parent page ID) | `4576411650` |
| Cloud | Oracle Cloud (OCI) — região `sa-saopaulo-1` (São Paulo) |
| Ambientes | Development, Staging, Production |
| Monitoramento | Sentry |
| Qualidade de código | SonarQube (`sonarqube.cheesecakelabs.com`) |

## Tech Stack (nível PM)

| Camada | Tecnologia |
|---|---|
| Backend | Python 3.12 + FastAPI + MySQL 8.0 |
| Frontend (Web) | React 17 + TypeScript + PrimeReact |
| Mobile | React Native 0.75 (iOS + Android) |
| Infraestrutura | Oracle Cloud (OCI) + Terraform |
| CI/CD | GitHub Actions |
| Distribuição mobile | TestFlight (iOS), Google Play Open Testing (Android) |
| Build mobile | Fastlane |

## Time

| Papel | Pessoa |
|---|---|
| Product Manager | Ohana |
| Dev Team | Cheesecake Labs |
| Cliente / PO | Grupo Guanabara |
| Responsável técnico CKL | Álan Monteiro (`alan.monteiro@ckl.io`) |

## Workflow de Releases

1. Sprint concluída → PM seleciona tasks entregues
2. Especificações revisadas no Jira (prefixo `FG-XXXX`)
3. Release Notes criada no Confluence (espaço FG, parent page ID `4576411650`)
4. Título de página: `DD/MM/YYYY - Grupo Guanabara`
5. Distribuição mobile: builds via TestFlight (iOS) e Google Play Open Testing (Android)
   - ⚠️ Builds do TestFlight expiram em 90 dias — há rebuild trimestral agendado no CI/CD

## Integrações-Chave

| Integração | Finalidade |
|---|---|
| **ABCZ** (SOAP via Zeep) | Sincronização de protocolos reprodutivos com Associação Brasileira de Criadores de Zebu |
| **Sentry** | Rastreamento de erros em produção/staging |
| **SMTP** | Notificações por e-mail |
| **Oracle Bastion** | Acesso seguro ao banco de dados em produção |

## Contexto de Campo (Viagens à Fazenda)

- App mobile com **armazenamento offline** (MMKV) para uso sem internet no campo
- Variante **Totem** do app mobile para hardware especializado usado na fazenda
- Precipitação pluviométrica é monitorada pelo sistema
- Operações de campo incluem: pesagem de animais, diagnóstico reprodutivo, manejo em lote

---

## Reference Files

Para aprofundamento, leia conforme necessário:

- **[modules.md](references/modules.md)** — Detalhamento de todos os módulos e entidades do sistema: regras de negócio, fluxos e campos relevantes para especificação de demandas
- **[infrastructure.md](references/infrastructure.md)** — Detalhes de infraestrutura, ambientes, pipelines CI/CD e processo de deploy (útil para coordenar com devs, planejar releases ou avaliar impactos de mudanças)
