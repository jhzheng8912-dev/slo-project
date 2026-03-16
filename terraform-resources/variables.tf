variable "project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "asia-east1"
}

variable "app_namespace" {
  type    = string
  default = "app"
}

variable "monitoring_namespace" {
  type    = string
  default = "monitoring"
}