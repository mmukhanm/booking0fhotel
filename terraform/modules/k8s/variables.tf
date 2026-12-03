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
  description = "zone => subnet_id приватных подсетей"
  type        = map(string)
}

variable "regional" {
  description = "Региональный (HA, 3 мастера) или зональный мастер"
  type        = bool
  default     = false
}

variable "k8s_version" {
  type    = string
  default = "1.30"
}

variable "sa_cluster_id" {
  type = string
}

variable "sa_nodes_id" {
  type = string
}

variable "sg_cluster_id" {
  type = string
}

variable "sg_nodes_id" {
  type = string
}

variable "node_cores" {
  type    = number
  default = 2
}

variable "node_memory" {
  type    = number
  default = 4
}

variable "node_core_fraction" {
  type    = number
  default = 100
}

variable "node_min" {
  type    = number
  default = 1
}

variable "node_max" {
  type    = number
  default = 3
}

variable "preemptible" {
  description = "Прерываемые ВМ (дешевле, для dev)"
  type        = bool
  default     = false
}

variable "pod_cidr" {
  type    = string
  default = "10.96.0.0/16"
}

variable "service_cidr" {
  type    = string
  default = "10.112.0.0/16"
}

variable "nodes_multi_zone" {
  description = "true — фиксированная группа узлов в 3 зонах (prod), false — автомасштабирование в одной зоне (dev)"
  type        = bool
  default     = false
}
