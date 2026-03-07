variable "monitoring_namespace" {
  description = "Namespace for monitoring tools"
  type        = string
  default     = "monitoring"
}

variable "app_namespace" {
  description = "Namespace for application"
  type        = string
  default     = "app"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}