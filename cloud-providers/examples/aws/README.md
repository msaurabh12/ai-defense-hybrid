# AWS/EKS Example

Deploys the Cisco AI Defense Hybrid Connector on AWS using EKS with GPU nodes.

## Usage

```bash
terraform init
terraform plan
terraform apply
```

After infrastructure is deployed, run the combined installation script:

```bash
bash script-eks-ai-def-combined.sh
```

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform >= 1.5.0
- `kubectl` and `helm` installed
