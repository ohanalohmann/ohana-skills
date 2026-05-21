# Fazenda Guanabara — Módulos e Entidades do Sistema

## Sumário

- [Gestão Animal](#gestão-animal)
- [Reprodução](#reprodução)
- [Partos e Crias](#partos-e-crias)
- [Maquinário e Manutenção](#maquinário-e-manutenção)
- [Operações de Campo](#operações-de-campo)
- [Dashboard e Relatórios](#dashboard-e-relatórios)
- [Configurações e Sistema](#configurações-e-sistema)
- [Integração ABCZ](#integração-abcz)
- [Notificações e Logs](#notificações-e-logs)

---

## Gestão Animal

### Entidade: Animal
Entidade central do sistema. Cada animal possui:
- **Identificação**: brinco eletrônico, número de registro
- **Dados zootécnicos**: raça, sexo, categoria (vaca, bezerra, novilha, touro, bezerro, novilho)
- **Genealogia**: referência a pai (reprodutor) e mãe
- **Localização**: pasto/lote atual
- **Status reprodutivo**: ativa, gestante, descartada, morta

**Categoria automática**: O sistema pode atualizar a categoria do animal automaticamente (ex: bezerra → novilha → vaca ao atingir idade/peso determinados). Ver `FG-2838`, `FG-2844`, `FG-2850`.

### Movimentações
- **Individual**: transferência de um animal entre pastos/lotes
- **Coletiva**: movimentação em grupo (breeding group, lote)

### Avaliações (Evaluation)
Registro de pontuações e avaliações zootécnicas dos animais em determinadas datas.

### Pesagens (Measuring Station)
Registros de peso dos animais. Vinculados a uma estação de pesagem (balança) física.

---

## Reprodução

### Estação de Monta (Breeding Station)
Período reprodutivo delimitado por datas de início e fim. Dentro de uma estação, grupos de fêmeas são expostos a touros ou inseminação artificial.

### Grupo Reprodutivo (Breeding Group)
Agrupamento de fêmeas para reprodução dentro de uma estação de monta. Pode ser de monta natural (com touro) ou inseminação artificial.

### Animal Reprodutor (Breeding Animal)
Registro específico de um animal atuando como reprodutor (touro) em um grupo reprodutivo.

### Inseminação (Insemination)
Registro de inseminação artificial de uma fêmea, incluindo:
- Data da inseminação
- Sêmen utilizado (doador/touro)
- Técnico responsável
- Protocolo hormonal associado (se houver)

### Diagnóstico Reprodutivo (Reproductive Diagnostics)
Resultado do exame de diagnóstico de gestação (DG) de uma fêmea:
- **Positivo (gestante)**: cálculo de previsão de parto com base na data de inseminação ou monta
- **Negativo**: animal retorna ao ciclo reprodutivo
- Vinculado à inseminação ou monta correspondente

### Tratamento Hormonal (Hormonal)
Registro de aplicação de hormônios (protocolos de sincronização de cio/ovulação):
- Tipo de protocolo
- Datas de cada etapa do protocolo
- Animais participantes

### Recomendação de Acasalamento (Mating Recommendation)
Sugestões genéticas de cruzamento (qual touro para qual vaca) baseadas em critérios de melhoramento genético.

---

## Partos e Crias

### Parto (Calf Birth)
Registro de nascimento de um bezerro:
- Data do parto
- Identificação da mãe
- Identificação do pai (inferida da inseminação/monta)
- Dados da cria: sexo, peso ao nascer, status (vivo/morto)
- Criação automática do animal cria no sistema (com genealogia preenchida)

---

## Maquinário e Manutenção

### Maquinário
Cadastro de máquinas e equipamentos da fazenda:
- Tipo (trator, colheitadeira, pulverizador, veículo, etc.)
- Modelo, ano, número de série
- Status operacional

### Ordem de Serviço (Service Order)
Solicitação de manutenção ou serviço em um maquinário:
- Tipo: preventiva, corretiva, preditiva
- Descrição do problema ou serviço
- Data solicitada e data de execução
- Responsável técnico
- Status: aberta, em andamento, concluída

### Manutenção (Maintenance)
Registro de manutenção executada. Alimenta:
- **Gráfico de histórico de manutenções realizadas** (`FG-2711`)
- **Gráfico de cumprimento de prazo** (`FG-2713`)
- **Top 5 tipos de falha** (`FG-2714`)
- **Histórico de uso por tipo de maquinário** (`FG-2715`)
- **Composição da frota** (`FG-2716`)
- **Maquinários com maior volume de manutenção** (`FG-2717`)
- **Top 10 maquinários mais utilizados** (`FG-2718`)

---

## Operações de Campo

### Manejo (Handling)
Registro de atividades de manejo realizadas em animais:
- Vacinação, vermifugação, casqueamento, pesagem, banho carrapaticida, etc.
- Data, animais envolvidos, produto utilizado

### Precipitação (Precipitation)
Registro de chuvas na fazenda:
- Data e volume (mm)
- Estação pluviométrica
- Alimenta gráficos de histórico de chuvas no dashboard

### Identificação Eletrônica
Suporte a brincos eletrônicos (RFID) para identificação dos animais. Integrado ao fluxo de cadastro e movimentação.

---

## Dashboard e Relatórios

### Dashboard Principal
Indicadores do rebanho:
- Total de animais por categoria
- Taxa de prenhez
- Previsões de parto
- Eficiência reprodutiva

### Exportação de Dados
Formatos disponíveis: PDF, Excel (xlsx), CSV.

### Genealogia
Visualização da árvore genealógica de um animal (pai, mãe, avós, filhos).

---

## Configurações e Sistema

### Parâmetros do Sistema (System Parameters)
Configurações globais da fazenda: raças cadastradas, categorias de animais, tipos de manutenção, etc.

### Associação (Association)
Configuração da fazenda/organização cliente no sistema. Cada instalação pode ter múltiplas fazendas ou unidades.

### Log do Sistema (System Log)
Auditoria de ações realizadas no sistema: quem fez o quê e quando.

---

## Integração ABCZ

A Associação Brasileira de Criadores de Zebu (ABCZ) é o órgão que registra animais da raça zebuína no Brasil. O sistema integra via **SOAP (protocolo legado)** usando a biblioteca Python `Zeep`.

**Fluxos integrados:**
- Sincronização de protocolos reprodutivos
- Envio de registros de nascimento e genealogia
- A integração pode ser habilitada/desabilitada por configuração (`ABCZ_ENABLED`)

**Cronjobs relevantes:**
- `sync_abcz_protocols` — sincroniza protocolos pendentes com ABCZ
- `sync_animal_reproductions` — atualiza dados reprodutivos
- `disable_expired_breeding` — desativa estações de monta expiradas
- `calculate_animal_units` — calcula unidade animal (UA) do rebanho

---

## Notificações e Logs

### Notificações (Notification)
Sistema de notificações internas para alertas do sistema (ex: prazo de manutenção vencido, diagnóstico de gestação pendente).

### Log de Sistema
Rastreamento de todas as ações realizadas por usuários para fins de auditoria.

---

## Fluxos Reprodutivos — Visão Geral

```
Estação de Monta
  └─ Grupo Reprodutivo
        ├─ Monta Natural (Touro ↔ Fêmeas)
        └─ Inseminação Artificial
              ├─ Protocolo Hormonal (opcional)
              └─ Inseminação
                    └─ Diagnóstico Reprodutivo (DG)
                          ├─ Positivo → Previsão de Parto → Parto → Cria (novo Animal)
                          └─ Negativo → Retorna ao ciclo
```

---

## Entidades do Backend (use_case/)

Lista completa dos módulos de negócio no backend:

| Módulo | Finalidade |
|---|---|
| `animal` | CRUD e regras de animal |
| `abcz` | Integração ABCZ |
| `association` | Configuração da fazenda/organização |
| `breeding_animal` | Reprodutor em grupo reprodutivo |
| `breeding_group` | Grupo de fêmeas para reprodução |
| `breeding_station` | Estação de monta (período) |
| `calf_birth` | Registro de partos e crias |
| `collective_movement` | Movimentação em grupo |
| `dashboard` | Dados para dashboard e indicadores |
| `evaluation` | Avaliações zootécnicas |
| `export` | Exportação de dados (PDF, Excel, CSV) |
| `handling` | Manejos (vacinação, etc.) |
| `hormonal` | Tratamentos hormonais |
| `insemination` | Inseminação artificial |
| `maintenance` | Manutenções e ordens de serviço |
| `mating_recommendation` | Recomendações genéticas |
| `measuring_station` | Pesagens e estações de balança |
| `notification` | Sistema de notificações |
| `precipitation` | Dados pluviométricos |
| `reports` | Relatórios customizados |
| `reproductive_diagnostics` | Diagnóstico de gestação (DG) |
| `service_order` | Ordens de serviço de maquinário |
| `system_log` | Auditoria de ações |
| `system_parameters` | Parâmetros de configuração global |
