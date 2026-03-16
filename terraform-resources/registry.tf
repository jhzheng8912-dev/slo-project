resource "google_artifact_registry_repository" "slo_api" {
  location      = var.region
  repository_id = "slo-project"
  format        = "DOCKER"
}

output "registry_url" {
  value = "${var.region}-docker.pkg.dev/${var.project_id}/slo-project"
}