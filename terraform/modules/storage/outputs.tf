output "raw_uploads_bucket" {
  value = google_storage_bucket.raw_uploads.name
}

output "processed_data_bucket" {
  value = google_storage_bucket.processed_data.name
}
