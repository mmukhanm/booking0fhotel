variable "project_id" {
  type = string
}

variable "env" {
  type = string
}

variable "region" {
  type = string
}

variable "public_cidr" {
  type    = string
  default = "10.10.0.0/24"
}

variable "private_cidr" {
  type    = string
  default = "10.20.0.0/22"
}

variable "pods_cidr" {
  type    = string
  default = "10.96.0.0/16"
}

variable "services_cidr" {
  type    = string
  default = "10.112.0.0/20"
}

variable "connector_cidr" {
  description = "Диапазон /28 для Serverless VPC Access (Cloud Function -> БД)"
  type        = string
  default     = "10.30.0.0/28"
}

variable "db_peering_address" {
  description = "Начало диапазона /20 для приватного IP Cloud SQL"
  type        = string
  default     = "10.50.0.0"
}
