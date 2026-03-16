resource "helm_release" "prometheus" {
  name       = "prometheus"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  namespace  = var.monitoring_namespace
  version    = "57.2.0"

  wait    = true
  timeout = 600

  depends_on = [kubernetes_namespace.monitoring]

  values = [<<-EOT
    grafana:
      adminPassword: "admin123"
      service:
        type: ClusterIP
      ingress:
        enabled: false

    prometheus:
      prometheusSpec:
        serviceMonitorSelectorNilUsesHelmValues: false
        podMonitorSelectorNilUsesHelmValues: false
        retention: 30d

    alertmanager:
      enabled: true
    nodeExporter:
      enabled: true
    kubeStateMetrics:
      enabled: true
  EOT
  ]
}