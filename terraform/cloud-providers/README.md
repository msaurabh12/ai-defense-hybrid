# Cisco AI Defense Hybrid Connector - Multi-Cloud Deployment Module

Terraform modules to deploy the Cisco AI Defense Hybrid Connector on AWS (EKS), Azure (AKS), or GCP (GKE). Each cloud provider has its own module under `terraform-modules/{aws,azure,gcp}-modules/ai-defense`.

## Overview

This module provisions the complete cloud infrastructure required for the Cisco AI Defense Hybrid Connector, including:

- **Kubernetes Cluster** with GPU node pool (EKS, AKS, or GKE)
- **Networking** (VPC/VNet, subnets, NAT, firewall rules)
- **DNS** (private zone with A-record for ingress)
- **Identity & IAM** (provider-specific service accounts and role bindings)
- **Deployment Scripts** (auto-generated bash scripts for cluster preparation and AI Defense installation)

## Module Source

This project provides **provider-specific modules** under `terraform-modules/`. Choose the module matching your target cloud provider:

| Cloud Provider | Module Path |
|----------------|-------------|
| AWS (EKS) | `terraform/cloud-providers/aws/ai-defense-connector/module` |
| Azure (AKS) | `terraform/cloud-providers/azure/ai-defense-connector/module` |
| GCP (GKE) | `terraform/cloud-providers/gcp/ai-defense-connector/module` |

### Setting the `source` Path

The `source` argument tells Terraform where to find the module. How you set it depends on how you consume this repository.

**Option 1: Local path (cloned repo)**

If you clone this repository locally and write your Terraform configuration alongside or within it, use a relative path from your `.tf` file to the provider module directory.

For example, if your configuration is in a directory next to this repo:
```
my-projects/
├── ai-defense-hybrid/       # This repo (cloned)
│   └── terraform/cloud-providers/aws/ai-defense-connector/module/
└── my-deployment/              # Your Terraform configuration
    └── main.tf
```
```hcl
# my-deployment/main.tf
module "ai_defense_aws" {
  source = "../ai-defense-hybrid/terraform/cloud-providers/aws/ai-defense-connector/module"
  # ...
}
```

If your configuration is inside this repo (e.g., in the `examples/` directory):
```hcl
# terraform/cloud-providers/aws/ai-defense-connector/examples/main/main.tf
module "aws" {
  source = "../../terraform/cloud-providers/aws/ai-defense-connector/module"
  # ...
}
```

**Option 2: Git repository**

Reference the module directly from a Git repository URL. Use the `//` separator to point to the specific provider subdirectory within the repo.

```hcl
module "ai_defense_aws" {
  source = "git::https://github.com/<org>/ai-defense-hybrid.git//terraform/cloud-providers/aws/ai-defense-connector/module?ref=v1.0.0"
  # ...
}

module "ai_defense_azure" {
  source = "git::https://github.com/<org>/ai-defense-hybrid.git//terraform/cloud-providers/azure/ai-defense-connector/module?ref=v1.0.0"
  # ...
}
```

> Replace `<org>` with your GitHub organization or username, and `?ref=v1.0.0` with the desired branch, tag, or commit hash.

**Option 3: SSH Git URL**

```hcl
module "ai_defense_gcp" {
  source = "git::ssh://git@github.com/<org>/ai-defense-hybrid.git//terraform/cloud-providers/gcp/ai-defense-connector/module?ref=main"
  # ...
}
```

## Usage

### AWS (EKS) Example

```hcl
module "ai_defense_aws" {
  source = "../ai-defense-hybrid/terraform/cloud-providers/aws/ai-defense-connector/module"

  name_prefix        = "ai-def"
  vpc_cidr           = "10.200.0.0/16"
  gpu_node_count     = 4
  ingress_ip         = "10.200.3.100"
  dns_zone_name      = "gruveai.com"
  dns_record_name    = "aid-rte-eks"

  # GPU model auto-selects the correct instance type
  gpu_model          = "H100"   # L40S, A100, or H100

  # AWS-specific
  aws_region         = "us-east-1"
  eks_master_authorized_cidrs = []

  tags = {
    Project = "Cisco-AI-Defense"
  }
}
```

### Azure (AKS) Example

