# AWS/EKS Submodule - Cisco AI Defense Hybrid Connector

This submodule deploys the Cisco AI Defense Hybrid Connector infrastructure on Amazon Web Services using Elastic Kubernetes Service (EKS) with a managed GPU node group and kgateway (Kubernetes Gateway API) for ingress.

## Resources Created

| Resource | Description |
|---|---|
| `aws_eks_cluster` | EKS control plane with public and private endpoint access |
| `aws_eks_node_group` | Managed GPU node group using AL2 GPU AMI (AL2_x86_64_GPU) |
| `aws_iam_role` (cluster) | IAM role for the EKS control plane with AmazonEKSClusterPolicy |
| `aws_iam_role` (node) | IAM role for worker nodes with EKS worker, CNI, and ECR policies |
| `aws_iam_openid_connect_provider` | OIDC provider for IRSA (IAM Roles for Service Accounts) |
| `aws_vpc` (via child module) | VPC with 3 public and 3 private subnets across 3 AZs |
| `aws_route53_zone` | Private hosted zone associated with the deployment VPC |
| `aws_route53_record` | A-record pointing the ingress FQDN at the static ingress IP |
| `aws_security_group` (cluster) | SG for the EKS API server: HTTPS from VPC only |
| `aws_security_group` (node) | SG for worker nodes: cluster SG, node-to-node, and VPC traffic |
| `local_file` (x12) | Generated deployment scripts and copied static Helm values files |

## Usage

This submodule is called from the root module when `var.cloud_provider == "aws"`. Do not instantiate it directly with provider blocks; the root module configures the `aws`, `random`, `tls`, and `local` providers.

```hcl
module "aws" {
  source = "./terraform/cloud-providers/aws/ai-defense-connector/module"

  name_prefix        = "ai-def"
  vpc_cidr           = "10.200.0.0/16"
  subnet_netmask     = 24
  gpu_node_pool_name = "aidefnp1"
  gpu_node_count     = 4
  admin_username     = "aidepadmin"
  ingress_ip         = "10.200.3.100"
  dns_zone_name      = "gruveai.com"
  dns_record_name    = "aid-rte"
  dns_record_ttl     = 60
  tags               = { Project = "AI-Defense" }

  gpu_model             = "H100"          # Auto-selects: L40S→g6e.xlarge, A100→p4d.24xlarge, H100→p5.48xlarge
  aws_region            = "us-east-1"
  eks_cluster_version   = "1.31"
}
```

## Prerequisites

- AWS credentials with permissions to create EKS clusters, IAM roles, VPCs, and Route 53 hosted zones.
- The `aws`, `random`, `tls`, and `local` providers configured at the root module level.
- The `tls` provider is required to retrieve the OIDC issuer TLS thumbprint for IRSA setup.

## Networking

The VPC module creates 6 subnets (3 public, 3 private) spread across 3 Availability Zones:

| Index | Subnet | Routing |
|---|---|---|
| 0-2 | Public (pub-sub-1/2/3) | Internet Gateway |
| 3-5 | Private (priv-sub-1/2/3) | NAT Gateway |

The EKS node group is placed on private subnets (index >= 3) only. All subnets are tagged with `kubernetes.io/cluster/<cluster-name> = shared` so the AWS Load Balancer Controller and EKS can discover them.

## Ingress

This module uses kgateway (Kubernetes Gateway API) as the ingress controller, consistent with the GCP/GKE submodule. The kgateway service is patched with AWS-specific annotations to provision an internal Network Load Balancer:

```
service.beta.kubernetes.io/aws-load-balancer-internal: "true"
service.beta.kubernetes.io/aws-load-balancer-type: "nlb"
```

## Generated Scripts

After `terraform apply`, the following files are written to `<root>/scripts/aws/`:

| File | Description |
|---|---|
| `script-eks-connect.sh` | Runs `aws eks update-kubeconfig` to configure kubectl |
| `script-eks-ai-def-identity.sh` | Creates the AI Defense namespace and verifies OIDC/IRSA setup |
| `script-eks-ai-def-cluster-prep.sh` | Installs NVIDIA GPU Operator, Cert Manager, and KServe |
| `script-eks-ai-def-create-cert.sh` | Generates a self-signed TLS certificate for the ingress endpoint |
| `script-eks-ai-def-kgw.sh` | Installs Gateway API CRDs, kgateway, and applies ingress config |
| `script-eks-ai-def-install.sh` | Runs the Cisco AI Defense Hybrid Connector installation script |
| `script-eks-ai-def-monitoring.sh` | Installs the OTel Collector with AWS ADOT exporters |
| `eks-ingress-kgw-config.yaml` | Kubernetes Gateway and HTTPRoute manifests for AI Defense routing |
| `aid-kserve-values.yaml` | Helm values for KServe (RawDeployment mode, no gateway) |
| `aid-nvidia-operator-values.yaml` | Helm values for the NVIDIA GPU Operator |
| `otel-collector-values-aws.yaml` | Helm values for the OTel Collector with AWS X-Ray and EMF exporters |

The combined script is written to `<root>/script-eks-ai-def-combined.sh`. Run it after apply:

```bash
bash script-eks-ai-def-combined.sh
```

## Inputs

See `variables.tf` for the full list of inputs with types and descriptions.

| Variable | Type | Description |
|---|---|---|
| `name_prefix` | string | Name prefix for all resources |
| `vpc_cidr` | string | VPC CIDR range |
| `subnet_netmask` | number | Subnet netmask (e.g., 24) |
| `gpu_node_pool_name` | string | EKS node group name |
| `gpu_node_count` | number | Desired GPU node count |
| `admin_username` | string | Linux admin username (informational) |
| `ingress_ip` | string | Static private IP for the NLB |
| `dns_zone_name` | string | Route 53 private zone name |
| `dns_record_name` | string | DNS A-record name |
| `dns_record_ttl` | number | DNS TTL in seconds |
| `tags` | map(string) | Tags for all resources |
| `gpu_model` | string | NVIDIA GPU model (L40S, A100, H100). Auto-selects instance type |
| `aws_region` | string | AWS region (e.g., us-east-1) |
| `eks_gpu_instance_type` | string | Override instance type. Leave empty for gpu_model auto-selection |
| `eks_cluster_version` | string | EKS Kubernetes version (e.g., 1.31) |

## Outputs

| Output | Description | Sensitive |
|---|---|---|
| `cluster_name` | EKS cluster name | No |
| `cluster_endpoint` | EKS API server endpoint URL | Yes |
| `cluster_ca_certificate` | Base64-encoded cluster CA certificate | Yes |
| `connect_command` | `aws eks update-kubeconfig` command string | No |
| `vpc_id` | VPC ID | No |
| `scripts_directory` | Path to generated scripts directory | No |
| `combined_install_script` | Path to the combined install script | No |
| `ingress_fqdn` | `<dns_record_name>.<dns_zone_name>` | No |
| `oidc_provider_arn` | ARN of the IAM OIDC provider for IRSA | No |
| `oidc_provider_url` | URL of the IAM OIDC provider | No |
| `node_role_arn` | ARN of the worker node IAM role | No |
| `cluster_role_arn` | ARN of the control plane IAM role | No |
