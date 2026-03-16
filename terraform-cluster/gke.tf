resource "google_container_cluster" "primary" {
  name     = "slo-cluster"
  location = var.zone

  remove_default_node_pool = true
  initial_node_count       = 1

  deletion_protection = false
}

resource "google_container_node_pool" "primary_nodes" {
  name     = "slo-node-pool"
  location = var.zone
  cluster  = google_container_cluster.primary.name

  node_count = 2

  node_config {
    machine_type = "e2-standard-2"
    disk_size_gb = 50

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
  }
}