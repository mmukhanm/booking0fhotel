# Отдельный сервисный аккаунт на каждый компонент (Least Privilege).
# sa-terraform создается один раз вручную (bootstrap), см. README.
# Права на конкретные бакеты и секреты выдаются точечно там, где эти ресурсы создаются.

locals {
  service_accounts = {
    gke-nodes = [
      "roles/logging.logWriter",
      "roles/monitoring.metricWriter",
      "roles/monitoring.viewer",
      "roles/stackdriver.resourceMetadata.writer",
      "roles/artifactregistry.reader",
    ]
    booking   = []                            # приложение booking-service (Workload Identity)
    functions = ["roles/cloudtranslate.user"] # Cloud Function
    scheduler = []                            # Cloud Scheduler вызывает функцию
    ci-cd     = ["roles/artifactregistry.writer", "roles/container.developer"]
  }

  bindings = flatten([
    for sa, roles in local.service_accounts : [
      for role in roles : { sa = sa, role = role }
    ]
  ])
}

resource "google_service_account" "this" {
  for_each     = local.service_accounts
  project      = var.project_id
  account_id   = "sa-${each.key}-${var.env}"
  display_name = "Service account for ${each.key} (${var.env})"
}

resource "google_project_iam_member" "this" {
  for_each = { for b in local.bindings : "${b.sa}-${b.role}" => b }
  project  = var.project_id
  role     = each.value.role
  member   = "serviceAccount:${google_service_account.this[each.value.sa].email}"
}

# booking-service подписывает Signed URL от своего имени (без файлов ключей)
resource "google_service_account_iam_member" "booking_sign" {
  service_account_id = google_service_account.this["booking"].name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "serviceAccount:${google_service_account.this["booking"].email}"
}

# ---------- Вход GitHub Actions без ключей (Workload Identity Federation) ----------
resource "google_iam_workload_identity_pool" "github" {
  project                   = var.project_id
  workload_identity_pool_id = "github-${var.env}"
}

resource "google_iam_workload_identity_pool_provider" "github" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "github-provider"

  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.repository" = "assertion.repository"
  }
  attribute_condition = "assertion.repository == \"${var.github_repository}\""

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account_iam_member" "github_ci" {
  service_account_id = google_service_account.this["ci-cd"].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository/${var.github_repository}"
}
