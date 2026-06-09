# GCP/GKE Example

Deploys the Cisco AI Defense Hybrid Connector on GCP using GKE with GPU nodes.

## Usage

```bash
terraform init
terraform plan -var="gcp_project=YOUR_PROJECT_ID"
terraform apply -var="gcp_project=YOUR_PROJECT_ID"
```

After infrastructure is deployed, run the combined installation script:

```bash
bash script-gke-ai-def-combined.sh
```

## Prerequisites

- `gcloud` CLI configured (`gcloud auth application-default login`)
- Terraform >= 1.5.0
- `kubectl` and `helm` installed
- Pre-existing Cloud DNS managed zone (`aid-hybrid-internal`)
