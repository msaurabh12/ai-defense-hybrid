#################################################################
# Common Variables (shared across all providers)
#################################################################

variable "name_prefix" {
  type        = string
  description = "Name prefix applied to all resources across all providers."
  default     = "ai-def"
}

variable "subnet_netmask" {
  type        = number
  description = "Subnet netmask for all providers."
  default     = 24
}

variable "gpu_node_pool_name" {
  type        = string
  description = "GPU node pool name used in all clusters."
  default     = "aidefnp1"
}

variable "gpu_node_count" {
  type        = number
  description = "Number of GPU nodes in each cluster."
  default     = 4
}

variable "gpu_model" {
  type        = string
  description = "NVIDIA GPU model for Azure and GCP. Must be A100 or H100."
  default     = "H100"

  validation {
    condition     = contains(["A100", "H100"], var.gpu_model)
    error_message = "gpu_model for Azure/GCP must be A100 or H100."
  }
}

variable "admin_username" {
  type        = string
  description = "SSH admin username for cluster nodes."
  default     = "aidepadmin"
}

variable "dns_zone_name" {
  type        = string
  description = "DNS zone name used by all providers."
  default     = "gruveai.com"
}

variable "dns_record_ttl" {
  type        = number
  description = "TTL in seconds for DNS A-records."
  default     = 60
}

variable "use_custom_certificate" {
  type        = bool
  description = "Set to true to use a custom TLS certificate for all providers."
  default     = false
}

variable "aidef_api_key" {
  type        = string
  description = "Deprecated compatibility input. Generated install scripts read APIKEY at runtime instead of embedding secrets in Terraform-managed files."
  default     = ""
  sensitive   = true
}

variable "tags" {
  type        = map(string)
  description = "Tags or labels applied to all resources."
  default = {
    "Project"     = "Cisco-AI-Defense-All-Providers"
    "Deployed By" = "Terraform"
  }
}

#################################################################
# AWS-Specific Variables
#################################################################

variable "aws_region" {
  type        = string
  description = "AWS region for EKS deployment."
  default     = "us-east-1"
}

variable "aws_gpu_model" {
  type        = string
  description = "NVIDIA GPU model for AWS. Valid values: L40S, A100, H100."
  default     = "H100"
}

variable "eks_gpu_instance_type" {
  type        = string
  description = "EC2 instance type override. Leave empty to auto-select."
  default     = ""
}

variable "eks_cluster_version" {
  type        = string
  description = "Kubernetes version for the EKS cluster."
  default     = "1.33"
}

variable "eks_master_authorized_cidrs" {
  type        = list(string)
  description = "List of CIDR blocks authorized to access the EKS API server. This is a list of objects ['cidr1', 'cidr2']"
}

variable "aws_vpc_cidr" {
  type        = string
  description = "VPC CIDR for the AWS deployment."
  default     = "10.199.0.0/16"
}

variable "aws_ingress_ip" {
  type        = string
  description = "Static private IP for the AWS AI Defense ingress."
  default     = "10.199.3.100"
}

variable "aws_dns_record_name" {
  type        = string
  description = "DNS A-record name for the AWS AI Defense endpoint."
  default     = "aid-rte-eks"
}

variable "aws_use_existing_network" {
  type    = bool
  default = false
}

variable "aws_existing_network_name" {
  type    = string
  default = ""
}

variable "aws_use_existing_dns_zone" {
  type    = bool
  default = false
}

#################################################################
# Azure-Specific Variables
#################################################################

variable "azure_subscription_id" {
  type        = string
  description = "Azure Subscription ID."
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
  description = "Name of a pre-existing Azure SSH public key resource."
  default     = ""
}

variable "azure_user_managed_identity_name" {
  type        = string
  description = "Name for the Azure User-Assigned Managed Identity."
  default     = "aidefcluster"
}

variable "aks_gpu_vm_type" {
  type        = string
  description = "Azure VM SKU override for the AKS GPU node pool."
  default     = ""
}

variable "aks_master_authorized_cidrs" {
  type        = list(string)
  description = "List of CIDR blocks authorized to access the AKS API server. This is a list of objects ['cidr1', 'cidr2']"
}

variable "azure_vpc_cidr" {
  type        = string
  description = "VNet CIDR for the Azure deployment."
  default     = "10.200.0.0/16"
}

variable "azure_ingress_ip" {
  type        = string
  description = "Static private IP for the Azure AI Defense ingress."
  default     = "10.200.5.100"
}

variable "azure_dns_record_name" {
  type        = string
  description = "DNS A-record name for the Azure AI Defense endpoint."
  default     = "aid-rte-azure"
}

variable "azure_use_existing_resource_group" {
  type    = bool
  default = false
}

variable "azure_use_existing_network" {
  type    = bool
  default = false
}

variable "azure_existing_network_name" {
  type    = string
  default = ""
}

variable "azure_use_existing_dns_zone" {
  type    = bool
  default = false
}

variable "azure_existing_dns_zone_resource_group" {
  type    = string
  default = ""
}

#################################################################
# GCP-Specific Variables
#################################################################

variable "gcp_project" {
  type        = string
  description = "GCP Project ID."
}

variable "gcp_region" {
  type        = string
  description = "GCP region for GKE deployment."
  default     = "us-central1"
}

variable "gcp_zones" {
  type        = list(string)
  description = "GCP zone in which to deploy all resources (e.g., us-central1-a). Provide at least 2 zones for redundancy. Refer to the README to discover which zone have GPU node available"
}

variable "gcp_ssh_public_key_file" {
  type        = string
  description = "Path to the SSH public key file for GKE node access."
  default     = "~/.ssh/id_rsa.pub"
}

variable "gcp_gke_node_version" {
  type        = string
  default     = "1.33"
  description = "Version utilized by GCP GKE nodes. Version pinned as of 04-2026."
}

variable "gke_gpu_machine_type" {
  type        = string
  description = "GCE machine type override for the GKE GPU node pool."
  default     = ""
}

variable "gke_master_authorized_cidrs" {
  type = list(object({
    cidr = string
    name = string
  }))
  description = "CIDRs authorized to access the GKE API server."
  default     = []
}

variable "gke_pods_secondary_range_name" {
  type    = string
  default = "gke-pods"
}

variable "gke_services_secondary_range_name" {
  type    = string
  default = "gke-services"
}

variable "gcp_dns_managed_zone_name" {
  type    = string
  default = "aid-hybrid-internal"
}

variable "gcp_vpc_cidr" {
  type        = string
  description = "VPC CIDR for the GCP deployment."
  default     = "10.201.0.0/16"
}

variable "gcp_ingress_ip" {
  type        = string
  description = "Static private IP for the GCP AI Defense ingress."
  default     = "10.201.3.100"
}

variable "gcp_dns_record_name" {
  type        = string
  description = "DNS A-record name for the GCP AI Defense endpoint."
  default     = "aid-rte-gcp"
}

variable "gcp_use_existing_network" {
  type    = bool
  default = false
}

variable "gcp_existing_network_name" {
  type    = string
  default = ""
}

variable "gcp_use_existing_dns_zone" {
  type    = bool
  default = false
}
