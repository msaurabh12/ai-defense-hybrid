# Cisco AI Defense Hybrid Connector - GCP/GKE Submodule

Provisions all GCP infrastructure required to run the Cisco AI Defense
Hybrid Connector on a private GKE cluster with GPU-accelerated nodes.

## What This Module Creates

| Resource | Description |
|----------|-------------|
| `google_container_cluster` | Private GKE cluster with VPC-native networking and Workload Identity |
| `google_container_node_pool` | GPU node pool (NVIDIA A100/H100, GKE-managed drivers) |
| `google_service_account` | GKE node SA with least-privilege IAM roles |
| `google_project_iam_member` x5 | Logging, monitoring, artifact registry, and storage roles |
| `module.vpc_1` | VPC with 3 public + 3 private subnets, Cloud NAT, GKE secondary ranges |
| `google_compute_firewall` x4 | Internal, health-check, master-to-nodes, deny-internet rules |
| `google_dns_record_set` | Cloud DNS A-record pointing ingress FQDN to the static LB IP |
| `local_file` x12 | Deployment scripts and config files written to `scripts/gcp/` |

## Directory Structure

```
terraform/cloud-providers/gcp/ai-defense-connector/module
├── main.tf           - GKE cluster and GPU node pool
├── network.tf        - VPC module call
├── identity.tf       - Service account and IAM roles
├── dns.tf            - Cloud DNS A-record
├── security.tf       - Firewall rules
├── scripts.tf        - local_file resources for all scripts
├── variables.tf      - All input variables
├── outputs.tf        - All outputs
├── templates/
│   ├── script-gke-connect.sh.tftpl           - gcloud get-credentials
│   ├── script-gke-ai-def-kgw.sh.tftpl        - kgateway + cert-manager setup
│   ├── script-gke-ai-def-combined.sh.tftpl   - orchestrates all steps
│   └── otel-collector-values-gcp.yaml.tftpl  - OTel Helm values (project injected)
└── files/
    ├── script-gke-ai-def-cluster-prep.sh     - GPU verify + KServe install
    ├── script-gke-ai-def-identity.sh          - Workload Identity binding
    ├── script-gke-ai-def-install.sh           - AI Defense installer
    ├── script-gke-gcp-monitoring.sh           - OTel collector Helm install
    ├── script-gke-validate-cluster-prep.sh    - GPU node validation
    ├── aid-kserve-values.yaml                 - KServe Helm values
    ├── gke-ingress-kgw-config.yaml            - Gateway + HTTPRoute manifests
    └── gke-nvidia-gpu-operator-quota.yaml     - ResourceQuota + PriorityClass
```

## Usage

```hcl
module "gcp" {
  source = "./terraform/cloud-providers/gcp/ai-defense-connector/module"

  # Common variables
  name_prefix        = "aid-hybrid"
  vpc_cidr           = "10.200.0.0/16"
  subnet_netmask     = 24
  gpu_node_pool_name = "ai-def-gpu-pool"
  gpu_node_count     = 2
  admin_username     = "ubuntu"
  ingress_ip         = "10.200.3.100"
  dns_zone_name      = "gruveai.com"
  dns_record_name    = "aid-rte-gke"
  dns_record_ttl     = 300
  tags = {
    environment = "production"
    team        = "ai-defense"
  }

  # GCP-specific variables
  gcp_project             = "my-gcp-project-id"
  gcp_region              = "us-central1"
  gcp_ssh_public_key_file = "~/.ssh/id_rsa.pub"
  gpu_model               = "H100"  # Auto-selects: A100→a2-highgpu-1g, H100→a3-highgpu-8g
  gke_master_authorized_cidrs = [
    { cidr = "10.0.0.0/8",  name = "corporate-vpn" },
    { cidr = "203.0.113.0/24", name = "ops-bastion" },
  ]
  gke_pods_secondary_range_name     = "gke-pods"
  gke_services_secondary_range_name = "gke-services"
}
```

## Input Variables

### Common Variables

| Name | Type | Description |
|------|------|-------------|
| `name_prefix` | `string` | Name prefix applied to all resources. |
| `vpc_cidr` | `string` | CIDR range for the GCP VPC (e.g., `10.200.0.0/16`). |
| `subnet_netmask` | `number` | Subnet netmask carved from the VPC CIDR (e.g., `24`). |
| `gpu_node_pool_name` | `string` | Name of the GKE GPU node pool. |
| `gpu_node_count` | `number` | Number of GPU nodes in the pool. |
| `admin_username` | `string` | SSH username for GKE node access. |
| `ingress_ip` | `string` | Static private IP for the kgateway internal LB. |
| `dns_zone_name` | `string` | Cloud DNS zone name (e.g., `gruveai.com`). |
| `dns_record_name` | `string` | Relative A-record name (e.g., `aid-rte-gke`). |
| `dns_record_ttl` | `number` | DNS A-record TTL in seconds. |
| `tags` | `map(string)` | Labels applied to all GCP resources. |

