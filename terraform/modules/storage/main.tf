# Приватные бакеты: публичный доступ запрещен, клиенты работают только по Signed URL.
# uniform_bucket_level_access = false — права управляются через ACL (требование задания).

# raw-uploads: исходные файлы (фото номеров)
resource "google_storage_bucket" "raw_uploads" {
  project                     = var.project_id
  name                        = "${var.project_id}-${var.env}-raw-uploads"
  location                    = var.region
  uniform_bucket_level_access = false
  public_access_prevention    = "enforced"
  force_destroy               = var.env != "prod"

  # Старые файлы (>30 дней) переезжают в холодное хранилище
  lifecycle_rule {
    condition {
      age            = 30
      matches_prefix = ["rooms/"]
    }
    action {
      type          = "SetStorageClass"
      storage_class = "COLDLINE"
    }
  }

  # Временные файлы удаляются через 7 дней
  lifecycle_rule {
    condition {
      age            = 7
      matches_prefix = ["tmp/"]
    }
    action {
      type = "Delete"
    }
  }
}

# processed-data: результаты обработки (переводы отзывов)
resource "google_storage_bucket" "processed_data" {
  project                     = var.project_id
  name                        = "${var.project_id}-${var.env}-processed-data"
  location                    = var.region
  uniform_bucket_level_access = false
  public_access_prevention    = "enforced"
  force_destroy               = var.env != "prod"

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      age        = 30
      with_state = "LIVE"
    }
    action {
      type          = "SetStorageClass"
      storage_class = "COLDLINE"
    }
  }

  lifecycle_rule {
    condition {
      days_since_noncurrent_time = 7
    }
    action {
      type = "Delete"
    }
  }
}

# Права только на нужный бакет
resource "google_storage_bucket_iam_member" "booking_raw" {
  bucket = google_storage_bucket.raw_uploads.name
  role   = "roles/storage.objectUser"
  member = "serviceAccount:${var.booking_sa_email}"
}

resource "google_storage_bucket_iam_member" "functions_processed" {
  bucket = google_storage_bucket.processed_data.name
  role   = "roles/storage.objectCreator"
  member = "serviceAccount:${var.functions_sa_email}"
}
