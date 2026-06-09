variable "create_eks" {
  description = "Controls if EKS cluster should be created (it affects all resources)"
  type        = bool
  default     = true
}

variable "name" {
  description = "Custom name for the EKS cluster (overrides automatic naming)"
  type        = string
  default     = null
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for the EKS cluster"
  type        = list(string)
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs for the EKS cluster"
  type        = list(string)
}

variable "environment" {
  description = "Environment name (sandbox, preview, staging)"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "cluster_version" {
  description = "Kubernetes version to use for the EKS cluster"
  type        = string
  default     = "1.28"
}

variable "cluster_endpoint_public_access" {
  description = "Whether the Amazon EKS public API server endpoint is enabled"
  type        = bool
  default     = true
}

variable "cluster_service_ipv4_cidr" {
  description = "The CIDR block to assign Kubernetes service IP addresses from"
  type        = string
  default     = "172.20.0.0/16"
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "List of public IP CIDRs allowed to access the EKS API server endpoint (e.g., VPN IPs)"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "kms_key_administrators" {
  description = "List of ARNs of the KMS key administrators"
  type        = list(string)
}

variable "access_entries" {
  description = "Map of access entries to add to the cluster"
  type        = any
  default     = {}
}

variable "cluster_addons" {
  description = "Map of cluster addon configurations to enable for the cluster"
  type        = any
  default     = {}
}

variable "cluster_enabled_log_types" {
  description = "Optional override for EKS control plane log types. When unset, prod defaults to audit-only and nonprod defaults to disabled."
  type        = list(string)
  default     = null
}

variable "node_groups" {
  description = "Map of EKS managed node group definitions to create"
  type        = any
}



variable "cluster_security_group_additional_rules" {
  description = "Additional security group rules to add to the cluster security group"
  type        = any
  default     = {}
}

variable "node_security_group_additional_rules" {
  description = "Additional security group rules to add to the node security group"
  type        = any
  default     = {}
}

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

variable "tags" {
  description = "Additional tags to add to all resources (will be merged with global and environment tags)"
  type        = map(string)
  default     = {}
}
