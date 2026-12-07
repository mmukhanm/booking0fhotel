resource "google_compute_network" "this" {
  project                 = var.project_id
  name                    = "hotel-${var.env}-vpc"
  auto_create_subnetworks = false
}

# Подсети в GCP региональные: каждая охватывает все зоны региона.
resource "google_compute_subnetwork" "public" {
  project       = var.project_id
  name          = "hotel-${var.env}-public-subnet"
  region        = var.region
  network       = google_compute_network.this.id
  ip_cidr_range = var.public_cidr
}

resource "google_compute_subnetwork" "private" {
  project                  = var.project_id
  name                     = "hotel-${var.env}-private-subnet"
  region                   = var.region
  network                  = google_compute_network.this.id
  ip_cidr_range            = var.private_cidr
  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = var.pods_cidr
  }
  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = var.services_cidr
  }
}

# ---------- Cloud NAT: выход в интернет для узлов без публичных IP ----------
resource "google_compute_router" "this" {
  project = var.project_id
  name    = "hotel-${var.env}-router"
  region  = var.region
  network = google_compute_network.this.id
}

resource "google_compute_router_nat" "this" {
  project                            = var.project_id
  name                               = "hotel-${var.env}-nat"
  router                             = google_compute_router.this.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.private.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
}

# ---------- Приватный доступ к Cloud SQL (Private Service Access) ----------
resource "google_compute_global_address" "db_range" {
  project       = var.project_id
  name          = "hotel-${var.env}-db-range"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  address       = var.db_peering_address
  prefix_length = 20
  network       = google_compute_network.this.id
}

resource "google_service_networking_connection" "db" {
  network                 = google_compute_network.this.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.db_range.name]
}

# ---------- Доступ Cloud Function внутрь VPC ----------
resource "google_vpc_access_connector" "this" {
  project       = var.project_id
  name          = "hotel-${var.env}-conn"
  region        = var.region
  network       = google_compute_network.this.name
  ip_cidr_range = var.connector_cidr
  min_instances = 2
  max_instances = 3
}
