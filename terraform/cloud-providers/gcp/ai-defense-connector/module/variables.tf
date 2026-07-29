#################################################################
# Cisco AI Defense Hybrid Connector - GCP/GKE Submodule Variables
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
  description = "CIDR range for the GCP VPC network (e.g., 10.200.0.0/16)."
}

variable "subnet_netmask" {
  type        = number
  description = "Subnet netmask used to carve subnets from the VPC CIDR. Must be larger than the VPC CIDR netmask (e.g., 24)."
}

variable "gpu_node_pool_name" {
  type        = string
  description = "Name of the GKE GPU node pool."
}

variable "gpu_node_count" {
  type        = number
  description = "Number of GPU nodes to provision in the GKE GPU node pool."
}

variable "admin_username" {
  type        = string
  description = "SSH username for GKE node pool access."
}

variable "ingress_ip" {
  type        = string
  description = "Static private IP address for the AI Defense kgateway internal load balancer."
}

variable "dns_zone_name" {
  type        = string
  description = "Cloud DNS managed zone DNS name (e.g., gruveai.com). Must match an existing managed zone."
}

variable "dns_record_name" {
  type        = string
  description = "Relative DNS A-record name for the AI Defense ingress endpoint (e.g., aid-rte-gke)."
}

variable "dns_record_ttl" {
  type        = number
  description = "TTL in seconds for the DNS A-record."
}

variable "tags" {
  type        = map(string)
  description = "Labels to apply to all GCP resources created by this module."
}

#################################################################
# Existing Infrastructure Options
#################################################################

variable "use_existing_network" {
  type        = bool
  description = "Set to true to deploy into a pre-existing GCP VPC network. New subnets will still be created. The VPC name is specified via existing_network_name."
  default     = false
}

variable "existing_network_name" {
  type        = string
  description = "Name of the existing GCP VPC network to deploy into. Required when use_existing_network is true."
  default     = ""
}

variable "use_existing_dns_zone" {
  type        = bool
  description = "Set to true to use a pre-existing Cloud DNS managed zone instead of creating a new one. The zone resource name is specified via dns_managed_zone_resource_name."
  default     = false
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
# GCP-Specific Variables
#################################################################

variable "gcp_project" {
  type        = string
  description = "GCP Project ID in which all resources are deployed."
}

variable "gcp_region" {
  type        = string
  description = "GCP region in which to deploy all resources (e.g., us-central1)."
}

variable "gcp_zones" {
  type        = list(string)
  description = "GCP zone in which to deploy all resources (e.g., us-central1-a). Provide at least 2 zones for redundancy. Refer to the README to discover which zone have GPU node available"
}

variable "gcp_ssh_public_key_file" {
  type        = string
  description = "Path to the SSH public key file used for GKE node pool node access."
}

variable "gcp_gke_node_version" {
  type        = string
  default     = "1.33"
  description = "Version utilized by GCP GKE nodes. Version pinned as of 04-2026."
}

variable "gpu_model" {
  type        = string
  description = "NVIDIA GPU model. Used to auto-select the GCP machine type, accelerator type, and accelerator count when gke_gpu_machine_type is not specified. Valid values: A100, H100. L40S is not available on GCP."

  validation {
    condition     = contains(["A100", "H100"], var.gpu_model)
    error_message = "GCP supports A100 and H100 GPU models. L40S is not available on GCP."
  }
}

variable "gke_gpu_machine_type" {
  type        = string
  description = "GCP machine type for the GKE GPU node pool. Leave empty to auto-select based on gpu_model. If overriding, also set gke_gpu_accelerator_type and gke_gpu_accelerator_count."
  default     = ""
}

variable "gke_gpu_accelerator_type" {
  type        = string
  description = "GKE GPU accelerator type (e.g., nvidia-tesla-a100, nvidia-h100-80gb). Leave empty to auto-select based on gpu_model."
  default     = ""
}

variable "gke_gpu_accelerator_count" {
  type        = number
  description = "Number of GPUs per node. Set to 0 to auto-select based on gpu_model."
  default     = 0
}

variable "gke_master_authorized_cidrs" {
  type = list(object({
    cidr = string
    name = string
  }))
  description = "List of CIDR blocks authorized to access the GKE API server. Each entry requires a cidr and a display name."
}

variable "gke_pods_secondary_range_name" {
  type        = string
  description = "Name for the GKE pods secondary IP range on the GKE subnet."
}

variable "gke_services_secondary_range_name" {
  type        = string
  description = "Name for the GKE services secondary IP range on the GKE subnet."
}

variable "dns_managed_zone_resource_name" {
  type        = string
  description = "The resource name of the Cloud DNS managed zone (the zone's short name as seen in the GCP console, e.g., aid-hybrid-internal)."
  default     = "aid-hybrid-internal"
}
