# AKS + VNet + NSGs + Private DNS + UAMI (Terraform) for Cisco AI Defense

This Terraform stack builds an **Azure Kubernetes Service (AKS)** cluster with GPU nodes, a **hub-style virtual network** with public/private subnets, **route tables**, **NSGs**, a **private DNS zone** and A-record, plus a **User-Assigned Managed Identity (UAMI)** and its **role assignment**. It also imports an **existing Azure SSH public key**, exposes kubeconfig details as outputs, **and generates helper shell/YAML files** for TLS and NGINX Ingress setup.

> **Project defaults** (edit as needed):
>
> * Location: `eastus`
> * Resource Group: `AI-Def-GV-RG-1`
> * VNet CIDR: `10.200.0.0/16`
> * AKS default pool: `aidefnp1`, `node_count = 4`, `vm_size = Standard_NC24ads_A100_v4` (GPU)
> * UAMI name: `aidefcluster`
> * Private DNS zone: `gruveai.com`; A record `aid-rte-azure -> 10.200.5.100`
> * Linux admin user: `azureadmin`
> * Imported SSH public key name: `AI-Def-Test` (must already exist in the RG)
> * **Generated scripts/files**:
>
>   * `script-aks-ai-def-create-cert.sh` (creates self-signed TLS certs under `./key-files/`)
>   * `script-aks-ai-def-nginx.sh` (deploys NGINX Ingress with **internal** LB and secrets)
>   * `ai-def-prereq-scripts/aks-ingress-nginx-config.yaml` (Ingress manifest)
>   * `script-aks-connect.sh` (credentials helper; content provided at apply time)

---

## What gets created (per configured variable defaults)

* **Resource Group**: `AI-Def-GV-RG-1`
* **Virtual Network**: `AI-Def-GV-VN-1` (`10.200.0.0/16`)

  * **Subnets**

    * Public: `AI-Def-GV-VN-1-Pub-Sub-1` (`10.200.0.0/24`)
    * Private: `AI-Def-GV-VN-1-Priv-Sub-1` (`10.200.1.0/24`)
    * Private: `AI-Def-GV-VN-1-Priv-Sub-2` (`10.200.2.0/24`)
  * **Route Tables** and associations for each subnet
  * **Routes**: local VNet routes for private subnets and Internet route for public subnet
* **NSGs**

  * `AI-Def-GV-aks-node-nsg` (applied to AKS subnet)
  * `AI-Def-GV-priv-apgw-nsg` (applied to private subnet 2)
* **AKS Cluster** `azurerm_kubernetes_cluster.ai_def_cluster`

  * RBAC enabled; `sku_tier = Free`; `node_os_upgrade_channel = NodeImage`
  * Default node pool `aidefnp1` with **A100** GPUs (`Standard_NC24ads_A100_v4`), count `4`
  * Linux profile user `azureadmin` with imported SSH key
  * UAMI attached for control-plane/cluster identity and a kubelet UAI reference
* **Managed Identity**

  * User-assigned MI: `aidefcluster`
  * **Role assignment**: `Contributor` at the configured scope (created by Terraform)
* **Private DNS**

  * Zone: `gruveai.com`
  * A record: `aid-rte-azure` -> `10.200.5.100`
  * VNet link to `AI-Def-GV-VN-1`
* **Randomized names**

  * `random_pet` resources set AKS name & DNS prefix with a stable, human-readable suffix
* **Local helper files (via `local_file`)**

  * `script-aks-ai-def-create-cert.sh`
  * `script-aks-ai-def-nginx.sh`
  * `ai-def-prereq-scripts/aks-ingress-nginx-config.yaml`
  * `script-aks-connect.sh`
* **Outputs** (sensitive): kubeconfig, cluster CA, client cert/key, host, admin/user creds, AKS name

> **Tags** applied include: `Project = Cisco-AI-Def-Azure-Lab-GV`, `Deployed By = Rohan Antony`, `Git Repo = https://bitbucket.org/svcloud/gv-k8-az-lab-ai-def-1/src/main/`.

---

## Prerequisites

