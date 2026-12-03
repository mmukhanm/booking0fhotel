output "ingress_ip" {
  value = yandex_vpc_address.ingress.external_ipv4_address[0].address
}

output "certificate_id" {
  description = "Используется в аннотации ingress.alb.yc.io/... в K8s Ingress"
  value       = yandex_cm_certificate.api.id
}
