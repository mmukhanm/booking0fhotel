#!/usr/bin/env bash
# Создание Budget Alert через Billing API Yandex Cloud.
# Terraform-провайдер не поддерживает бюджеты, поэтому используется REST API.
# Требуется роль billing.accounts.editor на платежном аккаунте.
#
# Использование:
#   BILLING_ACCOUNT_ID=... CLOUD_ID=... AMOUNT=3000 NOTIFY_USER_ID=... ./create_budget_alert.sh
set -euo pipefail

: "${BILLING_ACCOUNT_ID:?set BILLING_ACCOUNT_ID}"
: "${CLOUD_ID:?set CLOUD_ID}"
: "${NOTIFY_USER_ID:?set NOTIFY_USER_ID (account id того, кто получает уведомления)}"
AMOUNT="${AMOUNT:-3000}"
END_DATE="${END_DATE:-$(date -d '+3 months' +%Y-%m-%d)}"

IAM_TOKEN="$(yc iam create-token)"

curl -sS -X POST "https://billing.api.cloud.yandex.net/billing/v1/budgets" \
  -H "Authorization: Bearer ${IAM_TOKEN}" \
  -H "Content-Type: application/json" \
  -d @- <<JSON
{
  "billingAccountId": "${BILLING_ACCOUNT_ID}",
  "name": "hotel-booking-budget",
  "costBudgetSpec": {
    "amount": "${AMOUNT}",
    "notificationUserAccountIds": ["${NOTIFY_USER_ID}"],
    "thresholdRules": [
      { "type": "PERCENT", "amount": "50" },
      { "type": "PERCENT", "amount": "80" },
      { "type": "PERCENT", "amount": "100" }
    ],
    "filter": { "cloudFoldersFilters": [ { "cloudId": "${CLOUD_ID}" } ] },
    "resetPeriod": "MONTHLY",
    "endDate": "${END_DATE}"
  }
}
JSON
echo
echo "Budget Alert создан: ${AMOUNT} ₽/мес, уведомления на 50/80/100%"
