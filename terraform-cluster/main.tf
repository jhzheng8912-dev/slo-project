terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }

  backend "gcs" {
    bucket = "slo-project-tfstate-slo-system"
    prefix = "cluster"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}