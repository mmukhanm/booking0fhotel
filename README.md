# Hotel Booking — Production-Grade Cloud Infrastructure (Yandex Cloud)

Тема №11 «Бронирование отелей»: отели/номера, бронирования, отзывы гостей.
AI-сценарий: Yandex Translate API — автоперевод отзывов иностранных туристов.

## Команда и роли

| Роль | Участник | Зона ответственности |
|------|----------|----------------------|
| 1. Cloud Architect & IaC Engineer | mmukhanm | `terraform/` — VPC, подсети, NAT, Security Groups, IAM, Managed K8s, PostgreSQL, Object Storage, dev/prod, FinOps, Budget Alert |
| 2. Backend & Serverless Developer | makhabbat1103-wq | `services/`, схема БД, Cloud Functions, Translate API |
| 3. DevOps & SRE Engineer | altynaimadikhanova | Dockerfile, `k8s/`, `.github/workflows/`, Monitoring, Logging, нагрузочные тесты |

## Структура репозитория

```
terraform/
  modules/        iam, vpc, k8s, db, storage
  environments/   dev (минимальные ресурсы), prod (отказоустойчивая конфигурация)
docs/             архитектура, FinOps-расчет
```
finops/           расчет стоимости и Budget Alert
```

## Развертывание инфраструктуры (роль 1)

### 1. Bootstrap (один раз)

```bash
# Сервисный аккаунт для Terraform
yc iam service-account create --name sa-terraform
yc resource-manager folder add-access-binding <folder_id> --role admin \
  --subject serviceAccount:<sa_terraform_id>
yc iam key create --service-account-name sa-terraform --output key.json

# Бакет для Terraform state
yc storage bucket create --name hotel-booking-tfstate
yc iam access-key create --service-account-name sa-terraform   # -> AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY
```

### 2. Развертывание окружения

```bash
cd terraform/environments/dev        # или prod
cp terraform.tfvars.example terraform.tfvars   # заполнить cloud_id, folder_id, domain
export AWS_ACCESS_KEY_ID=... AWS_SECRET_ACCESS_KEY=...
terraform init
terraform plan
terraform apply
```

Все ресурсы создаются только через Terraform — ручные изменения в консоли не допускаются.
dev и prod рекомендуется размещать в разных каталогах (folder) Yandex Cloud.

### dev vs prod

| Параметр | dev | prod |
|----------|-----|------|
| K8s master | зональный | региональный (HA) |
| Узлы | 1–3, автомасштабирование, прерываемые, 50% vCPU | 3 узла в 3 зонах, 4 vCPU / 8 GB |
| PostgreSQL | 2 × s3-c2-m8, 20 GB, бэкапы 7 дней | 2 × s3-c4-m16, 50 GB, бэкапы 14 дней, deletion protection |

Подробнее: [docs/architecture.md](docs/architecture.md), [finops/README.md](finops/README.md).
