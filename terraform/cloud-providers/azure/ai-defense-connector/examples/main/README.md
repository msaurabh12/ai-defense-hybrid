# Azure/AKS Example

Deploys the Cisco AI Defense Hybrid Connector on Azure using AKS with GPU nodes.

## Usage

```bash
terraform init
terraform plan -var="azure_subscription_id=YOUR_SUBSCRIPTION_ID"
terraform apply -var="azure_subscription_id=YOUR_SUBSCRIPTION_ID"
```

After infrastructure is deployed, run the combined installation script:

```bash
bash script-aks-ai-def-combined.sh
```

## Prerequisites

- Azure CLI configured (`az login`)
- Terraform >= 1.5.0
- `kubectl` and `helm` installed
- Pre-existing Azure SSH public key resource (default: `AI-Def-Test`)
