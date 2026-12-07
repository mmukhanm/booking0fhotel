# Hotel Booking — Production-Grade Cloud Infrastructure (Google Cloud)

Тема №11 «Бронирование отелей»: отели/номера, бронирования, отзывы гостей.
AI-сценарий: Cloud Translation API — автоперевод отзывов иностранных туристов.

## Команда и роли

| Роль | Участник | Зона ответственности |
|------|----------|----------------------|
| 1. Cloud Architect & IaC Engineer | mmukhanm | `terraform/` — VPC, подсети, NAT, firewall, IAM, GKE, Cloud SQL, Cloud Storage, dev/prod, FinOps, Budget Alert |
| 2. Backend & Serverless Developer | makhabbat1103-wq | `services/`, схема БД, Cloud Functions, Cloud Translation |
| 3. DevOps & SRE Engineer | altynaimadikhanova | Dockerfile, `k8s/`, `.github/workflows/`, Monitoring, Logging, нагрузочные тесты |

## Структура репозитория

```
terraform/
  modules/        iam, vpc, k8s, db, storage, ingress, budget
  environments/   dev (минимальные ресурсы), prod (отказоустойчивая конфигурация)
docs/             архитектура
finops/           расчет стоимости и Budget Alert
```

## Развертывание инфраструктуры (роль 1)

### 1. Bootstrap (один раз)

```bash
gcloud auth login
gcloud auth application-default login
gcloud config set project <project_id>
gcloud services enable cloudresourcemanager.googleapis.com serviceusage.googleapis.com iam.googleapis.com

# Бакет для Terraform state
gcloud storage buckets create gs://<project_id>-tfstate --location=europe-west3 --uniform-bucket-level-access
gcloud storage buckets update gs://<project_id>-tfstate --versioning
```

### 2. Развертывание окружения

```bash
cd terraform/environments/dev        # или prod
cp terraform.tfvars.example terraform.tfvars   # заполнить project_id, domain, billing_account
terraform init -backend-config="bucket=<project_id>-tfstate"
terraform plan
terraform apply
```

Все ресурсы создаются только через Terraform. dev и prod размещаются в разных проектах.

Для TLS нужен собственный домен: после `apply` укажите у регистратора NS-серверы зоны
`hotel-<env>-zone` из Cloud DNS.

### dev vs prod

| Параметр | dev | prod |
|----------|-----|------|
| GKE | зональный | региональный (HA), 3 зоны |
| Узлы | 1–3 × e2-standard-2, Spot | 3–6 × e2-standard-4 |
| Cloud SQL | HA, 1 vCPU, бэкапы 7 дней | HA + read replica, 2 vCPU, бэкапы 14 дней, deletion protection |
| Бюджет | $50 | $300 |

Бесплатный пробный период Google Cloud имеет квоты на vCPU и SSD, поэтому для защиты
используется dev; prod может потребовать платный аккаунт или увеличения квот.

Подробнее: [docs/architecture.md](docs/architecture.md), [finops/README.md](finops/README.md).
