variable "cloud_id" {
  type = string
}

variable "folder_id" {
  type = string
}

variable "sa_key_file" {
  description = "Путь к авторизованному ключу sa-terraform"
  type        = string
  default     = "key.json"
}

variable "domain" {
  type = string
}

variable "dns_zone" {
  type = string
}
