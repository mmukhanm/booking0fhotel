# Строгие Security Groups:
#  - ALB: снаружи только 80/443
#  - K8s nodes: трафик только от ALB, мастера и внутри кластера
#  - DB: только из приватных подсетей (K8s и Cloud Functions)

# Диапазоны IP для health-check Yandex Load Balancer
locals {
  yc_healthcheck_cidrs = ["198.18.235.0/24", "198.18.248.0/24"]
}

resource "yandex_vpc_security_group" "alb" {
  name       = "hotel-${var.env}-sg-alb"
  folder_id  = var.folder_id
  network_id = yandex_vpc_network.this.id

  ingress {
    description    = "HTTP from internet"
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description    = "HTTPS from internet"
    protocol       = "TCP"
    port           = 443
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description    = "ALB health checks"
    protocol       = "TCP"
    port           = 30080
    v4_cidr_blocks = local.yc_healthcheck_cidrs
  }
  egress {
    description    = "To K8s nodes only"
    protocol       = "TCP"
    from_port      = 30000
    to_port        = 32767
    v4_cidr_blocks = var.private_cidrs
  }
}

resource "yandex_vpc_security_group" "k8s_cluster" {
  name       = "hotel-${var.env}-sg-k8s-master"
  folder_id  = var.folder_id
  network_id = yandex_vpc_network.this.id

  ingress {
    description    = "Kubernetes API (kubectl, CI/CD)"
    protocol       = "TCP"
    port           = 443
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description    = "Kubernetes API alt port"
    protocol       = "TCP"
    port           = 6443
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description    = "From nodes"
    protocol       = "ANY"
    v4_cidr_blocks = var.private_cidrs
  }
  egress {
    description    = "To nodes"
    protocol       = "ANY"
    v4_cidr_blocks = var.private_cidrs
  }
}

resource "yandex_vpc_security_group" "k8s_nodes" {
  name       = "hotel-${var.env}-sg-k8s-nodes"
  folder_id  = var.folder_id
  network_id = yandex_vpc_network.this.id

  ingress {
    description       = "NodePorts from ALB only"
    protocol          = "TCP"
    from_port         = 30000
    to_port           = 32767
    security_group_id = yandex_vpc_security_group.alb.id
  }
  ingress {
    description       = "From K8s master"
    protocol          = "ANY"
    security_group_id = yandex_vpc_security_group.k8s_cluster.id
  }
  ingress {
    description       = "Node-to-node"
    protocol          = "ANY"
    predefined_target = "self_security_group"
  }
  ingress {
    description    = "Pod and service networks"
    protocol       = "ANY"
    v4_cidr_blocks = [var.k8s_pod_cidr, var.k8s_service_cidr]
  }
  ingress {
    description    = "Load balancer health checks"
    protocol       = "TCP"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = local.yc_healthcheck_cidrs
  }
  egress {
    description    = "Outbound via NAT (registry, APIs)"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "db" {
  name       = "hotel-${var.env}-sg-db"
  folder_id  = var.folder_id
  network_id = yandex_vpc_network.this.id

  ingress {
    description       = "PostgreSQL from K8s nodes"
    protocol          = "TCP"
    port              = 6432
    security_group_id = yandex_vpc_security_group.k8s_nodes.id
  }
  ingress {
    description    = "PostgreSQL from private subnets (Cloud Functions)"
    protocol       = "TCP"
    port           = 6432
    v4_cidr_blocks = var.private_cidrs
  }
  ingress {
    description    = "PostgreSQL 5432 from private subnets"
    protocol       = "TCP"
    port           = 5432
    v4_cidr_blocks = var.private_cidrs
  }
  egress {
    description    = "Replication inside the cluster"
    protocol       = "ANY"
    v4_cidr_blocks = var.private_cidrs
  }
}
