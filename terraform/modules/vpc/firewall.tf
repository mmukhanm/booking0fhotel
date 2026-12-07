# Правила firewall (аналог Security Groups):
#  - из интернета доступен только внешний HTTPS Load Balancer (80/443), узлы закрыты;
#  - к узлам/подам допускаются health-check и прокси балансировщика на порт приложения;
#  - порт БД 5432 доступен только узлам GKE и коннектору Cloud Function.

locals {
  node_tag     = "hotel-${var.env}-gke-node"
  google_lb    = ["130.211.0.0/22", "35.191.0.0/16"]
  db_cidr      = "${var.db_peering_address}/20"
}

resource "google_compute_firewall" "deny_all_ingress" {
  project       = var.project_id
  name          = "hotel-${var.env}-deny-all-ingress"
  network       = google_compute_network.this.name
  priority      = 65000
  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]

  deny {
    protocol = "all"
  }
}

resource "google_compute_firewall" "allow_lb_to_pods" {
  project       = var.project_id
  name          = "hotel-${var.env}-allow-lb-health"
  network       = google_compute_network.this.name
  source_ranges = local.google_lb
  target_tags   = [local.node_tag]

  allow {
    protocol = "tcp"
    ports    = ["8080"]
  }
}

resource "google_compute_firewall" "allow_internal" {
  project       = var.project_id
  name          = "hotel-${var.env}-allow-internal"
  network       = google_compute_network.this.name
  source_ranges = [var.private_cidr, var.pods_cidr]
  target_tags   = [local.node_tag]

  allow {
    protocol = "tcp"
  }
  allow {
    protocol = "udp"
  }
  allow {
    protocol = "icmp"
  }
}

# БД находится в управляемой сети Google, поэтому ограничивается исходящий трафик к ней
resource "google_compute_firewall" "allow_db_from_apps" {
  project            = var.project_id
  name               = "hotel-${var.env}-allow-db"
  network            = google_compute_network.this.name
  priority           = 900
  direction          = "EGRESS"
  destination_ranges = [local.db_cidr]
  target_tags        = [local.node_tag, "vpc-connector"]

  allow {
    protocol = "tcp"
    ports    = ["5432"]
  }
}

resource "google_compute_firewall" "deny_db_others" {
  project            = var.project_id
  name               = "hotel-${var.env}-deny-db"
  network            = google_compute_network.this.name
  priority           = 1000
  direction          = "EGRESS"
  destination_ranges = [local.db_cidr]

  deny {
    protocol = "tcp"
    ports    = ["5432"]
  }
}
