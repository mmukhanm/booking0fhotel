locals {
  env = "prod"
}

resource "random_password" "db" {
  length  = 24
  special = false
}

resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

module "iam" {
  source    = "../../modules/iam"
  folder_id = var.folder_id
  env       = local.env
}

module "vpc" {
  source    = "../../modules/vpc"
  folder_id = var.folder_id
  env       = local.env
}

module "k8s" {
  source             = "../../modules/k8s"
  folder_id          = var.folder_id
  env                = local.env
  network_id         = module.vpc.network_id
  private_subnets    = module.vpc.private_subnets
  regional           = true
  nodes_multi_zone   = true
  sa_cluster_id      = module.iam.sa_ids["k8s-cluster"]
  sa_nodes_id        = module.iam.sa_ids["k8s-nodes"]
  sg_cluster_id      = module.vpc.sg_k8s_cluster_id
  sg_nodes_id        = module.vpc.sg_k8s_nodes_id
  node_cores         = 4
  node_memory        = 8
  node_core_fraction = 100
  node_min           = 3
  node_max           = 6
  preemptible        = false

  depends_on = [module.iam]
}

module "db" {
  source             = "../../modules/db"
  folder_id          = var.folder_id
  env                = local.env
  network_id         = module.vpc.network_id
  private_subnets    = module.vpc.private_subnets
  sg_db_id           = module.vpc.sg_db_id
  hosts_count        = 2
  resource_preset    = "s3-c4-m16"
  disk_size          = 50
  backup_retain_days = 14
  db_password        = random_password.db.result
}

module "storage" {
  source              = "../../modules/storage"
  folder_id           = var.folder_id
  env                 = local.env
  bucket_suffix       = random_string.suffix.result
  sa_storage_admin_id = module.iam.sa_ids["storage"]

  depends_on = [module.iam]
}

module "ingress" {
  source     = "../../modules/ingress"
  folder_id  = var.folder_id
  env        = local.env
  network_id = module.vpc.network_id
  domain     = var.domain
  dns_zone   = var.dns_zone
}

# Пароль БД и ключи доступа к Object Storage хранятся в Lockbox,
# откуда их получают Cloud Functions и K8s (через External Secrets / CI).
resource "yandex_lockbox_secret" "app" {
  name      = "hotel-${local.env}-app-secrets"
  folder_id = var.folder_id
}

resource "yandex_lockbox_secret_version" "app" {
  secret_id = yandex_lockbox_secret.app.id

  entries {
    key        = "DB_PASSWORD"
    text_value = random_password.db.result
  }
  entries {
    key        = "S3_ACCESS_KEY"
    text_value = module.iam.functions_access_key
  }
  entries {
    key        = "S3_SECRET_KEY"
    text_value = module.iam.functions_secret_key
  }
}
