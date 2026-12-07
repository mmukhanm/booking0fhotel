# Точка входа: внешний Application Load Balancer (создается GKE Gateway)
# использует этот статический IP и TLS-сертификат из Certificate Manager.

resource "google_compute_global_address" "ingress" {
  project = var.project_id
  name    = "hotel-${var.env}-ingress-ip"
}

resource "google_dns_managed_zone" "public" {
  project  = var.project_id
  name     = "hotel-${var.env}-zone"
  dns_name = var.dns_zone
}

resource "google_dns_record_set" "api" {
  project      = var.project_id
  managed_zone = google_dns_managed_zone.public.name
  name         = "${var.domain}."
  type         = "A"
  ttl          = 300
  rrdatas      = [google_compute_global_address.ingress.address]
}

resource "google_certificate_manager_dns_authorization" "api" {
  project = var.project_id
  name    = "hotel-${var.env}-dns-auth"
  domain  = var.domain
}

resource "google_dns_record_set" "cert_validation" {
  project      = var.project_id
  managed_zone = google_dns_managed_zone.public.name
  name         = google_certificate_manager_dns_authorization.api.dns_resource_record[0].name
  type         = google_certificate_manager_dns_authorization.api.dns_resource_record[0].type
  ttl          = 300
  rrdatas      = [google_certificate_manager_dns_authorization.api.dns_resource_record[0].data]
}

# Сертификат выпускается и продлевается Certificate Manager автоматически
resource "google_certificate_manager_certificate" "api" {
  project = var.project_id
  name    = "hotel-${var.env}-tls"

  managed {
    domains            = [var.domain]
    dns_authorizations = [google_certificate_manager_dns_authorization.api.id]
  }
}

resource "google_certificate_manager_certificate_map" "this" {
  project = var.project_id
  name    = "hotel-${var.env}-certmap"
}

resource "google_certificate_manager_certificate_map_entry" "api" {
  project      = var.project_id
  name         = "hotel-${var.env}-api"
  map          = google_certificate_manager_certificate_map.this.name
  certificates = [google_certificate_manager_certificate.api.id]
  hostname     = var.domain
}
