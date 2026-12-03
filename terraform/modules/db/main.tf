# Managed PostgreSQL: Master + Replica в разных зонах доступности.
# Автоматический failover выполняет сам сервис, бэкапы — ежедневно.

resource "yandex_mdb_postgresql_cluster" "this" {
  name                = "hotel-${var.env}-pg"
  folder_id           = var.folder_id
  environment         = var.env == "prod" ? "PRODUCTION" : "PRESTABLE"
  network_id          = var.network_id
  security_group_ids  = [var.sg_db_id]
  deletion_protection = var.env == "prod"

  config {
    version = var.pg_version

    resources {
      resource_preset_id = var.resource_preset
      disk_type_id       = "network-ssd"
      disk_size          = var.disk_size
    }

    backup_window_start {
      hours   = 1
      minutes = 0
    }
    backup_retain_period_days = var.backup_retain_days

    performance_diagnostics {
      enabled                      = true
      sessions_sampling_interval   = 60
      statements_sampling_interval = 600
    }

    access {
      data_lens     = false
      web_sql       = false
      serverless    = true # доступ из Cloud Functions
      data_transfer = false
    }
  }

  dynamic "host" {
    for_each = slice(keys(var.private_subnets), 0, var.hosts_count)
    content {
      zone             = host.value
      subnet_id        = var.private_subnets[host.value]
      assign_public_ip = false
    }
  }

  maintenance_window {
    type = "WEEKLY"
    day  = "SUN"
    hour = 3
  }
}

resource "yandex_mdb_postgresql_user" "app" {
  cluster_id = yandex_mdb_postgresql_cluster.this.id
  name       = var.db_user
  password   = var.db_password
  conn_limit = 50
}

resource "yandex_mdb_postgresql_database" "app" {
  cluster_id = yandex_mdb_postgresql_cluster.this.id
  name       = var.db_name
  owner      = yandex_mdb_postgresql_user.app.name
  lc_collate = "en_US.UTF-8"
  lc_type    = "en_US.UTF-8"
}
