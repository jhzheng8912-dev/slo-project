# SLO-Driven Reliability System

A production-grade SLO monitoring system built on Kubernetes, demonstrating
SLI/SLO implementation, error budget tracking, and automated observability
using industry-standard tools.

> **Live Demo**: Burn rate 16.7x with 13.7% error budget remaining —
> system correctly detecting 1% error rate against 99.9% SLO target.

---

## Architecture
```
┌─────────────────────────────────────────────────────┐
│                  k3d (Local Kubernetes)              │
│                                                      │
│  ┌─────────────┐    ┌─────────────────────────────┐ │
│  │  FastAPI    │───▶│  Prometheus                 │ │
│  │  + /metrics │    │  + Recording Rules (SLI/SLO)│ │
│  └─────────────┘    └──────────────┬──────────────┘ │
│         ▲                          │                 │
│         │ ServiceMonitor           │                 │
│         │ (scrape every 15s)       ▼                 │
│  ┌──────┴──────┐    ┌─────────────────────────────┐ │
│  │  Kubernetes │    │  Grafana                    │ │
│  │  (GKE-ready)│    │  SLO Dashboard              │ │
│  └─────────────┘    └─────────────────────────────┘ │
│                                                      │
│  Infrastructure managed by Terraform                 │
└─────────────────────────────────────────────────────┘
```

---

## Key Design Decisions

**Why multi-window burn rate instead of simple error rate threshold?**

Single-window alerts produce too many false positives. A 30-second spike
can push a 5m window burn rate to 50x, triggering a page for a self-healing
issue. Using two windows (1h + 5m both must exceed threshold) ensures the
signal is real and still happening.

**Why recording rules instead of querying raw metrics?**

Recording rules pre-compute SLI and burn rate every 60 seconds. Without
them, every Grafana panel load and every alert evaluation reruns the full
PromQL calculation — expensive at scale. Pre-computed metrics make dashboards
load instantly and alerts evaluate cheaply.

**Why Terraform instead of raw kubectl/yaml?**

Terraform tracks state, detects drift (manual kubectl changes), and manages
the full stack — GCP infrastructure, Kubernetes resources, and Helm charts —
with a single `terraform destroy`. This mirrors production IaC practices.

---

## SLO Definitions

| SLI | Target | Window |
|-----|--------|--------|
| Availability (2xx+3xx / total) | 99.9% | 30 days |
| Latency p99 < 500ms | 95% | 30 days |

**Error Budget**: 43.2 minutes/month (99.9% availability)

**Burn Rate Thresholds**:

| Burn Rate | Budget Exhausted In | Action |
|-----------|---------------------|--------|
| > 14.4x | ~50 hours | Page immediately |
| > 6x | ~5 days | Respond within 6h |
| > 1x | 30 days | Create ticket |

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| API | Python, FastAPI, prometheus-client |
| Container Orchestration | Kubernetes (k3d locally, GKE-ready) |
| Infrastructure as Code | Terraform |
| Monitoring | Prometheus, kube-prometheus-stack |
| Visualization | Grafana |
| Package Management | Helm |

---

## Project Structure
```
slo-project/
├── app/
│   ├── main.py              # FastAPI with Prometheus metrics
│   ├── requirements.txt
│   └── Dockerfile
├── terraform/
│   ├── main.tf              # Provider configuration
│   ├── variables.tf         # Input variables
│   ├── locals.tf            # Shared labels
│   ├── outputs.tf           # Output values
│   ├── namespace.tf         # Kubernetes namespaces
│   ├── app.tf               # FastAPI deployment + service
│   ├── monitoring.tf        # Prometheus + Grafana (Helm)
│   ├── servicemonitor.tf    # Prometheus scrape config
│   └── prometheusrules.tf   # SLI recording rules
└── k3d-config.yaml          # Local cluster configuration
```

---

## Quick Start (Local)

**Prerequisites**
- Docker Desktop
- k3d
- Terraform
- kubectl
- Helm

**1. Create cluster**
```bash
k3d cluster create --config k3d-config.yaml
kubectl cluster-info                          ← 抓新的 port
kubectl config set-cluster k3d-slo-cluster --server=https://127.0.0.1:{新port}
kubectl get nodes
```

**2. Build and import API image**
```bash
cd app
docker build -t slo-api:latest .
k3d image import slo-api:latest -c slo-cluster
```

**3. Deploy everything**

