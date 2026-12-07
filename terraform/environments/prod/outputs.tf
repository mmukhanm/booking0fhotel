output "gke_cluster_name" {
  value = module.k8s.cluster_name
}

output "gke_cluster_location" {
  value = module.k8s.cluster_location
}

output "registry_url" {
  value = module.k8s.registry_url
}

output "db_instance_name" {
  value = module.db.instance_name
}

output "db_private_ip" {
  value = module.db.private_ip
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

output "ingress_ip_name" {
  value = module.ingress.ingress_ip_name
}

output "certificate_map_name" {
  value = module.ingress.certificate_map_name
}

output "service_account_emails" {
  value = module.iam.emails
}

output "github_workload_identity_provider" {
  value = module.iam.github_workload_identity_provider
}