```hcl
module "ai_defense_azure" {
  source = "../ai-defense-hybrid/terraform/cloud-providers/azure/ai-defense-connector/module"

  name_prefix        = "ai-def"
  vpc_cidr           = "10.200.0.0/16"
  gpu_node_count     = 4
  ingress_ip         = "10.200.3.100"
  dns_zone_name      = "gruveai.com"
  dns_record_name    = "aid-rte-aks"

  # GPU model auto-selects the correct instance type
  gpu_model          = "A100"

  # Azure-specific
  azure_region                     = "eastus"
  azure_subscription_id            = "your-subscription-id"
  azure_resource_group_name        = "ai-def-rg"
  azure_ssh_key_name               = "ai-def-ssh"
  azure_user_managed_identity_name = "ai-def-identity"
  aks_master_authorized_cidrs      = []

  tags = {
    Project = "Cisco-AI-Defense"
  }
}
```

### GCP (GKE) Example

```hcl
module "ai_defense_gcp" {
  source = "../ai-defense-hybrid/terraform/cloud-providers/gcp/ai-defense-connector/module"

  name_prefix        = "ai-def"
  vpc_cidr           = "10.200.0.0/16"
  gpu_node_count     = 4
  ingress_ip         = "10.200.3.100"
  dns_zone_name      = "gruveai.com"
  dns_record_name    = "aid-rte-gke"

  # GPU model auto-selects the correct instance type
  gpu_model          = "H100"

  # GCP-specific
  gcp_project        = "my-gcp-project"
  gcp_region         = "us-central1"
  gcp_zones           = ["us-central1-a", "us-central1-b"]

  tags = {
    Project = "Cisco-AI-Defense"
  }
}
```

### Multi-Cloud Deployment

You can deploy to multiple cloud providers from a single Terraform configuration by calling each provider module separately:

```hcl
module "ai_defense_aws" {
  source = "../ai-defense-hybrid/terraform/cloud-providers/aws/ai-defense-connector/module"
  # ... AWS variables
}

module "ai_defense_azure" {
  source = "../ai-defense-hybrid/terraform/cloud-providers/azure/ai-defense-connector/module"
  # ... Azure variables
}
```

## Deployment Workflow

### Step 1: Complete Prerequisites

1. **Download the AI Defense installation script** — Download `aidefense-connector-installation.sh` from the Cisco AI Defense console and place it in the `terraform/cloud-providers/common/prerequisites/aidef-install-script/` directory. Refer to the [README](terraform/cloud-providers/common/prerequisites/aidef-install-script/README.md) in that directory for detailed instructions on how to download the file.

2. **Place your SSH public key** — Copy your SSH public key file into the `terraform/cloud-providers/common/prerequisites/key-files/` directory with the appropriate name for your cloud provider (e.g., `gcp_ssh_public_key_existing.pub` for GCP). This key is used for node-level SSH access to the Kubernetes cluster.

3. **(Optional) Bring your own TLS certificate** — If using an internal Certificate Authority instead of a self-signed certificate, place your certificate files in the `terraform/cloud-providers/common/prerequisites/certificate/` directory:
   - **Public certificate:** `ai-def-cert-public.crt` (PEM format)
   - **Private key:** `ai-def-cert-private.key` (PEM format, unencrypted)

   Set `use_custom_certificate = true` in your `terraform.tfvars`. See the [certificate README](terraform/cloud-providers/common/prerequisites/certificate/README.md) for full requirements.

### Step 2: Configure Terraform Variables

Copy `terraform.tfvars.example` to `terraform.tfvars` in your chosen example directory and set values for your target cloud provider. The generated install script reads the AI Defense API key at runtime from the `APIKEY` environment variable, or prompts for it if `APIKEY` is unset, so the key is not written into Terraform state or generated files.

#### GCP Zone Selection

When deploying in GCP there is a variable calls "gcp_zones" which is a list of string variable. This defines the zones in which the GKE cluster used to host AI Defense will be deployed in. You will need to define at least two zones in this list object.

Not all zone have GPU enabled nodes. If you try to deploy in a zone without the GPU enabled nodes the deployment will fail. Run the following command using the GCP CLI to determine which zones have GPUs available. Using this info you can select at least 2 zones for the GKE cluster to be deployed in and update the "gcp_zones" variable. This variable has NO default so this step has to be completed before running the script.