* **Azure subscription** with the following **provider registrations** (owner typically auto-registers):

  * `Microsoft.ContainerService`, `Microsoft.Network`, `Microsoft.Compute`, `Microsoft.ManagedIdentity`, `Microsoft.Resources`, `Microsoft.PrivateDns`
  * Update Terraform tfvars files with the appropriate subscription ID.
* **Permissions**

  * To **create role assignments**, your account (or the service principal) needs **Owner** or **User Access Administrator** at the target **scope** (subscription or RG). *Contributor* alone is **not** sufficient for RBAC assignments.
* **Quotas & SKUs**

  * Ensure quota for `Standard_NC24ads_A100_v4` in `eastus` (or adjust `vm_size`). GPU nodes are high cost and quota-gated.
* **Existing Azure SSH Public Key** resource in RG `AI-Def-GV-RG-1` named `AI-Def-Test` (or change the data source to match your key).
* **CLI tooling**

  * Terraform v1.6+
  * Azure CLI (`az`), `kubectl`, and `helm`

---

## Quick start

1. **Login & select subscription**

   ```bash
   az login
   az account set --subscription "<SUBSCRIPTION_ID_OR_NAME>"
   ```

2. **Clone / open this directory** and review variables (or module inputs) for:

   * `location`, `resource_group_name`, `vnet_cidr`, `subnet_cidrs`
   * `aks_node_count`, `aks_vm_size`, `linux_admin_username`
   * `ssh_public_key_resource_group`, `ssh_public_key_name`
   * `private_dns_zone_name`, `private_dns_a_record`
   * `ai_def_ingress_private_ip` - IP utilized by AI Defense Ingress. The AI Defense GW and API will be reachable via an internal LB with this IP. The IP choosen should follow the following rules:
       * Be within the AKS subnet's address range
       * Not be already in use by another resource
       * Not be in the reserved range (first 4 and last 1 IP in each subnet)

3. **Create a `terraform.tfvars`** (example):

   ```hcl
   location                                 = "eastus"
   resource_group_name                      = "AI-Def-GV-RG-1"
   vnet_cidr                                = "10.200.0.0/16"
   aks_node_count                           = 4
   aks_vm_size                              = "Standard_NC40ads_H100_v5"
   linux_admin_username                     = "azureadmin"
   ssh_public_key_rg                        = "AI-Def-GV-RG-1"
   ssh_public_key_name                      = "AI-Def-Test"
   private_dns_zone_name                    = "gruveai.com"
   private_dns_a_record                     = "aid-rte-azure"
   ai_def_ingress_private_ip                = "10.200.3.100"
   ai_def_azure_user_managed_identity_name  = "aidefcluster"
   ai_def_cluster_access_ips                = []
   allowed_ingress_ip_ranges                = []
   ```

4. **Init, plan, and apply**

   ```bash
   terraform init
   terraform plan -out tfplan
   terraform apply tfplan
   ```

> **Note:** The AKS cluster name and DNS prefix are generated with `random_pet` and will be visible after apply via `terraform output`.

---

## Post-apply: generated helper scripts & ingress setup

Terraform writes several local files with `0777` permissions so you can quickly use them stand up the requirement needed for AI Defense. **Run from the Terraform working directory.**

### 1) Configure AI Defense Pre-requisites

```bash
bash script-aks-ai-def-cluster-prep.sh
```

This does the following:

* connects you to the AKS cluster via Azure CLI
* produces `key-files/aid-rte-onprem.key`
* produces `key-files/aid-rte-onprem.crt`
* Installs the relevant AI Defense Prerquisites on the AKS Cluster

> The certificate CN/SAN targets `aid-rte-azure.gruveai.com` and IP `10.200.5.100` per the script.

### 2) Install AI Defense Hybrid Connector
Once the prerequisites have been added then in install script can be run. First edit the script to include the API Key extracted from the AI Defense GUI for the Hybrid Connector Deployment

```bash
#!/usr/bin/env bash

export APIKEY=<Insert AI Def Hybrid Connector API Key>

```
Export the AI Defense Install script from the AI Def GUI and place it into the "ai-def-prereq-scripts" folder in this directory.

