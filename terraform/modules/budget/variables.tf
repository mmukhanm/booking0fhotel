variable "billing_account" {
  description = "ID платежного аккаунта вида XXXXXX-XXXXXX-XXXXXX"
  type        = string
}

variable "project_number" {
  type = string
}

variable "env" {
  type = string
}

variable "amount" {
  description = "Месячный бюджет"
  type        = number
}

variable "currency" {
  description = "Должна совпадать с валютой платежного аккаунта"
  type        = string
  default     = "USD"
}
