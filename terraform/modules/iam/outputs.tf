output "sa_ids" {
  description = "ID сервисных аккаунтов по имени компонента"
  value       = { for k, v in yandex_iam_service_account.this : k => v.id }
}

output "functions_access_key" {
  value     = yandex_iam_service_account_static_access_key.functions.access_key
  sensitive = true
}

output "functions_secret_key" {
  value     = yandex_iam_service_account_static_access_key.functions.secret_key
  sensitive = true
}
