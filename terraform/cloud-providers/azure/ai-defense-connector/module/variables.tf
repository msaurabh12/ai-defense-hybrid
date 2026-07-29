#################################################################
# Cisco AI Defense Hybrid Connector - Azure/AKS Submodule Variables
#################################################################

#################################################################
# Common Variables (shared interface with root module)
#################################################################

variable "name_prefix" {
  type        = string
  description = "Name prefix applied to all resources created by this module."
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR range for the Azure Virtual Network."
}

variable "subnet_netmask" {
  type        = number
  description = "Subnet netmask used to carve subnets from the VNet CIDR. Must be larger than the VNet CIDR netmask."
}

variable "gpu_node_pool_name" {
  type        = string
  description = "Name of the AKS GPU node pool. Must be lowercase letters with no spaces or underscores."
}

variable "gpu_node_count" {
  type        = number
  description = "Number of GPU nodes to provision in the AKS node pool."
}

variable "admin_username" {
  type        = string
  description = "Linux admin username for AKS cluster nodes."
}

variable "ingress_ip" {
  type        = string
  description = "Static private IP address for the AI Defense NGINX ingress load balancer."
}

variable "dns_zone_name" {
  type        = string
  description = "Azure Private DNS zone name (e.g., gruveai.com)."
}

variable "dns_record_name" {
  type        = string
  description = "Relative DNS A-record name for the AI Defense ingress endpoint (e.g., aid-rte)."
}

variable "dns_record_ttl" {
  type        = number
  description = "TTL in seconds for the DNS A-record."
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to all Azure resources created by this module."
}

#################################################################
# Existing Infrastructure Options
#################################################################

variable "use_existing_resource_group" {
  type        = bool
  description = "Set to true to use a pre-existing Azure Resource Group instead of creating a new one. When true, azure_resource_group_name must reference an existing RG."
  default     = false
}

variable "use_existing_network" {
  type        = bool
  description = "Set to true to deploy into a pre-existing Azure VNet. New subnets will still be created. The VNet name is specified via existing_network_name."
  default     = false
}

variable "existing_network_name" {
  type        = string
  description = "Name of the existing Azure VNet to deploy into. Required when use_existing_network is true."
  default     = ""
}

variable "use_existing_dns_zone" {
  type        = bool
  description = "Set to true to use a pre-existing Azure Private DNS zone instead of creating a new one. The zone name is specified via dns_zone_name."
  default     = false
}

variable "existing_dns_zone_resource_group" {
  type        = string
  description = "Azure Resource Group containing the existing Private DNS zone. Only used when use_existing_dns_zone is true. Leave empty to use the deployment resource group."
  default     = ""
}

variable "use_custom_certificate" {
  type        = bool
  description = "Set to true to use a custom TLS certificate instead of generating a self-signed one."
  default     = false
}

variable "custom_cert_public" {
  type        = string
  description = "Content of the custom public certificate file (PEM format). Passed from root module."
  default     = ""
  sensitive   = true
}

variable "custom_cert_private" {
  type        = string
  description = "Content of the custom private key file (PEM format). Passed from root module."
  default     = ""
  sensitive   = true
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

variable "azure_region" {
  type        = string
  description = "Azure region in which to deploy all resources (e.g., eastus)."
}

variable "azure_subscription_id" {
  type        = string
  description = "Azure Subscription ID used by the azurerm provider."
}

variable "azure_resource_group_name" {
  type        = string
  description = "Name of the Azure Resource Group to create for all AI Defense resources."
}

variable "azure_ssh_key_name" {
  type        = string
  description = "Name of a pre-existing Azure SSH public key resource used for AKS node access. Leave empty to auto-generate a key pair."
  default     = ""
}

variable "azure_user_managed_identity_name" {
  type        = string
  description = "Name for the Azure User-Assigned Managed Identity attached to the AKS cluster."
}

variable "gpu_model" {
  type        = string
  description = "NVIDIA GPU model. Used to auto-select the Azure VM SKU when aks_gpu_vm_type is not specified. Valid values: A100, H100. L40S is not available on Azure."

  validation {
    condition     = contains(["A100", "H100"], var.gpu_model)
    error_message = "Azure supports A100 and H100 GPU models. L40S is not available on Azure."
  }
}

variable "aks_gpu_vm_type" {
  type        = string
  description = "Azure VM SKU for the AKS GPU node pool. Leave empty to auto-select based on gpu_model."
  default     = ""
}

variable "aks_master_authorized_cidrs" {
  type        = list(string)
  description = "List of CIDR blocks authorized to access the AKS API server. This is a list of objects ['cidr1', 'cidr2']"
}
