resource "kubernetes_deployment" "api" {
  metadata {
    name      = "slo-api"
    namespace = var.app_namespace
    labels    = local.common_labels
  }
  spec {
    replicas = 2
    selector {
      match_labels = {
        app = "slo-api"
      }
    }
    template {
      metadata {
        labels = {
          app = "slo-api"
        }
      }
      spec {
        container {
          name  = "slo-api"
          image = "asia-east1-docker.pkg.dev/slo-system/slo-project/slo-api:latest"
          image_pull_policy = "Always"
          port {
            container_port = 8000
          }
          resources {
            requests = {
              cpu    = "100m"
              memory = "128Mi"
            }
            limits = {
              cpu    = "500m"
              memory = "256Mi"
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "api" {
  metadata {
    name      = "slo-api"
    namespace = var.app_namespace
    labels    = merge(local.common_labels, {
      app = "slo-api"
    })
  }
  spec {
    selector = {
      app = "slo-api"
    }
    port {
      name        = "http"
      port        = 8000
      target_port = 8000
    }
    type = "ClusterIP"
  }
}