output "network_id" {
  value = yandex_vpc_network.this.id
}

output "public_subnet_ids" {
  value = yandex_vpc_subnet.public[*].id
}

output "private_subnet_ids" {
  value = yandex_vpc_subnet.private[*].id
}

output "private_subnets" {
  description = "Пары zone => subnet_id для приватных подсетей"
  value       = { for s in yandex_vpc_subnet.private : s.zone => s.id }
}

output "public_subnets" {
  value = { for s in yandex_vpc_subnet.public : s.zone => s.id }
}

output "sg_alb_id" {
  value = yandex_vpc_security_group.alb.id
}

output "sg_k8s_cluster_id" {
  value = yandex_vpc_security_group.k8s_cluster.id
}

output "sg_k8s_nodes_id" {
  value = yandex_vpc_security_group.k8s_nodes.id
}

output "sg_db_id" {
  value = yandex_vpc_security_group.db.id
}
