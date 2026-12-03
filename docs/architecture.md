# Архитектура и сетевая политика

```
                        Internet
                           │ 443 (TLS, Certificate Manager)
                  ┌────────▼────────┐
                  │  Application LB │  sg-alb: in 80/443 only
                  └────────┬────────┘
 VPC hotel-<env>-vpc       │ NodePort 30000-32767
 ┌─────────────────────────┼──────────────────────────────────────┐
 │ public-subnet a/b/d     │      (только ALB и NAT)              │
 │                         │                                      │
 │ private-subnet a/b/d    ▼                                      │
 │  ┌──────────────── Managed Kubernetes (sg-k8s-nodes) ───────┐  │
 │  │ auth-service   booking-service   review-service  (HPA)   │  │
 │  └───────────────────────────┬──────────────────────────────┘  │
 │                              │ 6432 (только из K8s/Functions)  │
 │  ┌───────────────────────────▼──────────┐   ┌───────────────┐  │
 │  │ PostgreSQL Master (a) ⇄ Replica (b)  │◄──│Cloud Function │  │
 │  └──────────────────────────────────────┘   │ translate     │  │
 │          узлы без публичных IP ──► NAT Gateway ─► Internet     │
 └────────────────────────────────────────────────────────────────┘
   Object Storage: raw-uploads, processed-data (private, presigned URLs)
   Translate API ◄── Cloud Function (cron)
```

## Подсети

| Подсеть | Зона | CIDR | Назначение |
|---------|------|------|------------|
| public-a / b / d | ru-central1-a/b/d | 10.10-12.0.0/24 | ALB |
| private-a / b / d | ru-central1-a/b/d | 10.20-22.0.0/24 | K8s узлы, PostgreSQL, Cloud Functions; выход через NAT |
| pods / services | — | 10.96.0.0/16, 10.112.0.0/16 | внутренние сети K8s |

## Security Groups (обоснование)

| SG | Входящий трафик | Почему |
|----|-----------------|--------|
| sg-alb | 80/443 из интернета | единственная публичная точка входа |
| sg-k8s-master | 443/6443 (kubectl, CI/CD), весь трафик от узлов | управление кластером |
| sg-k8s-nodes | NodePort только от sg-alb, от мастера, между узлами, health-check YC | узлы недоступны из интернета напрямую |
| sg-db | 6432 только от sg-k8s-nodes и приватных подсетей | БД изолирована, доступна только приложениям |

## Сервисные аккаунты (Least Privilege)

| SA | Роли | Кто использует |
|----|------|----------------|
| sa-terraform (bootstrap) | admin на каталог | terraform apply |
| sa-k8s-cluster | k8s.clusters.agent, vpc.publicAdmin, load-balancer.admin | мастер K8s |
| sa-k8s-nodes | container-registry.images.puller, logging.writer, monitoring.editor | узлы K8s |
| sa-functions | ai.translate.user, storage.uploader/viewer, kms, logging.writer, lockbox.payloadViewer | Cloud Functions |
| sa-ci-cd | container-registry.images.pusher, k8s.cluster-api.editor | GitHub Actions |
| sa-alb | alb.editor, vpc.publicAdmin, certificate downloader | ALB Ingress Controller |
| sa-storage | storage.admin, kms | Terraform (бакеты) |

## Отказоустойчивость
- PostgreSQL: 2 хоста в разных зонах, автоматический failover; приложения подключаются к
  `c-<cluster_id>.rw.mdb.yandexcloud.net`, который всегда указывает на текущий мастер.
- K8s: prod — региональный мастер (3 зоны) и узлы в 3 зонах; удаленный под пересоздается Deployment'ом.
- Бэкапы БД — ежедневно, хранение 7 (dev) / 14 (prod) дней.
