resource "google_container_cluster" "this" {
  project             = var.project_id
  name                = "hotel-${var.env}-gke"
  location            = var.regional ? var.region : var.node_zones[0]
  network             = var.network_id
  subnetwork          = var.private_subnet_id
  deletion_protection = var.env == "prod"

  remove_default_node_pool = true
  initial_node_count       = 1
  networking_mode          = "VPC_NATIVE"
  datapath_provider        = "ADVANCED_DATAPATH" # поддержка NetworkPolicy

  # Временный default pool тоже не должен использовать default service account
  node_config {
    service_account = var.node_sa_email
    disk_size_gb    = 30
  }

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  # Узлы без публичных IP; API кластера доступен для kubectl и CI/CD
  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = var.master_cidr
  }

  release_channel {
    channel = "STABLE"
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  # Gateway API — внешний Application Load Balancer с TLS из Certificate Manager
  gateway_api_config {
    channel = "CHANNEL_STANDARD"
  }

  logging_config {
    enable_components = ["SYSTEM_COMPONENTS", "WORKLOADS"]
  }

  monitoring_config {
    enable_components = ["SYSTEM_COMPONENTS", "HPA", "POD", "DEPLOYMENT"]
  }

  lifecycle {
    ignore_changes = [node_config]
  }
}

resource "google_container_node_pool" "this" {
  project        = var.project_id
  name           = "hotel-${var.env}-nodes"
  cluster        = google_container_cluster.this.id
  node_locations = var.node_zones

  initial_node_count = var.node_min

  autoscaling {
    min_node_count = var.node_min
    max_node_count = var.node_max
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  node_config {
    machine_type    = var.machine_type
    spot            = var.spot
    disk_size_gb    = 30
    disk_type       = "pd-balanced"
    service_account = var.node_sa_email
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]
    tags            = [var.node_tag]

    workload_metadata_config {
      mode = "GKE_METADATA"
    }
  }
}

resource "google_artifact_registry_repository" "this" {
  project       = var.project_id
  location      = var.region
  repository_id = "hotel-${var.env}"
  format        = "DOCKER"
}
