# Terraform state хранится удаленно в Cloud Storage (с блокировкой состояния).
# Имя бакета передается при init:  terraform init -backend-config="bucket=<project_id>-tfstate"
terraform {
  backend "gcs" {
    prefix = "prod"
  }
}
