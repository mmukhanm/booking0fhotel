output "instance_name" {
  value = google_sql_database_instance.primary.name
}

output "private_ip" {
  description = "Адрес сохраняется после failover"
  value       = google_sql_database_instance.primary.private_ip_address
}

output "replica_ip" {
  value = var.read_replica ? google_sql_database_instance.replica[0].private_ip_address : null
}

output "db_name" {
  value = google_sql_database.app.name
}

output "db_user" {
  value = google_sql_user.app.name
}