Run gcloud CLI command to get the zone list. Run the relevant command based on the GPU select.
```bash
gcloud compute accelerator-types list --filter="name=nvidia-tesla-a100"
gcloud compute accelerator-types list --filter="name=nvidia-h100-80gb"
```

### Step 3: Deploy Infrastructure

Run Terraform to provision cloud resources and generate deployment scripts.
```bash
terraform init
terraform plan
terraform apply
```

### Step 4: Install AI Defense

Run the combined installation script generated by Terraform.
```bash
bash script-ai-def-combined-install.sh
```

Or run individual scripts in sequence:
- Cluster connection script
- Cluster preparation script (GPU drivers, KServe, cert-manager)
- TLS certificate creation script
- Ingress controller script (kgateway)
- AI Defense installer script

## Supported Cloud Providers

| Provider | Kubernetes | GPU Instances | Ingress |
|----------|-----------|--------------|---------|
| AWS | EKS | g6e (L40S), p4d (A100), p5 (H100) | kgateway |
| Azure | AKS | NC A100 v4 (A100), NC H100 v5 (H100) | kgateway |
| GCP | GKE | a2 (A100), a3 (H100) | kgateway |

## GPU Model Selection

Set `gpu_model` to automatically select the correct instance type for your cloud provider:

| gpu_model | AWS Instance | Azure VM Size | GCP Machine Type |
|-----------|-------------|---------------|-----------------|
| `L40S` | `g6e.xlarge` (1x L40S 48GB) | **Not available** | **Not available** |
| `A100` | `p4d.24xlarge` (8x A100 40GB) | `Standard_NC24ads_A100_v4` (1x A100 80GB) | `a2-highgpu-1g` (1x A100 40GB) |
| `H100` | `p5.48xlarge` (8x H100 80GB) | `Standard_NC40ads_H100_v5` (1x H100 94GB) | `a3-highgpu-8g` (8x H100 80GB) |

> **Note:** L40S is only available on AWS. For Azure and GCP, use A100 or H100.
> You can override the auto-selected instance type using the provider-specific variables (`eks_gpu_instance_type`, `aks_gpu_vm_type`, `gke_gpu_machine_type`).

## Using Existing Infrastructure

This module supports deploying into pre-existing cloud resources instead of creating everything from scratch. This is useful when you have established networking, DNS, or resource groups that AI Defense must integrate with.

### Existing Azure Resource Group

By default, the module creates a new Azure Resource Group. To deploy into an existing one, set `use_existing_resource_group = true`. The module looks up the resource group by the `name_prefix` value (the resource group must already exist with the name `<name_prefix>-rg`).

```hcl
module "ai_defense_azure" {
  source = "../ai-defense-hybrid/terraform/cloud-providers/azure/ai-defense-connector/module"

  name_prefix                 = "ai-def"       # Must match existing RG name: ai-def-rg
  use_existing_resource_group = true

  # ... other variables
}
```

> **Note:** This variable only applies to Azure deployments. AWS and GCP do not use resource groups.

### Existing VPC / VNet

To deploy the Kubernetes cluster into a pre-existing VPC (AWS/GCP) or VNet (Azure), set `use_existing_network = true` and provide the network name. The module will look up the existing network and create new subnets within it for the cluster.

**AWS (EKS)**
```hcl
module "ai_defense_aws" {
  source = "../ai-defense-hybrid/terraform/cloud-providers/aws/ai-defense-connector/module"

  use_existing_network  = true
  existing_network_name = "my-existing-vpc"   # VPC name tag

  # ... other variables
}
```

**Azure (AKS)**
```hcl
module "ai_defense_azure" {
  source = "../ai-defense-hybrid/terraform/cloud-providers/azure/ai-defense-connector/module"

  use_existing_network  = true
  existing_network_name = "my-existing-vnet"  # VNet name

  # ... other variables
}
```

**GCP (GKE)**
```hcl
module "ai_defense_gcp" {
  source = "../ai-defense-hybrid/terraform/cloud-providers/gcp/ai-defense-connector/module"

  use_existing_network  = true
  existing_network_name = "my-existing-vpc"   # VPC network name

  # ... other variables
}
```

**What happens:**
- The module **does not** create a new VPC/VNet — it references the existing one by name.
- New **subnets** are still created within the existing network for the Kubernetes cluster and related services.
- NAT gateways, internet gateways, and route tables are provisioned as needed for the new subnets.

### Existing DNS Zone

