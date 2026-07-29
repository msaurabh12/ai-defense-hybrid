##########################################
# Azure Environment Setup Vars
##########################################

variable "resource_group_name" {
  type        = string
  default     = "AI-Def-GV-RG-1"
  description = "Name of Resource Group"
}

variable "azure_region" {
  type    = string
  default = "eastus"
}

##########################################
# Azure VNet Setup Vars
##########################################

variable "ai_def_vnet_cidr_range" {
  description = "CIDR range for whole AI Def VNet"
  type        = string
  default     = "10.200.0.0/16"
}

variable "ai_def_vnet_subnets_netmask" {
  description = "The subnets in the AIDef VNet will get subdivided using the following netmask. The value must be larger than the netmask applied to the VN cidr"
  type        = number
  default     = 24
}

##########################################
# AI Defense Variables
##########################################

variable "ai_def_azure_user_managed_identity_name" {
  type        = string
  default     = "aidefcluster"
  description = "Name of the Azure User-Managed Identity. Update variable if using terraform to create identity or if you are importing a pre-build identity"
}

variable "ai_def_azure_name_prefix" {
  type        = string
  default     = "AI-Def-GV"
  description = "Location of the resource group."
}

variable "aks_gpu_node_pool_name" {
  type        = string
  default     = "aidefnp1"
  description = "Name of the gpu node pool used for AI Def. Should be lower case letters no spaces or underscores"
}

variable "aks_gpu_node_pool_vm_type" {
  type    = string
  default = "Standard_NC40ads_H100_v5" ## NVIDIA H100
  # default     = "Standard_NC24ads_A100_v4" ## NVIDIA A100
  # default     = "Standard_NC6s_v3"         ## NVIDIA Telsa V100
  # default     = "Standard_NV6ads_A10_v5"   ## NVIDIA A10
  description = "Location of the resource group."
}

variable "aks_gpu_node_pool_count" {
  type        = number
  description = "The initial quantity of nodes for the node pool."
  default     = 4
}

variable "ai_def_ingress_ip" {
  description = "Private IP of the Application Gateway frontend"
  type        = string
  default     = "10.200.5.100"
}

variable "ssh_key_name" {
  type        = string
  default     = "AI-Def-Test"
  description = "SSH Key used for All VMs in this Lab. This key will have to be pre-made in Azure, with the name of the key saved to this variable."
}

variable "ai_def_cluster_username" {
  type        = string
  description = "The admin username for the new cluster."
  default     = "azureadmin"
}

variable "ai_def_cluster_access_ips" {
  type        = list(string)
  description = "The list of IPs which can access the AKS cluster API"
}

variable "allowed_ingress_ip_ranges" {
  type        = list(string)
  description = "Allowed source IP ranges for ingress to AKS via Load Balancer"
  default     = []
}

variable "ai_def_ingress_private_ip" {
  description = "Private IP of the Application Gateway frontend"
  type        = string
  default     = "10.200.3.100"
}

############################################
# DNS Variables
############################################

variable "private_dns_zone_name" {
  description = "Private DNS zone (e.g., gruveai.com)"
  type        = string
  default     = "gruveai.com"
}

variable "record_name" {
  description = "AI Defense GW and API FQDN relative record name (e.g., aid-rte-onprem)"
  type        = string
  default     = "aid-rte-azure"
}

# Optional TTL for the A record
variable "a_record_ttl" {
  description = "TTL for the A record"
  type        = number
  default     = 60
}

#################################################################
## Common Variables
#################################################################

## Resource Tagging
variable "tags" {
  description = "Map the tags imported to this module from root module"
  type        = map(any)
  default = {
    "Project"     = "Cisco-AI-Def-Azure-Lab-GV"
    "Deployed By" = "Rohan Antony"
    "Git Repo"    = "https://bitbucket.org/svcloud/gv-k8-az-lab-ai-def-1/src/main/"
  }
}