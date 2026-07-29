#################################################################
# Cisco AI Defense Hybrid Connector - AWS/EKS Submodule Variables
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
  description = "CIDR range for the AWS VPC (e.g., 10.200.0.0/16)."
}

variable "subnet_netmask" {
  type        = number
  description = "Subnet netmask used to carve subnets from the VPC CIDR. Must be larger than the VPC CIDR netmask (e.g., 24)."
}

variable "gpu_node_pool_name" {
  type        = string
  description = "Name of the EKS managed node group for GPU workloads."
}

variable "gpu_node_count" {
  type        = number
  description = "Desired number of GPU nodes in the EKS managed node group."
}

variable "ingress_ip" {
  type        = string
  description = "Static private IP address for the AI Defense kgateway internal Network Load Balancer."
}

variable "dns_zone_name" {
  type        = string
  description = "Route 53 private hosted zone name for AI Defense service resolution (e.g., gruveai.com)."
}

variable "dns_record_name" {
  type        = string
  description = "Relative DNS A-record name for the AI Defense ingress endpoint (e.g., aid-rte)."
}

variable "dns_record_ttl" {
  type        = number
  description = "TTL in seconds for the Route 53 A-record."
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to all AWS resources created by this module."
}

#################################################################
# Existing Infrastructure Options
#################################################################

variable "use_existing_network" {
  type        = bool
  description = "Set to true to deploy into a pre-existing AWS VPC. New subnets will still be created. The VPC name is specified via existing_network_name."
  default     = false
}

variable "existing_network_name" {
  type        = string
  description = "Name (Name tag) of the existing AWS VPC to deploy into. Required when use_existing_network is true."
  default     = ""
}

variable "use_existing_dns_zone" {
  type        = bool
  description = "Set to true to use a pre-existing Route 53 private hosted zone instead of creating a new one. The zone name is specified via dns_zone_name."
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
# AWS-Specific Variables
#################################################################

variable "aws_region" {
  type        = string
  description = "AWS region in which to deploy all resources (e.g., us-east-1)."
}

variable "gpu_model" {
  type        = string
  description = "NVIDIA GPU model. Used to auto-select the EC2 instance type when eks_gpu_instance_type is not specified. Valid values: L40S, A100, H100."

  validation {
    condition     = contains(["L40S", "A100", "H100"], var.gpu_model)
    error_message = "gpu_model must be one of: L40S, A100, H100."
  }
}

variable "eks_gpu_instance_type" {
  type        = string
  description = "EC2 instance type for the EKS GPU managed node group. Leave empty to auto-select based on gpu_model."
  default     = ""
}

variable "eks_cluster_version" {
  type        = string
  description = "Kubernetes version for the EKS cluster (e.g., 1.31)."
  default     = "1.33"
}

variable "eks_master_authorized_cidrs" {
  type        = list(string)
  description = "List of CIDR blocks authorized to access the EKS API server. This is a list of objects ['cidr1', 'cidr2']"
}
