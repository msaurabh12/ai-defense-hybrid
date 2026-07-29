variable "environment" {
  description = "Environment name"
  type        = string
  default     = "preview"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

# Conditional resource creation variables
variable "create_vpc" {
  description = "Controls if VPC should be created - typically only true for primary environment in a region"
  type        = bool
  default     = false # Default to false since most environments will share a VPC
}

variable "is_primary_environment" {
  description = "Whether this environment is the primary one in the region that should own the shared VPC"
  type        = bool
  default     = false # Sandbox is primary environment in us-west-2
}

variable "shared_vpc_id" {
  description = "ID of an existing VPC to use instead of creating a new one (overrides create_vpc)"
  type        = string
  default     = "vpc-0b89a9d24c91b389d" # Empty string means create new or use the one from primary environment
}

variable "create_eks" {
  description = "Controls if EKS cluster should be created"
  type        = bool
  default     = true
}

# Resource naming variables
variable "vpc_name" {
  description = "Custom name for the VPC (overrides automatic naming based on environment/region)"
  type        = string
  default     = null # When null, uses auto-generated name: ai-defense-hybrid-{environment}-{region}
}

variable "eks_name" {
  description = "Custom name for the EKS cluster (overrides automatic naming based on environment/region)"
  type        = string
  default     = null # When null, uses auto-generated name: ai-defense-hybrid-{environment}-{region}
}

# Tag variables - enabling global mandatory tags plus environment-specific customization
variable "global_tags" {
  description = "JSON-encoded map of mandatory global tags applied to all resources"
  type        = string
  default     = "{}"
}

variable "environment_tags" {
  description = "JSON-encoded map of environment-specific tags"
  type        = string
  default     = "{}"
}

# VPC Variables
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.130.0.0/16"
}

variable "secondary_cidr_blocks" {
  description = "List of secondary CIDR blocks for the VPC (provided as a JSON string)"
  type        = string
  default     = "[\"10.131.0.0/16\"]"
}

# EKS Variables
variable "node_groups" {
  description = "A map of objects representing EKS managed node groups. Passed as a JSON string from TFC."
  type        = string
  default     = "{}"
}

variable "cluster_version" {
  description = "Kubernetes version to use for the EKS cluster"
  type        = string
  default     = "1.28"
}

variable "kms_key_administrators" {
  description = "List of ARNs of the KMS key administrators (provided as a JSON string)"
  type        = string
  default     = "[\"arn:aws:iam::123456789012:role/Admin\"]" # Replace with your actual ARN
}

# EKS Add-ons
variable "cluster_addons" {
  description = "Map of cluster addon configurations to enable for the cluster (provided as a JSON string)"
  type        = string
  default     = "{\"coredns\":{\"most_recent\":true},\"kube-proxy\":{\"most_recent\":true},\"vpc-cni\":{\"addon_version\":\"v1.21.1-eksbuild.5\"},\"aws-ebs-csi-driver\":{\"most_recent\":true}}"
}

# Access Configuration

# These variables receive values from the ai-defense-hybrid variable sets in Terraform Cloud
variable "nonprod_access" {
  description = "JSON-encoded map of non-production access roles"
  type        = string
  default     = "{}"
}

variable "prod_access" {
  description = "JSON-encoded map of production access roles"
  type        = string
  default     = "{}"
}

variable "cluster_endpoint_public_access" {
  description = "Whether the Amazon EKS public API server endpoint is enabled"
  type        = bool
  default     = true
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "List of public IP CIDRs allowed to access the EKS API server endpoint, e.g., VPN IPs (provided as a JSON string)"
  type        = string
  default     = "[\"0.0.0.0/0\"]"
}

variable "cluster_service_ipv4_cidr" {
  description = "The CIDR block to assign Kubernetes service IP addresses from"
  type        = string
  default     = "172.20.0.0/16"
}

# Tags
variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default = {
    Terraform   = "true"
    Environment = "preview"
    Project     = "ai-defense-hybrid"
  }
}

variable "AWS_DEFAULT_REGION" {
  description = "AWS Default Region, typically injected by the environment."
  type        = string
  default     = null
}

variable "primary_vpc_environment" {
  description = "The environment name designated as the primary for VPC creation in a region."
  type        = string
  default     = null
}

variable "TFE_TOKEN" {
  description = "Terraform Enterprise/Cloud API token, typically injected by the environment."
  type        = string
  default     = null
  sensitive   = true
}

variable "terraform_version" {
  description = "Terraform version used for the run, typically injected by Terraform Cloud."
  type        = string
  default     = null
}

variable "TFC_WORKSPACE_NAME" {
  description = "Name of the Terraform Cloud workspace, typically injected by Terraform Cloud."
  type        = string
  default     = null
}

variable "aws_region" {
  description = "AWS region for the deployment, typically injected by the environment or a tfvars file."
  type        = string
  default     = null
}