Phase 1 - namespaces and Prometheus:
```bash
cd terraform
terraform apply -target="kubernetes_namespace.monitoring" -target="kubernetes_namespace.app" -target="helm_release.prometheus"
```

Phase 2 - import image and deploy remaining resources:
```bash
cd ..
docker build -t slo-api:latest ./app
k3d image import slo-api:latest -c slo-cluster
cd terraform
terraform apply
```

**Note (Windows only)**: After cluster creation, fix the kubeconfig:
```bash
kubectl cluster-info  # get the port number
kubectl config set-cluster k3d-slo-cluster --server=https://127.0.0.1:{port}
```

**4. Access dashboards**
```bash
# Grafana
kubectl port-forward -n monitoring svc/prometheus-grafana 3000:80
# open http://localhost:3000 (admin / admin123)

# Prometheus
kubectl port-forward -n monitoring svc/prometheus-kube-prometheus-prometheus 9090:9090
# open http://localhost:9090
```

**5. Generate traffic**
```bash
kubectl port-forward -n app svc/slo-api 8000:8000

# PowerShell
while ($true) {
  curl http://localhost:8000/api/v1/items
  Start-Sleep -Milliseconds 100
}
```

**6. Teardown**
```bash
terraform destroy
k3d cluster delete slo-cluster
```

## Quick Start (GCP)

### Prerequisites
- Docker Desktop
- Terraform
- kubectl
- gcloud CLI
- Helm

### 1. Setup GCP
```bash
gcloud auth login
gcloud config set project {your-project-id}
gcloud auth application-default login

# Enable required APIs
gcloud services enable container.googleapis.com
gcloud services enable artifactregistry.googleapis.com
gcloud services enable storage.googleapis.com

# Create GCS bucket for terraform state
gcloud storage buckets create gs://slo-project-tfstate-{your-project-id} --location=asia-east1
```

### 2. Deploy GKE Cluster
```bash
cd terraform-cluster
# Update terraform.tfvars with your project_id
terraform init
terraform apply
```

### 3. Configure kubectl
```bash
gcloud container clusters get-credentials slo-cluster --zone asia-east1-a
kubectl get nodes
```

### 4. Deploy Prometheus + Grafana
```bash
cd ../terraform-charts
# Update terraform.tfvars with your project_id
terraform init
terraform apply
```

### 5. Build and Push Image
```bash
gcloud auth configure-docker asia-east1-docker.pkg.dev

docker build -t slo-api:latest ./app
docker tag slo-api:latest asia-east1-docker.pkg.dev/{your-project-id}/slo-project/slo-api:latest
docker push asia-east1-docker.pkg.dev/{your-project-id}/slo-project/slo-api:latest
```

### 6. Deploy Application and Monitoring Resources
```bash
cd terraform-resources
# Update terraform.tfvars with your project_id
terraform init
terraform apply
```

### 7. Access Dashboards
```bash
# Grafana
kubectl port-forward -n monitoring svc/prometheus-grafana 3000:80
# open http://localhost:3000 (admin / admin123)
# Import grafana/slo-dashboard.json

# Prometheus
kubectl port-forward -n monitoring svc/prometheus-kube-prometheus-prometheus 9090:9090
# open http://localhost:9090
```

### 8. Generate Traffic
```bash
kubectl port-forward -n app svc/slo-api 8000:8000

# PowerShell
while ($true) {
  curl http://localhost:8000/api/v1/items
  Start-Sleep -Milliseconds 100
}
```

### 9. Teardown
```bash
cd terraform-resources && terraform destroy
cd ../terraform-charts && terraform destroy
cd ../terraform-cluster && terraform destroy
```

> **Cost estimate**: ~$3-4/day for 2x e2-standard-2 nodes.
> Remember to teardown when not in use.

---

## Grafana Dashboard

Four panels showing real-time SLO health:

- **Burn Rate (5m)** — Current burn rate with color thresholds
  (green < 1x, yellow < 6x, red > 6x)
- **Error Budget Remaining %** — Monthly budget consumed
- **Burn Rate Multi Window** — 5m/1h/6h trend comparison
- **Request Rate vs Error Rate** — Raw traffic metrics

---

## What I Learned

- Designed multi-window burn rate alerting based on Google SRE Workbook
  methodology, understanding why 14.4x is the critical threshold
- Implemented Prometheus recording rules to pre-compute SLI metrics,
  reducing query load at scale
- Used Terraform to manage the full stack with state tracking,
  enabling reproducible infrastructure
- Configured ServiceMonitor CRD for automatic Prometheus scrape
  target discovery without manual config changes