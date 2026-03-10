resource "kubernetes_manifest" "servicemonitor" {
  depends_on = [helm_release.prometheus]
  manifest = {
    apiVersion = "monitoring.coreos.com/v1"
    kind       = "ServiceMonitor"
    metadata = {
      name      = "slo-api"
      namespace = var.monitoring_namespace
      labels = {
        release = "prometheus"
      }
    }
    spec = {
      namespaceSelector = {
        matchNames = [var.app_namespace]
      }
      selector = {
        matchLabels = {
          app = "slo-api"
        }
      }
      endpoints = [
        {
          port     = "http"
          path     = "/metrics"
          interval = "15s"
        }
      ]
    }
  }
}