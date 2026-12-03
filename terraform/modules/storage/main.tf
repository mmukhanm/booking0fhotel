# Ключ, которым Terraform управляет бакетами
resource "yandex_iam_service_account_static_access_key" "tf" {
  service_account_id = var.sa_storage_admin_id
  description        = "Terraform buckets management (${var.env})"
}

# raw-uploads: исходные файлы (фото номеров, отзывы-вложения).
# Доступ закрыт (private ACL), загрузка/скачивание только через Presigned URL.
resource "yandex_storage_bucket" "raw_uploads" {
  bucket     = "hotel-${var.env}-raw-uploads-${var.bucket_suffix}"
  folder_id  = var.folder_id
  access_key = yandex_iam_service_account_static_access_key.tf.access_key
  secret_key = yandex_iam_service_account_static_access_key.tf.secret_key

  anonymous_access_flags {
    read        = false
    list        = false
    config_read = false
  }

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm     = "aws:kms"
        kms_master_key_id = yandex_kms_symmetric_key.storage.id
      }
    }
  }

  # Старые файлы (>30 дней) переезжают в холодное хранилище
  lifecycle_rule {
    id      = "to-cold-after-30d"
    enabled = true
    transition {
      days          = 30
      storage_class = "COLD"
    }
  }

  # Временные файлы удаляются через 7 дней
  lifecycle_rule {
    id      = "delete-tmp-after-7d"
    enabled = true
    filter {
      prefix = "tmp/"
    }
    expiration {
      days = 7
    }
  }
}

# processed-data: результаты обработки (переводы отзывов, отчеты)
resource "yandex_storage_bucket" "processed_data" {
  bucket     = "hotel-${var.env}-processed-data-${var.bucket_suffix}"
  folder_id  = var.folder_id
  access_key = yandex_iam_service_account_static_access_key.tf.access_key
  secret_key = yandex_iam_service_account_static_access_key.tf.secret_key

  anonymous_access_flags {
    read        = false
    list        = false
    config_read = false
  }

  versioning {
    enabled = true
  }

  lifecycle_rule {
    id      = "to-cold-after-30d"
    enabled = true
    transition {
      days          = 30
      storage_class = "COLD"
    }
    noncurrent_version_expiration {
      days = 7
    }
  }
}

resource "yandex_kms_symmetric_key" "storage" {
  name              = "hotel-${var.env}-storage-kms"
  folder_id         = var.folder_id
  default_algorithm = "AES_256"
  rotation_period   = "8760h"
}

# ACL бакетов: только владелец (private). Анонимный доступ запрещен,
# пользователи получают файлы только по Presigned URL.
resource "yandex_storage_bucket_grant" "raw_uploads" {
  bucket     = yandex_storage_bucket.raw_uploads.bucket
  access_key = yandex_iam_service_account_static_access_key.tf.access_key
  secret_key = yandex_iam_service_account_static_access_key.tf.secret_key
  acl        = "private"
}

resource "yandex_storage_bucket_grant" "processed_data" {
  bucket     = yandex_storage_bucket.processed_data.bucket
  access_key = yandex_iam_service_account_static_access_key.tf.access_key
  secret_key = yandex_iam_service_account_static_access_key.tf.secret_key
  acl        = "private"
}
