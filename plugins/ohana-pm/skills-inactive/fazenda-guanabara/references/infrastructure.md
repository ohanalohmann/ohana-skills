# Fazenda Guanabara — Infraestrutura e Deploy

## Sumário

- [Ambientes](#ambientes)
- [Oracle Cloud (OCI)](#oracle-cloud-oci)
- [CI/CD — GitHub Actions](#cicd--github-actions)
- [Deploy Backend](#deploy-backend)
- [Deploy Frontend](#deploy-frontend)
- [Deploy Mobile](#deploy-mobile)
- [Banco de Dados](#banco-de-dados)
- [Acesso Seguro (Bastion)](#acesso-seguro-bastion)
- [Monitoramento e Qualidade](#monitoramento-e-qualidade)
- [Desenvolvimento Local](#desenvolvimento-local)

---

## Ambientes

| Ambiente | Propósito |
|---|---|
| **Development** | Testes internos e desenvolvimento ativo |
| **Staging** | Homologação antes de produção |
| **Production** | Ambiente do cliente final |

Mobile possui variante adicional: **Totem** (hardware especializado na fazenda).

---

## Oracle Cloud (OCI)

Toda a infraestrutura está na Oracle Cloud, região **sa-saopaulo-1** (São Paulo).

| Recurso OCI | Uso |
|---|---|
| Container Instances | Execução do backend e frontend (Docker) |
| MySQL Database System | Banco de dados MySQL 8.0 (HA em produção) |
| Container Registry | Registry de imagens Docker (por ambiente) |
| Load Balancer | Distribuição de tráfego |
| VCN (Virtual Cloud Network) | Redes públicas, privadas e de banco de dados |
| Bastion Service | Acesso seguro ao banco de dados |
| Object Storage | Arquivos e assets |

**Compartimentos OCI:**
- `guanabara-sys-dev` — desenvolvimento
- `guanabara-sys-prd` — produção

A infraestrutura é gerenciada como código via **Terraform** (`/infrastructure/terraform/`).

---

## CI/CD — GitHub Actions

Pipelines localizados em `.github/workflows/`:

| Pipeline | Trigger | O que faz |
|---|---|---|
| `backend-cicd.yml` | Push em branch / tag `BACKEND-*` | Testes + build + deploy do backend |
| `frontend-cicd.yaml` | Push em branch / tag `FRONTEND-*` | Testes + build + deploy do frontend |
| `mobile-cd-trigger.yaml` | Manual / tag `MOBILE-*` | Dispara pipelines de distribuição mobile |
| `mobile-cd-ios.yaml` | Trigger do CD trigger | Build iOS + upload para TestFlight |
| `mobile-cd-android.yaml` | Trigger do CD trigger | Build Android + upload para Google Play |
| `mobile-code-quality.yaml` | Pull Request | Lint e testes do app mobile |
| `cypress-e2e.yaml` | Pull Request / manual | Testes E2E com Cypress |
| `sonarqube-code-quality.yaml` | Pull Request | Análise de qualidade com SonarQube |
| `terraform-cd.yml` | Manual | Deploy de infraestrutura via Terraform |

### Estratégia de Deploy

- **Dev**: trigger manual ou push em branches específicas
- **Produção**: trigger por tag com prefixo (`BACKEND-`, `FRONTEND-`, `MOBILE-`)
- **Code quality**: em todo Pull Request

---

## Deploy Backend

1. GitHub Actions roda testes (Pytest)
2. Build da imagem Docker (multi-stage)
3. Push para Oracle Container Registry
4. Deploy na Oracle Container Instance

**Migrações de banco**: Alembic, executadas automaticamente no startup do container.

**Cronjobs** (executados via Docker):
- `disable_expired_breeding` — desativa estações de monta expiradas
- `sync_animal_reproductions` — sincroniza dados reprodutivos
- `sync_abcz_protocols` — sincroniza protocolos com ABCZ
- `calculate_animal_units` — calcula unidade animal (UA)

---

## Deploy Frontend

1. GitHub Actions roda testes Jest + Cypress E2E
2. Build do React (`craco build`)
3. Build da imagem Docker (Nginx serving static files)
4. Push para Oracle Container Registry
5. Deploy na Oracle Container Instance

---

## Deploy Mobile

### iOS (TestFlight)
1. GitHub Actions com Fastlane
2. Build assinado para TestFlight
3. Upload automático para App Store Connect
4. Disponível para testers via TestFlight

> ⚠️ **Atenção:** Builds no TestFlight expiram após **90 dias**. Há um rebuild trimestral agendado no CI/CD para evitar expiração.

### Android (Google Play)
1. GitHub Actions com Fastlane
2. Build assinado (`.aab`)
3. Upload para Google Play Open Testing
4. Disponível para testers no canal de testes abertos

### Variantes de Build (flavors)
- `development` — Dev interno
- `staging` — Homologação
- `production` — Cliente final
- `totem` — Hardware especializado na fazenda (variante especial)

---

## Banco de Dados

- **MySQL 8.0** no OCI Database System
- **Alta disponibilidade (HA)** habilitada em produção
- **ORM**: SQLModel + SQLAlchemy (Python)
- **Migrações**: Alembic com suporte a múltiplas heads (merge automático)
- **Driver**: `aiomysql` (assíncrono)

**Acesso local para desenvolvimento:**
```
docker compose up guanabara_db
```

---

## Acesso Seguro (Bastion)

Para acessar o banco de produção/staging diretamente:
- Usar **Oracle Bastion Service** (não há acesso SSH direto ao banco)
- Bastion cria um túnel seguro para a subnet privada do banco
- Credenciais e configuração de acesso: consultar documentação interna ou Álan Monteiro

---

## Monitoramento e Qualidade

| Ferramenta | Propósito | URL |
|---|---|---|
| **Sentry** | Rastreamento de erros em runtime | configurado via env var |
| **SonarQube** | Análise estática de código | `sonarqube.cheesecakelabs.com` |
| **GitHub Actions** | Testes automatizados e CI/CD | `github.com/CheesecakeLabs/fazenda-guanabara/actions` |

---

## Desenvolvimento Local

Pré-requisitos: Docker, Make.

```bash
# Subir todos os serviços (frontend + backend + MySQL)
make start-dev

# Apenas backend
make start-dev-backend

# Apenas frontend
make start-dev-frontend
```

Serviços no `docker-compose.yaml`:
- `guanabara_db` — MySQL 8.0 (porta 3306)
- `guanabara_backend` — FastAPI (porta 8000)
- `guanabara_frontend` — React dev server (porta 3000)

**Variáveis de ambiente:** copiar `.env.example` → `.env` e preencher. Campos principais:
- `DATABASE_URL` — string de conexão MySQL
- `SECRET_KEY` — chave JWT
- `SENTRY_DSN` — DSN do Sentry (opcional em dev)
- `ABCZ_ENABLED` — habilita/desabilita integração ABCZ
- `CORS_ORIGINS` — origins permitidas

**Testes:**
```bash
# Backend (Pytest)
cd backend && pytest

# Frontend (Jest)
cd frontend && npm test

# E2E (Cypress)
cd frontend && npm run cypress:open
```