### GCP-Specific Variables

| Name | Type | Description |
|------|------|-------------|
| `gcp_project` | `string` | GCP Project ID. |
| `gcp_region` | `string` | GCP region (e.g., `us-central1`). |
| `gcp_ssh_public_key_file` | `string` | Path to SSH public key file for node access. |
| `gpu_model` | `string` | NVIDIA GPU model (A100, H100). Auto-selects machine type and accelerator. |
| `gke_gpu_machine_type` | `string` | Override machine type. Leave empty for gpu_model auto-selection. |
| `gke_gpu_accelerator_type` | `string` | Override GKE accelerator type. Leave empty for gpu_model auto-selection. |
| `gke_gpu_accelerator_count` | `number` | Override GPU count per node. Set to 0 for gpu_model auto-selection. |
| `gke_master_authorized_cidrs` | `list(object({cidr, name}))` | CIDR blocks allowed to reach the GKE API server. |
| `gke_pods_secondary_range_name` | `string` | Secondary range name for GKE pods. |
| `gke_services_secondary_range_name` | `string` | Secondary range name for GKE services. |
| `dns_managed_zone_resource_name` | `string` | Cloud DNS managed zone resource name. Defaults to `aid-hybrid-internal`. |

## Outputs

| Name | Sensitive | Description |
|------|-----------|-------------|
| `cluster_name` | No | GKE cluster name. |
| `cluster_endpoint` | Yes | GKE API server endpoint. |
| `cluster_ca_certificate` | Yes | Base64-encoded cluster CA certificate. |
| `connect_command` | No | `gcloud` command to configure kubectl. |
| `vpc_id` | No | VPC network ID. |
| `scripts_directory` | No | Path to generated scripts directory. |
| `combined_install_script` | No | Path to the combined installation script. |
| `ingress_fqdn` | No | Fully qualified domain name for the AI Defense ingress. |
| `cluster_location` | No | GCP region of the cluster. |
| `node_pool_name` | No | Name of the GPU node pool. |
| `gke_node_service_account_email` | No | GKE node service account email. |
| `vpc_self_link` | No | VPC network self-link URL. |
| `vpc_subnet_cidrs` | No | Calculated subnet CIDR blocks. |

## Post-Apply Deployment Steps

After `terraform apply` completes, run the following scripts from the
`scripts/gcp/` directory in order:

```bash
cd scripts/gcp/

# 1. Configure kubectl
bash script-gke-connect.sh

# 2. Label and validate GPU nodes
bash script-gke-ai-def-cluster-prep.sh

# 3. Set up Workload Identity
bash script-gke-ai-def-identity.sh

# 4. Install kgateway ingress
bash script-gke-ai-def-kgw.sh

# 5. Install OTel monitoring
bash script-gke-gcp-monitoring.sh

# 6. Install AI Defense (export APIKEY first or enter it when prompted)
bash script-gke-ai-def-install.sh

# 7. Validate GPU resources
bash script-gke-validate-cluster-prep.sh
```

Or run all steps at once:

```bash
bash scripts/gcp/script-gke-ai-def-combined.sh
```

## Prerequisites

- GCP project with the following APIs enabled:
  - `container.googleapis.com`
  - `dns.googleapis.com`
  - `compute.googleapis.com`
  - `iam.googleapis.com`
  - `artifactregistry.googleapis.com`
- Cloud DNS managed zone already created (matching `dns_managed_zone_resource_name`)
- GPU quota approved for the target region (`NVIDIA_A100_GPUS` or `NVIDIA_H100_GPUS` depending on gpu_model)
- SSH public key available at the path specified by `gcp_ssh_public_key_file`
- TLS certificate and key placed at `scripts/gcp/key-files/` before running kgateway script

## Network Design

The VPC is created with a `/16` base CIDR (default `10.200.0.0/16`) subdivided
into six `/24` subnets by the VPC module:

| Index | Name | Type | Purpose |
|-------|------|------|---------|
| 0 | `*-pub-sub-1` | Public | Test instances, bastion |
| 1 | `*-pub-sub-2` | Public | Reserved |
| 2 | `*-pub-sub-3` | Public | Reserved |
| 3 | `*-priv-sub-1` | Private | GKE nodes (pods: `10.201.0.0/16`, services: `10.202.0.0/16`) |
| 4 | `*-priv-sub-2` | Private | Reserved |
| 5 | `*-priv-sub-3` | Private | Reserved |

Cloud NAT provides outbound internet access from private subnets.
The GKE control plane uses `172.16.0.0/28` as its master CIDR.
