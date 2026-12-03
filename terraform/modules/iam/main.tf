# Отдельные сервисные аккаунты на каждый компонент (Least Privilege).
# sa-terraform создается вручную один раз (bootstrap) — им выполняется terraform apply.

locals {
  service_accounts = {
    k8s-cluster = ["k8s.clusters.agent", "vpc.publicAdmin", "load-balancer.admin", "certificate-manager.certificates.downloader"]
    k8s-nodes   = ["container-registry.images.puller", "logging.writer", "monitoring.editor"]
    functions   = ["ai.translate.user", "storage.uploader", "storage.viewer", "kms.keys.encrypterDecrypter", "logging.writer", "lockbox.payloadViewer", "serverless.functions.invoker"]
    storage     = ["storage.admin", "kms.keys.encrypterDecrypter"]
    ci-cd       = ["container-registry.images.pusher", "k8s.cluster-api.editor"]
    alb         = ["alb.editor", "vpc.publicAdmin", "certificate-manager.certificates.downloader", "compute.viewer"]
  }

  bindings = flatten([
    for sa, roles in local.service_accounts : [
      for role in roles : { sa = sa, role = role }
    ]
  ])
}

resource "yandex_iam_service_account" "this" {
  for_each    = local.service_accounts
  name        = "sa-${each.key}-${var.env}"
  folder_id   = var.folder_id
  description = "Service account for ${each.key} (${var.env})"
}

resource "yandex_resourcemanager_folder_iam_member" "this" {
  for_each  = { for b in local.bindings : "${b.sa}-${b.role}" => b }
  folder_id = var.folder_id
  role      = each.value.role
  member    = "serviceAccount:${yandex_iam_service_account.this[each.value.sa].id}"
}

# Статический ключ для доступа функции к Object Storage
resource "yandex_iam_service_account_static_access_key" "functions" {
  service_account_id = yandex_iam_service_account.this["functions"].id
  description        = "Object Storage access for Cloud Functions"
}
