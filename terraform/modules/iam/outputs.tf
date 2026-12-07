output "emails" {
  description = "Email сервисных аккаунтов по имени компонента"
  value       = { for k, v in google_service_account.this : k => v.email }
}

output "ids" {
  value = { for k, v in google_service_account.this : k => v.name }
}

output "github_workload_identity_provider" {
  value = google_iam_workload_identity_pool_provider.github.name
}
