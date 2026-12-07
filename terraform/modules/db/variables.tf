variable "project_id" {
  type = string
}

variable "env" {
  type = string
}

variable "region" {
  type = string
}

variable "network_id" {
  type = string
}

variable "tier" {
  type = string
}

variable "disk_size" {
  type    = number
  default = 10
}

variable "read_replica" {
  description = "Дополнительная read-реплика (помимо HA standby)"
  type        = bool
  default     = false
}

variable "db_name" {
  type    = string
  default = "hotel_booking"
}

variable "db_user" {
  type    = string
  default = "hotel_app"
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "backup_retain_count" {
  type    = number
  default = 7
}
