# Azure/AKS Submodule - Cisco AI Defense Hybrid Connector

This submodule deploys the Cisco AI Defense Hybrid Connector infrastructure on Microsoft Azure using Azure Kubernetes Service (AKS) with kgateway (Kubernetes Gateway API) for ingress and Azure Monitor for observability.

## Resources Created

| Resource | Description |
|---|---|
| `azurerm_kubernetes_cluster` | AKS cluster with GPU node pool (UserAssigned identity) |
| `azurerm_user_assigned_identity` | Managed identity attached to the AKS cluster |
| `azurerm_role_assignment` | Contributor role on the resource group for the managed identity |
| `azurerm_virtual_network` | VNet with one public and two private subnets (via child module) |
| `azurerm_resource_group` | Resource group containing all AI Defense resources (created or existing, via child module) |
| `azurerm_private_dns_zone` | Private DNS zone for AI Defense service resolution |
| `azurerm_private_dns_a_record` | A-record pointing the ingress FQDN at the static ingress IP |
| `azurerm_private_dns_zone_virtual_network_link` | DNS zone link to the AKS VNet |
| `azurerm_network_security_group` (x2) | NSGs for the AKS node subnet and the ingress subnet |
| `azurerm_route` (x4) | Route table entries: VnetLocal + Internet for public subnet, VnetLocal for private subnets |
| `local_file` (x12) | Generated deployment scripts, kgateway config, OTel values, and Helm values files |

## Usage

This submodule is called from the root module when `var.cloud_provider == "azure"`. Do not instantiate it directly with provider blocks; the root module configures the `azurerm` provider.

```hcl
module "azure" {
  source = "./terraform/cloud-providers/azure/ai-defense-connector/module"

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

  azure_region                     = "eastus"
  azure_subscription_id            = "<subscription-id>"
  azure_resource_group_name        = "AI-Def-RG-1"
  azure_ssh_key_name               = "<pre-existing-ssh-key-name>"
  azure_user_managed_identity_name = "aidefcluster"
  gpu_model                        = "H100"  # Auto-selects: A100->Standard_NC24ads_A100_v4, H100->Standard_NC40ads_H100_v5

  # Optional: use a pre-existing Resource Group
  # use_existing_resource_group = true
}
```

## Existing Resource Group

To deploy into a pre-existing Azure Resource Group, set `use_existing_resource_group = true` and provide the name of the existing resource group via `azure_resource_group_name`. The module will perform a data source lookup instead of creating a new resource group. All other resources (VNet, AKS cluster, DNS zone, etc.) will be deployed within the existing resource group.

## Prerequisites

- A pre-existing Azure SSH public key resource (referenced by `azure_ssh_key_name`) in the target resource group region.
- The `azurerm` provider configured at the root module level with a valid `subscription_id`.
- The `random` and `local` providers configured at the root module level.

## Ingress

This module uses kgateway (Kubernetes Gateway API) as the ingress controller, consistent with the AWS/EKS and GCP/GKE submodules. The kgateway service is patched with Azure-specific annotations to provision an internal Azure Load Balancer:

```
service.beta.kubernetes.io/azure-load-balancer-internal: "true"
service.beta.kubernetes.io/azure-load-balancer-ipv4: "<ingress_ip>"
```

## Monitoring

The monitoring script sets up the Azure observability stack:

- **Log Analytics Workspace** for container logs
- **Azure Monitor Workspace** for Prometheus metrics
- **Application Insights** for distributed traces
- **OpenTelemetry Collector** deployed via Helm with the `azuremonitor` exporter

The OTel Collector values template (`otel-collector-values-azure.tpl`) is rendered at runtime by `envsubst` using the Application Insights connection string.

## Generated Scripts

After `terraform apply`, the following files are written to `<root>/scripts/azure/`:

| File | Description |
|---|---|
| `script-aks-connect.sh` | Runs `az aks get-credentials` to configure kubectl |
| `script-aks-ai-def-cluster-prep.sh` | Labels nodes, installs NVIDIA GPU Operator, Cert Manager, and KServe |
| `script-aks-ai-def-create-cert.sh` | Generates a self-signed TLS certificate for the ingress endpoint |
| `script-aks-ai-def-kgw.sh` | Installs kgateway, cert-manager, TLS secret, and Gateway/HTTPRoute config |
| `script-aks-ai-def-install.sh` | Runs the Cisco AI Defense Hybrid Connector installation script |
| `script-aks-ai-def-monitor.sh` | Creates Azure Monitor resources and installs the OTel Collector |
| `script-aks-ai-def-combined.sh` | Runs all six steps above in sequence |
| `aks-ingress-kgw-config.yaml` | Gateway and HTTPRoute manifests for AI Defense routing |
| `aid-kserve-values.yaml` | Helm values for KServe (RawDeployment mode, no gateway) |
| `aid-nvidia-operator-values.yaml` | Helm values for the NVIDIA GPU Operator |
| `otel-collector-values-azure.tpl` | OTel Collector Helm values (rendered at runtime with App Insights connection string) |

Run the combined script after apply:

```bash
bash scripts/azure/script-aks-ai-def-combined.sh
```

## Inputs

See `variables.tf` for the full list of inputs with types and descriptions.

## Outputs

| Output | Description | Sensitive |
|---|---|---|
| `cluster_name` | AKS cluster name | No |
| `cluster_endpoint` | AKS API server host | Yes |
| `cluster_ca_certificate` | Base64-encoded cluster CA certificate | Yes |
| `connect_command` | `az aks get-credentials` command string | No |
| `vpc_id` | Azure VNet ID | No |
| `scripts_directory` | Path to generated scripts directory | No |
| `combined_install_script` | Path to the combined install script | No |
| `ingress_fqdn` | `<dns_record_name>.<dns_zone_name>` | No |
| `client_certificate` | kube_config client certificate | Yes |
| `client_key` | kube_config client key | Yes |
| `cluster_password` | kube_config cluster password | Yes |
| `cluster_username` | kube_config cluster username | Yes |
| `kube_config` | Raw kubeconfig file content | Yes |
