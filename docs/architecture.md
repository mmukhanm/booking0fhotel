# Архитектура и сетевая политика (Google Cloud)

```
                         Internet
                            │ 443 (TLS: Certificate Manager)
                 ┌──────────▼───────────┐
                 │ External App. LB     │  (GKE Gateway, статический IP)
                 └──────────┬───────────┘
 VPC hotel-<env>-vpc        │ 8080, только с диапазонов балансировщика Google
 ┌──────────────────────────┼─────────────────────────────────────────┐
 │ public-subnet 10.10.0.0/24   (зарезервирована под публичные ресурсы)│
 │                          │                                         │
 │ private-subnet 10.20.0.0/22                                        │
 │  ┌────────────────────── GKE, узлы без публичных IP ────────────┐  │
 │  │ auth-service    booking-service    review-service   (HPA)   │  │
 │  └───────────────┬──────────────────────────────────────────────┘  │
 │                  │ 5432 (только узлы GKE и VPC-коннектор)          │
 │  Cloud SQL PostgreSQL: primary ⇄ standby (разные зоны), private IP │
 │                  ▲                                                 │
 │       VPC connector ◄── Cloud Function ◄── Cloud Scheduler (cron)  │
 │                                 │                                  │
 │       Cloud NAT ──► Internet    └──► Cloud Translation API         │
 └────────────────────────────────────────────────────────────────────┘
   Cloud Storage: raw-uploads, processed-data (приватные, Signed URL)
```

## Подсети

| Подсеть | CIDR | Назначение |
|---------|------|------------|
| public-subnet | 10.10.0.0/24 | публичные ресурсы |
| private-subnet | 10.20.0.0/22 | узлы GKE; выход через Cloud NAT |
| pods / services | 10.96.0.0/16, 10.112.0.0/20 | внутренние сети K8s |
| VPC connector | 10.30.0.0/28 | доступ Cloud Function в VPC |
| Cloud SQL | 10.50.0.0/20 | Private Service Access |

Подсети в Google Cloud региональные и охватывают все зоны региона, поэтому распределение
по зонам доступности задается на уровне узлов GKE (`node_zones`) и Cloud SQL (`REGIONAL`).

## Firewall (аналог Security Groups)

| Правило | Что разрешает | Почему |
|---------|----------------|--------|
| deny-all-ingress | запрет всего входящего (низкий приоритет) | по умолчанию закрыто |
| allow-lb-health | 8080 к узлам только с 130.211.0.0/22 и 35.191.0.0/16 | только балансировщик |
| allow-internal | трафик узлов и подов между собой | работа кластера |
| allow-db / deny-db | 5432 к БД только от узлов GKE и коннектора | изоляция БД |

Снаружи доступен только балансировщик на 443.

## Сервисные аккаунты (Least Privilege)

| SA | Права | Кто использует |
|----|-------|----------------|
| sa-terraform (bootstrap) | администрирование проекта | terraform apply |
| sa-gke-nodes | логи, метрики, чтение Artifact Registry | узлы GKE |
| sa-booking | objectUser только на raw-uploads, подпись Signed URL | под booking-service |
| sa-functions | Cloud Translation, секрет пароля БД, запись в processed-data | Cloud Function |
| sa-scheduler | вызов только функции перевода | Cloud Scheduler |
| sa-ci-cd | запись образов, деплой в GKE, чтение двух секретов | GitHub Actions (без ключей) |

## Отказоустойчивость
- Cloud SQL `REGIONAL`: standby в другой зоне, автоматический failover, IP не меняется.
- prod: региональный control plane и узлы в 3 зонах; удаленный под пересоздается Deployment'ом.
- Ежедневные бэкапы и point-in-time recovery.
