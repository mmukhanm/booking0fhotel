# Terraform state хранится удаленно в Object Storage (S3-совместимый backend).
# Бакет tfstate создается один раз вручную (bootstrap), см. README.
# Ключи доступа передаются через переменные окружения AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY.
terraform {
  backend "s3" {
    endpoints = {
      s3 = "https://storage.yandexcloud.net"
    }
    bucket = "hotel-booking-tfstate"
    key    = "prod/terraform.tfstate"
    region = "ru-central1"

    skip_region_validation      = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }
}
