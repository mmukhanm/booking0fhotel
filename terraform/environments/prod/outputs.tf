output "k8s_cluster_id" {
  value = module.k8s.cluster_id
}

output "k8s_endpoint" {
  value = module.k8s.cluster_endpoint
}

output "registry_id" {
  value = module.k8s.registry_id
}

output "db_master_fqdn" {
  value = module.db.master_fqdn
}

output "db_replica_fqdn" {
  value = module.db.replica_fqdn
}

output "raw_uploads_bucket" {
  value = module.storage.raw_uploads_bucket
}

output "processed_data_bucket" {
  value = module.storage.processed_data_bucket
}

output "ingress_ip" {
  value = module.ingress.ingress_ip
}

output "certificate_id" {
  value = module.ingress.certificate_id
}

output "lockbox_secret_id" {
  value = yandex_lockbox_secret.app.id
}

output "service_account_ids" {
  value = module.iam.sa_ids
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}
