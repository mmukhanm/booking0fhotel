# Cloud SQL for PostgreSQL в режиме REGIONAL: primary и standby в разных зонах,
# автоматический failover без смены IP-адреса. Только приватный IP.

resource "random_id" "suffix" {
  byte_length = 2
}

resource "google_sql_database_instance" "primary" {
  project             = var.project_id
  name                = "hotel-${var.env}-pg-${random_id.suffix.hex}"
  region              = var.region
  database_version    = "POSTGRES_16"
  deletion_protection = var.env == "prod"

  settings {
    edition           = "ENTERPRISE"
    tier              = var.tier
    availability_type = "REGIONAL"
    disk_type         = "PD_SSD"
    disk_size         = var.disk_size
    disk_autoresize   = true

    ip_configuration {
      ipv4_enabled    = false
      private_network = var.network_id
      ssl_mode        = "ENCRYPTED_ONLY"
    }

    backup_configuration {
      enabled                        = true
      start_time                     = "01:00"
      point_in_time_recovery_enabled = true
      backup_retention_settings {
        retained_backups = var.backup_retain_count
      }
    }

    maintenance_window {
      day  = 7
      hour = 3
    }

    insights_config {
      query_insights_enabled = true
    }
  }
}

resource "google_sql_database_instance" "replica" {
  count                = var.read_replica ? 1 : 0
  project              = var.project_id
  name                 = "${google_sql_database_instance.primary.name}-replica"
  region               = var.region
  database_version     = "POSTGRES_16"
  master_instance_name = google_sql_database_instance.primary.name
  deletion_protection  = false

  settings {
    edition = "ENTERPRISE"
    tier    = var.tier

    ip_configuration {
      ipv4_enabled    = false
      private_network = var.network_id
      ssl_mode        = "ENCRYPTED_ONLY"
    }
  }
}

resource "google_sql_database" "app" {
  project  = var.project_id
  name     = var.db_name
  instance = google_sql_database_instance.primary.name
}

resource "google_sql_user" "app" {
  project  = var.project_id
  name     = var.db_user
  instance = google_sql_database_instance.primary.name
  password = var.db_password
}
