output "ingress_ip" {
  value = google_compute_global_address.ingress.address
}

output "ingress_ip_name" {
  value = google_compute_global_address.ingress.name
}

output "certificate_map_name" {
  value = google_certificate_manager_certificate_map.this.name
}
