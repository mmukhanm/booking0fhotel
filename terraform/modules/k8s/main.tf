resource "yandex_kms_symmetric_key" "k8s" {
  name              = "hotel-${var.env}-k8s-kms"
  folder_id         = var.folder_id
  default_algorithm = "AES_256"
  rotation_period   = "8760h"
}

resource "yandex_kubernetes_cluster" "this" {
  name                     = "hotel-${var.env}-k8s"
  folder_id                = var.folder_id
  network_id               = var.network_id
  service_account_id       = var.sa_cluster_id
  node_service_account_id  = var.sa_nodes_id
  cluster_ipv4_range       = var.pod_cidr
  service_ipv4_range       = var.service_cidr
  release_channel          = "STABLE"
  network_policy_provider  = "CALICO"

  master {
    version            = var.k8s_version
    public_ip          = true # только API для kubectl/CI; узлы остаются приватными
    security_group_ids = [var.sg_cluster_id]

    dynamic "zonal" {
      for_each = var.regional ? [] : [1]
      content {
        zone      = keys(var.private_subnets)[0]
        subnet_id = values(var.private_subnets)[0]
      }
    }

    dynamic "regional" {
      for_each = var.regional ? [1] : []
      content {
        region = "ru-central1"
        dynamic "location" {
          for_each = var.private_subnets
          content {
            zone      = location.key
            subnet_id = location.value
          }
        }
      }
    }

    maintenance_policy {
      auto_upgrade = true
      maintenance_window {
        start_time = "02:00"
        duration   = "3h"
      }
    }

    master_logging {
      enabled                    = true
      folder_id                  = var.folder_id
      kube_apiserver_enabled     = true
      cluster_autoscaler_enabled = true
      events_enabled             = true
      audit_enabled              = true
    }
  }

  kms_provider {
    key_id = yandex_kms_symmetric_key.k8s.id
  }
}

locals {
  # Автомасштабируемая группа в YC может жить только в одной зоне,
  # поэтому prod использует фиксированную группу на 3 зоны (HA),
  # а dev — автомасштабирование в одной зоне.
  node_zones = var.nodes_multi_zone ? var.private_subnets : { (keys(var.private_subnets)[0]) = values(var.private_subnets)[0] }
}

# Группа узлов в приватных подсетях БЕЗ публичных IP (выход через NAT)
resource "yandex_kubernetes_node_group" "this" {
  cluster_id = yandex_kubernetes_cluster.this.id
  name       = "hotel-${var.env}-nodes"
  version    = var.k8s_version

  instance_template {
    platform_id = "standard-v3"

    resources {
      cores         = var.node_cores
      memory        = var.node_memory
      core_fraction = var.node_core_fraction
    }

    boot_disk {
      type = "network-ssd"
      size = 64
    }

    scheduling_policy {
      preemptible = var.preemptible
    }

    network_interface {
      subnet_ids         = values(local.node_zones)
      nat                = false
      security_group_ids = [var.sg_nodes_id]
    }

    container_runtime {
      type = "containerd"
    }
  }

  scale_policy {
    dynamic "auto_scale" {
      for_each = var.nodes_multi_zone ? [] : [1]
      content {
        min     = var.node_min
        max     = var.node_max
        initial = var.node_min
      }
    }
    dynamic "fixed_scale" {
      for_each = var.nodes_multi_zone ? [1] : []
      content {
        size = var.node_min
      }
    }
  }

  allocation_policy {
    dynamic "location" {
      for_each = local.node_zones
      content {
        zone = location.key
      }
    }
  }

  maintenance_policy {
    auto_upgrade = true
    auto_repair  = true
  }
}

resource "yandex_container_registry" "this" {
  name      = "hotel-${var.env}-registry"
  folder_id = var.folder_id
}
