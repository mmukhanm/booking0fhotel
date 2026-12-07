variable "project_id" {
  type = string
}

variable "env" {
  type = string
}

variable "region" {
  type = string
}

variable "node_zones" {
  description = "Зоны, в которых размещаются узлы"
  type        = list(string)
}

variable "network_id" {
  type = string
}

variable "private_subnet_id" {
  type = string
}

variable "node_sa_email" {
  type = string
}

variable "node_tag" {
  type = string
}

variable "regional" {
  description = "true — региональный control plane (HA), false — зональный"
  type        = bool
}

variable "machine_type" {
  type = string
}

variable "node_min" {
  description = "Минимум узлов в каждой зоне"
  type        = number
}

variable "node_max" {
  description = "Максимум узлов в каждой зоне"
  type        = number
}

variable "spot" {
  description = "Spot ВМ (дешевле, для dev)"
  type        = bool
  default     = false
}

variable "master_cidr" {
  type    = string
  default = "172.16.0.0/28"
}