To add DNS records to a pre-existing private DNS zone instead of creating a new one, set `use_existing_dns_zone = true`. The module will look up the zone by `dns_zone_name` and create the required A-record pointing to the ingress IP.

**AWS (Route 53)**
```hcl
module "ai_defense_aws" {
  source = "../ai-defense-hybrid/terraform/cloud-providers/aws/ai-defense-connector/module"

  use_existing_dns_zone = true
  dns_zone_name         = "gruveai.com"       # Must match existing hosted zone

  # ... other variables
}
```

**Azure (Private DNS)**
```hcl
module "ai_defense_azure" {
  source = "../ai-defense-hybrid/terraform/cloud-providers/azure/ai-defense-connector/module"

  use_existing_dns_zone            = true
  dns_zone_name                    = "gruveai.com"
  existing_dns_zone_resource_group = "dns-rg"  # RG containing the DNS zone

  # ... other variables
}
```

> **Azure only:** You must specify `existing_dns_zone_resource_group` — the resource group where the existing Private DNS Zone resides.

**GCP (Cloud DNS)**
```hcl
module "ai_defense_gcp" {
  source = "../ai-defense-hybrid/terraform/cloud-providers/gcp/ai-defense-connector/module"

  use_existing_dns_zone = true
  dns_zone_name         = "gruveai.com"       # Must match existing managed zone

  # ... other variables
}
```

**What happens:**
- The module **does not** create a new DNS zone — it references the existing one.
- A new **A-record** (`<dns_record_name>.<dns_zone_name>`) is created in the existing zone pointing to the `ingress_ip`.
- For AWS and Azure, the module associates the DNS zone with the new VPC/VNet so cluster workloads can resolve the record.

### Combining Multiple Existing Resources

You can combine any of these options. For example, deploying Azure into an existing resource group, VNet, and DNS zone:

```hcl
module "ai_defense_azure" {
  source = "../ai-defense-hybrid/terraform/cloud-providers/azure/ai-defense-connector/module"

  name_prefix = "ai-def"

  # Existing infrastructure
  use_existing_resource_group      = true
  use_existing_network             = true
  existing_network_name            = "prod-vnet"
  use_existing_dns_zone            = true
  dns_zone_name                    = "gruveai.com"
  existing_dns_zone_resource_group = "dns-rg"

  # ... other variables
}
```

## Module Structure

