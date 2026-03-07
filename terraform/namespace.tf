resource "kubernetes_namespace" "monitoring" {
  metadata {
    name = var.monitoring_namespace
    labels = local.common_labels
  }
}

resource "kubernetes_namespace" "app" {
  metadata {
    name   = var.app_namespace
    labels = local.common_labels
  }
}