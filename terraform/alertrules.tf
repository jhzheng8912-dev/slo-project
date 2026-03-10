resource "kubernetes_manifest" "alert_rules" {
  depends_on = [helm_release.prometheus]
  manifest = {
    apiVersion = "monitoring.coreos.com/v1"
    kind       = "PrometheusRule"
    metadata = {
      name      = "slo-alert-rules"
      namespace = var.monitoring_namespace
      labels = {
        release = "prometheus"
      }
    }
    spec = {
      groups = [
        {
          name = "slo.availability.alerts"
          rules = [
            {
                alert = "SLOBurnRateCritical"
                expr  = "slo:burn_rate:1h > 14.4 and slo:burn_rate:5m > 14.4"
                for   = "2m"
                labels = {
                    severity = "critical"
                    team     = "platform"
                }
                annotations = {
                    summary     = "Critical SLO burn rate — API availability at risk"
                    description = "Burn rate is {{ $value | humanize }}x. Immediate action required."
                }
            },
            {
                alert = "SLOBurnRateHigh"
                expr  = "slo:burn_rate:6h > 6 and slo:burn_rate:1h > 6"
                for   = "15m"
                labels = {
                    severity = "high"
                    team     = "platform"
                }
                annotations = {
                    summary     = "High SLO burn rate — investigate within 6 hours"
                    description = "Burn rate is {{ $value | humanize }}x over the last 6 hours."
                }
            },
            {
                alert = "SLOBurnRateWarning"
                expr  = "slo:burn_rate:1h > 1"
                for   = "60m"
                labels = {
                    severity = "warning"
                    team     = "platform"
                }
                annotations = {
                    summary     = "SLO burn rate exceeding 1x — budget eroding"
                    description = "Burn rate is {{ $value | humanize }}x. Error budget eroding."
                }
            }
          ]
        }
      ]
    }
  }
}