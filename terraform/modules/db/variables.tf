variable "folder_id" {
  type = string
}

variable "env" {
  type = string
}

variable "network_id" {
  type = string
}

variable "private_subnets" {
  description = "zone => subnet_id; хосты БД размещаются в разных зонах"
  type        = map(string)
}

variable "sg_db_id" {
  type = string
}

variable "hosts_count" {
  description = "Количество хостов (2 = Master + Replica)"
  type        = number
  default     = 2
}

variable "resource_preset" {
  type    = string
  default = "s3-c2-m8"
}

variable "disk_size" {
  type    = number
  default = 20
}

variable "pg_version" {
  type    = string
  default = "16"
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

variable "backup_retain_days" {
  type    = number
  default = 7
}
