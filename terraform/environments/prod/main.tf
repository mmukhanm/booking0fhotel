locals {
  env = "prod"

  apis = [
    "artifactregistry.googleapis.com",
    "billingbudgets.googleapis.com",
    "certificatemanager.googleapis.com",
    "cloudbuild.googleapis.com",
    "cloudfunctions.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "cloudscheduler.googleapis.com",
    "compute.googleapis.com",
    "container.googleapis.com",
    "dns.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
    "run.googleapis.com",
    "secretmanager.googleapis.com",
    "servicenetworking.googleapis.com",
    "sqladmin.googleapis.com",
    "sts.googleapis.com",
    "translate.googleapis.com",
    "vpcaccess.googleapis.com",
  ]
}

data "google_project" "this" {
  project_id = var.project_id
}

resource "google_project_service" "this" {
  for_each           = toset(local.apis)
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

module "iam" {
  source            = "../../modules/iam"
  project_id        = var.project_id
  env               = local.env
  github_repository = var.github_repository

  depends_on = [google_project_service.this]
}

module "vpc" {
  source     = "../../modules/vpc"
  project_id = var.project_id
  env        = local.env
  region     = var.region

  depends_on = [google_project_service.this]
}

module "k8s" {
  source            = "../../modules/k8s"
  project_id        = var.project_id
  env               = local.env
  region            = var.region
  node_zones        = ["europe-west3-a", "europe-west3-b", "europe-west3-c"]
  regional          = true
  machine_type      = "e2-standard-4"
  node_min          = 1
  node_max          = 2
  spot              = false
  network_id        = module.vpc.network_id
  private_subnet_id = module.vpc.private_subnet_id
  node_sa_email     = module.iam.emails["gke-nodes"]
  node_tag          = module.vpc.node_tag
}

resource "random_password" "db" {
  length  = 24
  special = false
}

resource "random_password" "jwt" {
  length  = 48
  special = false
}

module "db" {
  source              = "../../modules/db"
  project_id          = var.project_id
  env                 = local.env
  region              = var.region
  network_id          = module.vpc.network_id
  tier                = "db-custom-2-8192"
  disk_size           = 50
  read_replica        = true
  backup_retain_count = 14
  db_password         = random_password.db.result

  depends_on = [module.vpc]
}

module "storage" {
  source             = "../../modules/storage"
  project_id         = var.project_id
  env                = local.env
  region             = var.region
  booking_sa_email   = module.iam.emails["booking"]
  functions_sa_email = module.iam.emails["functions"]
}

module "ingress" {
  source     = "../../modules/ingress"
  project_id = var.project_id
  env        = local.env
  domain     = var.domain
  dns_zone   = var.dns_zone

  depends_on = [google_project_service.this]
}

module "budget" {
  source          = "../../modules/budget"
  count           = var.billing_account == "" ? 0 : 1
  billing_account = var.billing_account
  project_number  = data.google_project.this.number
  env             = local.env
  amount          = 300

  depends_on = [google_project_service.this]
}

# Под booking-service в K8s получает права своего Google SA (Workload Identity)
resource "google_service_account_iam_member" "booking_workload_identity" {
  service_account_id = module.iam.ids["booking"]
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[hotel/booking-service]"

  depends_on = [module.k8s]
}

# ---------- Секреты в Secret Manager ----------
resource "google_secret_manager_secret" "db_password" {
  project   = var.project_id
  secret_id = "hotel-${local.env}-db-password"

  replication {
    auto {}
  }

  depends_on = [google_project_service.this]
}

resource "google_secret_manager_secret_version" "db_password" {
  secret      = google_secret_manager_secret.db_password.id
  secret_data = random_password.db.result
}

resource "google_secret_manager_secret" "jwt" {
  project   = var.project_id
  secret_id = "hotel-${local.env}-jwt-secret"

  replication {
    auto {}
  }

  depends_on = [google_project_service.this]
}

resource "google_secret_manager_secret_version" "jwt" {
  secret      = google_secret_manager_secret.jwt.id
  secret_data = random_password.jwt.result
}

resource "google_secret_manager_secret_iam_member" "db_functions" {
  secret_id = google_secret_manager_secret.db_password.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${module.iam.emails["functions"]}"
}

resource "google_secret_manager_secret_iam_member" "ci" {
  for_each  = { db = google_secret_manager_secret.db_password.id, jwt = google_secret_manager_secret.jwt.id }
  secret_id = each.value
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${module.iam.emails["ci-cd"]}"
}
