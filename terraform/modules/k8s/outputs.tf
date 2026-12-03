output "cluster_id" {
  value = yandex_kubernetes_cluster.this.id
}

output "cluster_endpoint" {
  value = yandex_kubernetes_cluster.this.master[0].external_v4_endpoint
}

output "registry_id" {
  value = yandex_container_registry.this.id
}