Run the below command to install AI Def

```bash
bash script-aks-ai-def-install.sh

```

### 2) Install AI Defense Ingress
Once the AI Defense Connector has been deployed, the ingress can be configured to allow AI Defense Runtime Protection via Gateway and API to function. The IP and URL utilized by this ingress were defined using the following variables in terraform: `private_dns_zone_name`, `private_dns_a_record`, `ai_def_ingress_private_ip`

Run the below command to configure AI Def Ingress.

```bash
bash script-aks-ai-def-kgw.sh

```

## Customization hints

* **Switch to non-GPU nodes**: set `aks_vm_size = "Standard_D4s_v5"` (or other), and adjust `node_count`.
* **Private cluster**: flip `private_cluster_enabled = true` and provide private DNS plumbing as required.
* **Workload Identity / OIDC**: set `workload_identity_enabled = true` and enable the cluster OIDC issuer; create federated identities per workload.
* **NSG rules**: Extend/lock down NSGs as needed for AKS (API server, node ports, health probes). Current rules allow Azure LB and VNet flows; Internet inbound is denied on the private NSG.
* **Ingress**: If you prefer AGIC (Application Gateway Ingress Controller), replace NGINX steps and ensure NSGs allow required probes/ports.

---

## Troubleshooting

* **RBAC: cannot create role assignment**

  * Error like *"insufficient privileges"*: ensure the deployer has **Owner** or **User Access Administrator** at the target scope.

* **Provider not registered**

  * Run `az provider register -n Microsoft.ContainerService` (and others listed above). Check with `az provider show -n <name> -o table`.

* **Quota / SKU not available**

  * Request quota for `Standard_NC24ads_A100_v4` in `eastus` or pick another size/region.

* **DNS resolution issues to `aid-rte-azure.gruveai.com`**

  * Ensure the **VNet link** to the private DNS zone is `Succeeded`, and your VMs/Pods use Azure-provided DNS.

* **`kubectl` cannot connect**

  * Rebuild kubeconfig via outputs or `az aks get-credentials`; confirm your IP is allowed if API server has IP restrictions (not configured by default here).

---

## Cost & safety

* **GPU nodes are expensive**. At 4 × `Standard_NC24ads_A100_v4`, costs can be very high. Adjust before applying.
* Never commit **sensitive outputs** (kubeconfig, certs) to version control.
* Generated scripts are created with `0777` perms for convenience; consider tightening perms after initial setup.

---

## Clean up

```bash
terraform destroy
```

This removes all resources created by this stack (subject to locks/dependencies). Confirm there are no externally-attached resources (e.g., peering, public IPs) before destroying.

---

## High-level architecture (Based on Variable Defaults)

```
Subscription
└─ Resource Group: AI-Def-GV-RG-1
   ├─ VNet: AI-Def-GV-VN-1 (10.200.0.0/16)
   │  ├─ Subnet: Pub-Sub-1 (10.200.0.0/24) ── RT: ...-Pub-Sub-1-RT (0.0.0.0/0 -> Internet)
   │  ├─ Subnet: Priv-Sub-1 (10.200.1.0/24) ─ RT: ...-Priv-Sub-1-RT (VnetLocal)
   │  └─ Subnet: Priv-Sub-2 (10.200.2.0/24) ─ RT: ...-Priv-Sub-2-RT (VnetLocal)
   │
   ├─ NSGs
   │  ├─ AI-Def-GV-aks-node-nsg (allow AzureLB & VNet)
   │  └─ AI-Def-GV-priv-apgw-nsg (deny Internet inbound)
   │
   ├─ Private DNS Zone: gruveai.com
   │  ├─ A: aid-rte-azure -> 10.200.5.100
   │  └─ VNet Link -> AI-Def-GV-VN-1
   │
   ├─ UAMI: aidefcluster + Role Assignment (Contributor)
   │
   └─ AKS: ai_def_cluster
      └─ Default node pool: aidefnp1 (NC24ads_A100_v4 x4)
```

---

## Notes

* If your environment names differ, tune the variables or resource names accordingly before `apply`.
