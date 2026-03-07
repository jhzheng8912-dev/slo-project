locals {
  common_labels = {
    project     = "slo-system"
    environment = var.environment
    managed_by  = "terraform"
  }
}