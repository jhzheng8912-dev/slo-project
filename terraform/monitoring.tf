resource "helm_release" "prometheus" {
  name       = "prometheus"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  namespace  = var.monitoring_namespace
  version    = "57.2.0"

  # 等待所有 pod 都 ready 才算完成
  wait    = true
  timeout = 600

  values = [<<-EOT
    grafana:
      adminPassword: "admin123"
      service:
        type: ClusterIP
      ingress:
        enabled: false

    prometheus:
      prometheusSpec:
        # 讓 Prometheus 抓取所有 namespace 的 ServiceMonitor
        serviceMonitorSelectorNilUsesHelmValues: false
        podMonitorSelectorNilUsesHelmValues: false
        # 保留 30 天資料
        retention: 30d

    # 關掉不需要的元件，減少資源用量
    alertmanager:
      enabled: true
    nodeExporter:
      enabled: true
    kubeStateMetrics:
      enabled: true
  EOT
  ]
}