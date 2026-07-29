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
  description = "CIDR range for the VPC."
  default     = "10.200.0.0/16"
}

variable "subnet_netmask" {
  type        = number
  description = "Netmask for subnets carved from the VPC CIDR."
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
  default     = "gcpadmin"
}

variable "ingress_ip" {
  type        = string
  description = "Static private IP for the AI Defense ingress."
  default     = "10.200.3.100"
}

variable "dns_zone_name" {
  type        = string
  description = "DNS zone name for AI Defense service records."
  default     = "gruveai.com"
}

variable "dns_record_name" {
  type        = string
  description = "DNS A-record name for the AI Defense ingress endpoint."
  default     = "aid-rte-gke"
}

variable "dns_record_ttl" {
  type        = number
  description = "TTL in seconds for the DNS A-record."
  default     = 60
}

variable "tags" {
  type        = map(string)
  description = "Labels to apply to all resources."
  default = {
    "project"     = "cisco-ai-defense-gke"
    "deployed-by" = "terraform"
  }
}

#################################################################
# Existing Infrastructure Options
#################################################################

variable "use_existing_network" {
  type        = bool
  description = "Set to true to deploy into a pre-existing GCP VPC."
  default     = false
}

variable "existing_network_name" {
  type        = string
  description = "Name of the existing GCP VPC network to deploy into."
  default     = ""
}

variable "use_existing_dns_zone" {
  type        = bool
  description = "Set to true to use a pre-existing Cloud DNS managed zone."
  default     = false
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
# GCP-Specific Variables
#################################################################

variable "gcp_project" {
  type        = string
  description = "GCP project ID."
}

variable "gcp_region" {
  type        = string
  description = "GCP region for GKE deployment."
  default     = "us-central1"
}

variable "gcp_zones" {
  type        = list(string)
  description = "GCP zone in which to deploy all resources (e.g., us-central1-a). Provide at least 2 zones for redundancy. Refer to the README to discover which zone have GPU node available"
  default     = ["us-central1-a", "us-central1-b"]
}

variable "gcp_ssh_public_key_file" {
  type        = string
  description = "Path to SSH public key file for GKE node access."
  default     = "~/.ssh/id_rsa.pub"
}

variable "gcp_gke_node_version" {
  type        = string
  default     = "1.33"
  description = "Version utilized by GCP GKE nodes. Version pinned as of 04-2026."
}

variable "gpu_model" {
  type        = string
  description = "NVIDIA GPU model for Kubernetes worker nodes. Valid values: A100, H100."
  default     = "H100"
}

variable "gke_gpu_machine_type" {
  type        = string
  description = "GCE machine type override. Leave empty to auto-select based on gpu_model."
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
  type        = string
  description = "Name for the GKE pods secondary IP range."
  default     = "gke-pods"
}

variable "gke_services_secondary_range_name" {
  type        = string
  description = "Name for the GKE services secondary IP range."
  default     = "gke-services"
}

variable "gcp_dns_managed_zone_name" {
  type        = string
  description = "Name of the Cloud DNS managed zone resource."
  default     = "aid-hybrid-internal"
}
