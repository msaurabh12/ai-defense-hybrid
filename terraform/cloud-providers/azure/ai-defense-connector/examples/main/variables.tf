#################################################################
# Common Variables
#################################################################

variable "name_prefix" {
  type        = string
  description = "Name prefix for all resources."
  default     = "ai-def"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR range for the VNet."
  default     = "10.200.0.0/16"
}

variable "subnet_netmask" {
  type        = number
  description = "Netmask for subnets carved from the VNet CIDR."
  default     = 24
}

variable "gpu_node_pool_name" {
  type        = string
  description = "Name of the GPU node pool."
  default     = "aidefnp1"
}

variable "gpu_node_count" {
  type        = number
  description = "Number of GPU nodes."
  default     = 4
}

variable "admin_username" {
  type        = string
  description = "Admin username for node SSH access."
  default     = "azureadmin"
}

variable "ingress_ip" {
  type        = string
  description = "Static private IP for the AI Defense ingress."
  default     = "10.200.5.100"
}

variable "dns_zone_name" {
  type        = string
  description = "DNS zone name for AI Defense service records."
  default     = "gruveai.com"
}

variable "dns_record_name" {
  type        = string
  description = "DNS A-record name for the AI Defense ingress endpoint."
  default     = "aid-rte-azure"
}

variable "dns_record_ttl" {
  type        = number
  description = "TTL in seconds for the DNS A-record."
  default     = 60
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to all resources."
  default = {
    "Project"     = "Cisco-AI-Defense-AKS"
    "Deployed By" = "Terraform"
  }
}

#################################################################
# Existing Infrastructure Options
#################################################################

variable "use_existing_resource_group" {
  type        = bool
  description = "Set to true to use a pre-existing Azure Resource Group instead of creating a new one."
  default     = false
}

variable "use_existing_network" {
  type        = bool
  description = "Set to true to deploy into a pre-existing Azure VNet."
  default     = false
}

variable "existing_network_name" {
  type        = string
  description = "Name of the existing Azure VNet to deploy into."
  default     = ""
}

variable "use_existing_dns_zone" {
  type        = bool
  description = "Set to true to use a pre-existing Azure Private DNS zone."
  default     = false
}

variable "existing_dns_zone_resource_group" {
  type        = string
  description = "Azure Resource Group containing the existing Private DNS zone."
  default     = ""
}

variable "use_custom_certificate" {
  type        = bool
  description = "Set to true to use a custom TLS certificate from the prerequisites/certificate/ directory."
  default     = false
}

variable "aidef_api_key" {
  type        = string
  description = "Deprecated compatibility input. Generated install scripts read APIKEY at runtime instead of embedding secrets in Terraform-managed files."
  default     = ""
  sensitive   = true
}

#################################################################
# Azure-Specific Variables
#################################################################

variable "azure_subscription_id" {
  type        = string
  description = "Azure subscription ID."
}

variable "azure_region" {
  type        = string
  description = "Azure region for AKS deployment."
  default     = "eastus"
}

variable "azure_resource_group_name" {
  type        = string
  description = "Name of the Azure Resource Group."
  default     = "AI-Def-RG-1"
}

variable "azure_ssh_key_name" {
  type        = string
  description = "Name of a pre-existing Azure SSH public key resource. Leave empty to auto-generate."
  default     = ""
}

variable "azure_user_managed_identity_name" {
  type        = string
  description = "Name for the Azure User-Assigned Managed Identity."
  default     = "aidefcluster"
}

variable "gpu_model" {
  type        = string
  description = "NVIDIA GPU model for Kubernetes worker nodes. Valid values: A100, H100."
  default     = "H100"
}

variable "aks_gpu_vm_type" {
  type        = string
  description = "Azure VM SKU override. Leave empty to auto-select based on gpu_model."
  default     = ""
}

variable "aks_master_authorized_cidrs" {
  type        = list(string)
  description = "List of CIDR blocks authorized to access the AKS API server. This is a list of objects ['cidr1', 'cidr2']"
  default     = []
}
