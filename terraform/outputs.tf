output "monitoring_namespace" {
  description = "Monitoring namespace name"
  value       = kubernetes_namespace.monitoring.metadata[0].name
}

output "app_namespace" {
  description = "App namespace name"
  value       = kubernetes_namespace.app.metadata[0].name
}

output "api_service_name" {
  description = "API service name"
  value       = kubernetes_service.api.metadata[0].name
}

output "api_service_port" {
  description = "API service port"
  value       = kubernetes_service.api.spec[0].port[0].port
}