```
.
├── terraform-modules/       # AI Defense AND Shared infrastructure submodules (called internally)
│   ├── aws-modules/         # AWS/EKS module  → source = ".../terraform/cloud-providers/aws/ai-defense-connector/module"
│   ├── azure-modules/       # Azure/AKS module → source = ".../terraform/cloud-providers/azure/ai-defense-connector/module"
│   └── gcp-modules/         # GCP/GKE module  → source = ".../terraform/cloud-providers/gcp/ai-defense-connector/module"
├── terraform/cloud-providers/common/prerequisites/           # Pre-deployment requirements
│   ├── certificate/         # Custom TLS certificates (optional)
│   ├── key-files/           # SSH keys and credential files
│   └── aidef-install-script/ # Cisco AI Defense installer script (user-provided)
├── examples/                # Usage examples per provider
│   ├── aws/
│   ├── azure/
│   ├── gcp/
│   ├── azure-gcp/           # Multi-cloud example
│   └── all-providers/       # All three providers example
├── gv-k8-az-lab-ai-def-cisco/   # Original Azure deployment scripts
└── gv-k8-gcp-lab-ai-def-cisco/  # Original GCP deployment scripts
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| gpu_model | NVIDIA GPU model (L40S, A100, H100). L40S is AWS-only | string | "H100" | no |
| name_prefix | Name prefix for all resources | string | "ai-def" | no |
| vpc_cidr | CIDR range for the VPC/VNet | string | "10.200.0.0/16" | no |
| gpu_node_count | Number of GPU nodes | number | 4 | no |
| ingress_ip | Static private IP for ingress | string | "10.200.3.100" | no |
| dns_zone_name | DNS zone name | string | "gruveai.com" | no |
| dns_record_name | DNS A-record name | string | "aid-rte" | no |
| tags | Tags/labels for all resources | map(string) | {} | no |
| use_existing_resource_group | Use a pre-existing Azure Resource Group (Azure only) | bool | false | no |
| use_existing_network | Deploy into a pre-existing VPC/VNet (subnets still created) | bool | false | no |
| existing_network_name | Name of the existing VPC/VNet | string | "" | no |
| use_existing_dns_zone | Use a pre-existing DNS zone for records | bool | false | no |
| existing_dns_zone_resource_group | RG containing existing DNS zone (Azure only) | string | "" | no |
| use_custom_certificate | Use a custom TLS certificate from terraform/cloud-providers/common/prerequisites/certificate/ directory | bool | false | no |
| aidef_api_key | Deprecated compatibility input. API keys are supplied to generated install scripts at runtime with `APIKEY` or an interactive prompt. | string | "" | no |

Each provider module has its own `variables.tf` with provider-specific variables. See `terraform-modules/{aws,azure,gcp}-modules/ai-defense/variables.tf` for the complete list.

## Outputs

| Name | Description |
|------|-------------|
| cluster_name | Name of the deployed Kubernetes cluster |
| cluster_endpoint | Kubernetes API server endpoint |
| connect_command | CLI command to configure kubectl |
| vpc_id | ID of the created VPC/VNet |
| scripts_directory | Path to generated deployment scripts |
| combined_install_script | Path to the combined installation script |
| ingress_fqdn | FQDN for the AI Defense ingress endpoint |

## Required Cloud Permissions

The identity running Terraform (IAM user, service principal, or service account) must have sufficient permissions to create and manage the resources deployed by each provider module. Below is a breakdown per cloud provider.

### AWS (EKS)

**Resources created:** VPC, subnets, internet gateway, NAT gateways, elastic IPs, route tables, security groups, EKS cluster, EKS node group, IAM roles and policy attachments, OIDC provider, Route 53 private hosted zone, and DNS records.

#### Recommended: Managed Policies

The simplest approach is to attach these AWS managed policies to the Terraform IAM user or role:

| AWS Managed Policy | Purpose |
|---|---|
| `AmazonEKSClusterPolicy` | EKS cluster management |
| `AmazonEKSServicePolicy` | EKS service-linked operations |
| `AmazonVPCFullAccess` | VPC, subnets, route tables, NAT, internet gateways, elastic IPs |
| `AmazonRoute53FullAccess` | DNS hosted zones and records |
| `IAMFullAccess` | IAM roles, policy attachments, OIDC providers |

#### Least-Privilege: Granular IAM Permissions

For a least-privilege approach, the Terraform identity requires these permissions:

**EKS**
- `eks:CreateCluster`, `eks:DeleteCluster`, `eks:DescribeCluster`, `eks:UpdateClusterConfig`, `eks:UpdateClusterVersion`, `eks:TagResource`
- `eks:CreateNodegroup`, `eks:DeleteNodegroup`, `eks:DescribeNodegroup`, `eks:UpdateNodegroupConfig`

**VPC & Networking**
- `ec2:CreateVpc`, `ec2:DeleteVpc`, `ec2:DescribeVpcs`, `ec2:ModifyVpcAttribute`, `ec2:AssociateVpcCidrBlock`, `ec2:DisassociateVpcCidrBlock`
- `ec2:CreateSubnet`, `ec2:DeleteSubnet`, `ec2:DescribeSubnets`
- `ec2:CreateInternetGateway`, `ec2:DeleteInternetGateway`, `ec2:AttachInternetGateway`, `ec2:DetachInternetGateway`, `ec2:DescribeInternetGateways`
- `ec2:CreateNatGateway`, `ec2:DeleteNatGateway`, `ec2:DescribeNatGateways`
- `ec2:AllocateAddress`, `ec2:ReleaseAddress`, `ec2:DescribeAddresses`
- `ec2:CreateRouteTable`, `ec2:DeleteRouteTable`, `ec2:DescribeRouteTables`, `ec2:AssociateRouteTable`, `ec2:DisassociateRouteTable`, `ec2:CreateRoute`, `ec2:DeleteRoute`
- `ec2:DescribeAvailabilityZones`

**Security Groups**
- `ec2:CreateSecurityGroup`, `ec2:DeleteSecurityGroup`, `ec2:DescribeSecurityGroups`
- `ec2:AuthorizeSecurityGroupIngress`, `ec2:RevokeSecurityGroupIngress`
- `ec2:AuthorizeSecurityGroupEgress`, `ec2:RevokeSecurityGroupEgress`

**IAM**
- `iam:CreateRole`, `iam:DeleteRole`, `iam:GetRole`, `iam:PassRole`, `iam:TagRole`
- `iam:AttachRolePolicy`, `iam:DetachRolePolicy`, `iam:ListAttachedRolePolicies`
- `iam:CreateOpenIDConnectProvider`, `iam:DeleteOpenIDConnectProvider`, `iam:GetOpenIDConnectProvider`

**Route 53 DNS**
- `route53:CreateHostedZone`, `route53:DeleteHostedZone`, `route53:GetHostedZone`, `route53:ListHostedZones`
- `route53:ChangeResourceRecordSets`, `route53:ListResourceRecordSets`
- `route53:AssociateVPCWithHostedZone`, `route53:DisassociateVPCFromHostedZone`

**General**
- `ec2:CreateTags`, `ec2:DescribeTags`

---

### Azure (AKS)

**Resources created:** Resource group, virtual network, subnets, route tables, network security groups, NSG-to-subnet associations, private DNS zone, DNS A-record, VNet-DNS link, AKS cluster, user-assigned managed identity, role assignments, and SSH key generation.

#### Recommended: Built-in Roles

Assign these built-in Azure roles to the Terraform service principal at the **subscription** or **resource group** scope:

| Azure Built-in Role | Scope | Purpose |
|---|---|---|
| `Contributor` | Resource Group | Create and manage all resource types (VNet, AKS, DNS, NSGs, identities) |
| `User Access Administrator` | Resource Group | Create role assignments (required for managed identity RBAC bindings) |

> **Note:** `Contributor` alone is not sufficient because it cannot create role assignments. You must also assign `User Access Administrator` or use a custom role that includes `Microsoft.Authorization/roleAssignments/write`.

#### Least-Privilege: Granular Resource Provider Permissions

For a least-privilege approach, the Terraform service principal needs the following `Actions`:

**Resource Group**
- `Microsoft.Resources/subscriptions/resourceGroups/read`
- `Microsoft.Resources/subscriptions/resourceGroups/write`
- `Microsoft.Resources/subscriptions/resourceGroups/delete`

**Virtual Network & Subnets**
- `Microsoft.Network/virtualNetworks/read`, `write`, `delete`
- `Microsoft.Network/virtualNetworks/subnets/read`, `write`, `delete`, `join/action`

**Route Tables & Routes**
- `Microsoft.Network/routeTables/read`, `write`, `delete`
- `Microsoft.Network/routeTables/join/action`
- `Microsoft.Network/routeTables/routes/read`, `write`, `delete`

**Network Security Groups**
- `Microsoft.Network/networkSecurityGroups/read`, `write`, `delete`
- `Microsoft.Network/networkSecurityGroups/join/action`
- `Microsoft.Network/networkSecurityGroups/securityRules/read`, `write`, `delete`

**Private DNS**
- `Microsoft.Network/privateDnsZones/read`, `write`, `delete`
- `Microsoft.Network/privateDnsZones/A/read`, `write`, `delete`
- `Microsoft.Network/privateDnsZones/virtualNetworkLinks/read`, `write`, `delete`

**AKS**
- `Microsoft.ContainerService/managedClusters/read`, `write`, `delete`
- `Microsoft.ContainerService/managedClusters/listClusterUserCredential/action`

**Managed Identity**
- `Microsoft.ManagedIdentity/userAssignedIdentities/read`, `write`, `delete`

**Role Assignments (RBAC)**
- `Microsoft.Authorization/roleAssignments/read`, `write`, `delete`
- `Microsoft.Authorization/roleDefinitions/read`

**SSH Keys (if using existing)**
- `Microsoft.Compute/sshPublicKeys/read`

---

### GCP (GKE)

**Resources created:** VPC network, subnets (with secondary ranges for pods/services), Cloud Router, Cloud NAT, firewall rules, GKE private cluster, GPU node pool, service account, IAM role bindings, Cloud DNS managed zone, and DNS A-record.

#### Recommended: Predefined Roles

Assign these predefined GCP roles to the Terraform service account at the **project** level:

| GCP Predefined Role | Purpose |
|---|---|
| `roles/container.admin` | Create and manage GKE clusters and node pools |
| `roles/compute.networkAdmin` | Create and manage VPC networks, subnets, Cloud Router, Cloud NAT |
| `roles/compute.securityAdmin` | Create and manage firewall rules |
| `roles/dns.admin` | Create and manage Cloud DNS zones and records |
| `roles/iam.serviceAccountAdmin` | Create and manage service accounts |
| `roles/resourcemanager.projectIamAdmin` | Assign IAM roles to service accounts at the project level |

#### Node Pool Service Account Roles

The module also creates a dedicated GKE node service account and binds these roles to it. The Terraform identity must have `roles/resourcemanager.projectIamAdmin` to create these bindings:

| GCP Predefined Role | Bound To | Purpose |
|---|---|---|
| `roles/logging.logWriter` | Node service account | Write cluster logs to Cloud Logging |
| `roles/monitoring.metricWriter` | Node service account | Write metrics to Cloud Monitoring |
| `roles/monitoring.viewer` | Node service account | Read monitoring dashboards |
| `roles/artifactregistry.reader` | Node service account | Pull container images from Artifact Registry |
| `roles/storage.objectViewer` | Node service account | Read objects from Cloud Storage (container images) |

#### AI Defense Workload Identity Roles

The generated `script-gke-ai-def-identity.sh` creates the AI Defense workload service account with telemetry-write roles only: `roles/logging.logWriter`, `roles/monitoring.metricWriter`, and `roles/cloudtrace.agent`. If a deployment requires additional reviewed permissions, set `AIDEF_GCP_IAM_ROLES` to a space-separated role list before running the script.

#### Least-Privilege: Granular API Permissions

For a custom role instead of predefined roles, the Terraform service account needs:

**GKE**
- `container.clusters.create`, `container.clusters.delete`, `container.clusters.get`, `container.clusters.update`
- `container.nodePool.create`, `container.nodePool.delete`, `container.nodePool.get`, `container.nodePool.update`
- `container.operations.get`, `container.operations.list`

**VPC & Networking**
- `compute.networks.create`, `compute.networks.delete`, `compute.networks.get`
- `compute.subnetworks.create`, `compute.subnetworks.delete`, `compute.subnetworks.get`, `compute.subnetworks.use`
- `compute.routers.create`, `compute.routers.delete`, `compute.routers.get`, `compute.routers.update`

**Cloud NAT**
- `compute.routers.update` (Cloud NAT is configured on routers)

**Firewall**
- `compute.firewalls.create`, `compute.firewalls.delete`, `compute.firewalls.get`, `compute.firewalls.update`

**Cloud DNS**
- `dns.managedZones.create`, `dns.managedZones.delete`, `dns.managedZones.get`
- `dns.resourceRecordSets.create`, `dns.resourceRecordSets.delete`, `dns.resourceRecordSets.get`, `dns.resourceRecordSets.update`

**IAM & Service Accounts**
- `iam.serviceAccounts.create`, `iam.serviceAccounts.delete`, `iam.serviceAccounts.get`
- `resourcemanager.projects.getIamPolicy`, `resourcemanager.projects.setIamPolicy`

---

### Permissions Summary

| | AWS | Azure | GCP |
|---|---|---|---|
| **Simplest approach** | Attach `AmazonEKSClusterPolicy`, `AmazonVPCFullAccess`, `AmazonRoute53FullAccess`, `IAMFullAccess` | Assign `Contributor` + `User Access Administrator` on the resource group | Assign `roles/container.admin`, `roles/compute.networkAdmin`, `roles/compute.securityAdmin`, `roles/dns.admin`, `roles/iam.serviceAccountAdmin`, `roles/resourcemanager.projectIamAdmin` |
| **Scope** | IAM user or role | Service principal at resource group or subscription | Service account at project level |
| **Existing infra reduces scope** | Skip VPC/Route 53 permissions if using existing resources | Skip VNet/DNS permissions if using existing resources | Skip VPC/DNS permissions if using existing resources |

> **Tip:** If you use the `use_existing_network` or `use_existing_dns_zone` flags, the corresponding networking or DNS permissions are not required — only read access to the existing resources is needed.

## Examples

- [AWS/EKS Deployment](terraform/cloud-providers/aws/ai-defense-connector/examples/main/)
- [Azure/AKS Deployment](terraform/cloud-providers/azure/ai-defense-connector/examples/main/)
- [GCP/GKE Deployment](terraform/cloud-providers/gcp/ai-defense-connector/examples/main/)
