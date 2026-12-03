output "raw_uploads_bucket" {
  value = yandex_storage_bucket.raw_uploads.bucket
}

output "processed_data_bucket" {
  value = yandex_storage_bucket.processed_data.bucket
}
