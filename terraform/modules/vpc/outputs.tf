output "network_id" {
  value = google_compute_network.this.id
}

output "network_name" {
  value = google_compute_network.this.name
}

output "private_subnet_id" {
  value = google_compute_subnetwork.private.id
}

output "public_subnet_id" {
  value = google_compute_subnetwork.public.id
}

output "vpc_connector_id" {
  value = google_vpc_access_connector.this.id
}

# Cloud SQL можно создавать только после установки peering
output "db_peering_id" {
  value = google_service_networking_connection.db.id
}

output "node_tag" {
  value = local.node_tag
}
