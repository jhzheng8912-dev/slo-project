output "api_service_name" {
  value = kubernetes_service.api.metadata[0].name
}

output "api_service_port" {
  value = kubernetes_service.api.spec[0].port[0].port
}

output "app_namespace" {
  value = var.app_namespace
}

output "monitoring_namespace" {
  value = var.monitoring_namespace
}