variable "folder_id" {
  type = string
}

variable "env" {
  type = string
}

variable "bucket_suffix" {
  description = "Уникальный суффикс (имена бакетов глобальны)"
  type        = string
}

variable "sa_storage_admin_id" {
  description = "SA, от имени которого Terraform управляет бакетами"
  type        = string
}
