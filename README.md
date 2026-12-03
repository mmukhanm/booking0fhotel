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
