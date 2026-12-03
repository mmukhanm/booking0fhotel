variable "folder_id" {
  type = string
}

variable "env" {
  type = string
}

variable "network_id" {
  type = string
}

variable "domain" {
  description = "Домен приложения, например api.hotel-booking.example"
  type        = string
}

variable "dns_zone" {
  description = "Публичная DNS-зона (с точкой в конце), например hotel-booking.example."
  type        = string
}
