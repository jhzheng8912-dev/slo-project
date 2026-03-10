resource "kubernetes_manifest" "recording_rules" {
  depends_on = [helm_release.prometheus]
  manifest = {
    apiVersion = "monitoring.coreos.com/v1"
    kind       = "PrometheusRule"
    metadata = {
      name      = "slo-recording-rules"
      namespace = var.monitoring_namespace
      labels = {
        release = "prometheus"
      }
    }
    spec = {
      groups = [
        {
          name     = "sli.availability.raw"
          interval = "60s"
          rules = [
            {
              record = "sli:request_success:rate5m"
              expr   = "sum(rate(http_requests_total{job=\"slo-api\",status_code=~\"2..|3..\"}[5m])) / sum(rate(http_requests_total{job=\"slo-api\"}[5m]))"
              labels = { sli = "availability" }
            },
            {
              record = "sli:request_error:rate5m"
              expr   = "sum(rate(http_requests_total{job=\"slo-api\",status_code=~\"5..|429\"}[5m])) / sum(rate(http_requests_total{job=\"slo-api\"}[5m]))"
              labels = { sli = "error_rate" }
            }
          ]
        },
        {
          name     = "slo.burn_rate"
          interval = "60s"
          rules = [
            {
              record = "slo:burn_rate:5m"
              expr   = "(1 - sum(rate(http_requests_total{job=\"slo-api\",status_code=~\"2..|3..\"}[5m])) / sum(rate(http_requests_total{job=\"slo-api\"}[5m]))) / (1 - 0.999)"
              labels = { slo = "availability", window = "5m" }
            },
            {
              record = "slo:burn_rate:1h"
              expr   = "(1 - sum(rate(http_requests_total{job=\"slo-api\",status_code=~\"2..|3..\"}[1h])) / sum(rate(http_requests_total{job=\"slo-api\"}[1h]))) / (1 - 0.999)"
              labels = { slo = "availability", window = "1h" }
            },
            {
              record = "slo:burn_rate:6h"
              expr   = "(1 - sum(rate(http_requests_total{job=\"slo-api\",status_code=~\"2..|3..\"}[6h])) / sum(rate(http_requests_total{job=\"slo-api\"}[6h]))) / (1 - 0.999)"
              labels = { slo = "availability", window = "6h" }
            }
          ]
        }
      ]
    }
  }
}