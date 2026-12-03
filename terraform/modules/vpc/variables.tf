variable "folder_id" {
  type = string
}

variable "env" {
  type = string
}

variable "zones" {
  description = "Зоны доступности"
  type        = list(string)
  default     = ["ru-central1-a", "ru-central1-b", "ru-central1-d"]
}

variable "public_cidrs" {
  description = "CIDR публичных подсетей (по одной на зону)"
  type        = list(string)
  default     = ["10.10.0.0/24", "10.11.0.0/24", "10.12.0.0/24"]
}

variable "private_cidrs" {
  description = "CIDR приватных подсетей (по одной на зону)"
  type        = list(string)
  default     = ["10.20.0.0/24", "10.21.0.0/24", "10.22.0.0/24"]
}

variable "k8s_pod_cidr" {
  type    = string
  default = "10.96.0.0/16"
}

variable "k8s_service_cidr" {
  type    = string
  default = "10.112.0.0/16"
}
