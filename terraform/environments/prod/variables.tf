variable "project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "europe-west3"
}

variable "domain" {
  type = string
}

variable "dns_zone" {
  type = string
}

variable "github_repository" {
  type    = string
  default = "mmukhanm/booking0fhotel"
}

variable "billing_account" {
  description = "Пустая строка — не создавать бюджет"
  type        = string
  default     = ""
}
