locals {
  vpc                  = var.create_vpc == true ? google_compute_network.vpc_new[0] : data.google_compute_network.vpc_existing[0]
  vpc_cidr             = length(var.vpc_cidrs) > 0 ? var.vpc_cidrs[0] : "10.0.0.0/16"
  vpc_cidr_netmask_num = tonumber(split("/", local.vpc_cidr)[1])
  subnet_cidrs         = [for index in range(length(var.subnet_names)) : cidrsubnet(local.vpc_cidr, var.subnet_netmask - local.vpc_cidr_netmask_num, index)]
}

variable "create_vpc" {
  type        = bool
  description = "Will a VPC be created or will an existing VPC be used"
  default     = false
}

variable "vpc_name" {
  type        = string
  description = "Name of the VPC Network"
}

variable "project" {
  type        = string
  description = "GCP Project ID"
}

variable "region" {
  type        = string
  description = "GCP region"
}

variable "create_subnets" {
  type        = bool
  description = "Will new subnets be created or will existing subnets be used"
  default     = false
}

variable "vpc_cidrs" {
  type        = list(string)
  description = "CIDR Blocks for VPC (used for subnet CIDR calculation)"
  default     = []
}

variable "subnet_names" {
  type        = list(string)
  description = "Name of subnets being deployed"
  default     = []
}

variable "subnet_is_private" {
  type        = list(bool)
  description = "Which subnets should have private Google access enabled"
  default     = [false, false, false, false, false, false]
}

variable "subnet_netmask" {
  type        = number
  description = "Subnet netmask value as 16, 20, 24, 28, etc."
  default     = 26
}

variable "create_cloud_nat" {
  type        = bool
  description = "Should Cloud NAT be created for private subnet egress"
  default     = false
}

variable "gke_subnet_index" {
  type        = number
  description = "Index of the subnet used for GKE (for secondary ranges)"
  default     = -1
}

variable "pods_secondary_range_name" {
  type        = string
  description = "Name for the GKE pods secondary IP range"
  default     = "gke-pods"
}

variable "pods_secondary_cidr" {
  type        = string
  description = "CIDR for the GKE pods secondary IP range"
  default     = "10.201.0.0/16"
}

variable "services_secondary_range_name" {
  type        = string
  description = "Name for the GKE services secondary IP range"
  default     = "gke-services"
}

variable "services_secondary_cidr" {
  type        = string
  description = "CIDR for the GKE services secondary IP range"
  default     = "10.202.0.0/16"
}

## Labeling Variables
variable "labels" {
  description = "Map the labels imported to this module from root module"
  type        = map(string)
  default     = {}
}

variable "module_labels" {
  description = "Map of the labels which get applied when this module is deployed."
  type        = map(string)
  default = {
    "build-method" = "terraform-script"
    "module"       = "terraform-vpc-module"
  }
}
