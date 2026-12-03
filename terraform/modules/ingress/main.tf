# Точка входа: Application Load Balancer (создается ALB Ingress Controller в K8s)
# использует этот статический IP и TLS-сертификат из Certificate Manager.

resource "yandex_vpc_address" "ingress" {
  name      = "hotel-${var.env}-ingress-ip"
  folder_id = var.folder_id

  external_ipv4_address {
    zone_id = "ru-central1-a"
  }
}

resource "yandex_dns_zone" "public" {
  name      = "hotel-${var.env}-zone"
  folder_id = var.folder_id
  zone      = var.dns_zone
  public    = true
}

resource "yandex_dns_recordset" "api" {
  zone_id = yandex_dns_zone.public.id
  name    = "${var.domain}."
  type    = "A"
  ttl     = 300
  data    = [yandex_vpc_address.ingress.external_ipv4_address[0].address]
}

# Сертификат Let's Encrypt, выпускаемый и продлеваемый Certificate Manager
resource "yandex_cm_certificate" "api" {
  name      = "hotel-${var.env}-tls"
  folder_id = var.folder_id
  domains   = [var.domain]

  managed {
    challenge_type  = "DNS_CNAME"
    challenge_count = 1
  }
}

resource "yandex_dns_recordset" "acme" {
  zone_id = yandex_dns_zone.public.id
  name    = yandex_cm_certificate.api.challenges[0].dns_name
  type    = yandex_cm_certificate.api.challenges[0].dns_type
  data    = [yandex_cm_certificate.api.challenges[0].dns_value]
  ttl     = 60
}
