variable "project_id" {
  description = "ID проекта Google Cloud"
  type        = string
}

variable "env" {
  description = "Окружение (dev/prod)"
  type        = string
}

variable "github_repository" {
  description = "Репозиторий owner/name, которому разрешен деплой из GitHub Actions"
  type        = string
}
