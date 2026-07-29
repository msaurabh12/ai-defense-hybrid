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
  default     = "eksadmin"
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
  default     = "aid-rte-eks"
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
    "Project"     = "Cisco-AI-Defense-EKS"
    "Deployed By" = "Terraform"
  }
}

#################################################################
# Existing Infrastructure Options
#################################################################

variable "use_existing_network" {
  type        = bool
  description = "Set to true to deploy into a pre-existing AWS VPC."
  default     = false
}

variable "existing_network_name" {
  type        = string
  description = "Name (Name tag) of the existing AWS VPC to deploy into."
  default     = ""
}

variable "use_existing_dns_zone" {
  type        = bool
  description = "Set to true to use a pre-existing Route 53 private hosted zone."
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
# AWS-Specific Variables
#################################################################

variable "aws_region" {
  type        = string
  description = "AWS region for EKS deployment."
  default     = "us-east-1"
}

variable "gpu_model" {
  type        = string
  description = "NVIDIA GPU model for Kubernetes worker nodes. Valid values: L40S, A100, H100."
  default     = "H100"
}

variable "eks_gpu_instance_type" {
  type        = string
  description = "EC2 instance type override. Leave empty to auto-select based on gpu_model."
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
