variable "cluster_name" {
  description = "Name of the ROSA cluster"
  type        = string
  default     = null
}

variable "environment" {
  description = "Environment name (dev, qa, etc.)"
  type        = string
}

variable "region" {
  description = "AWS region for the ROSA cluster"
  type        = string
}

variable "aws_account_id" {
  description = "AWS account ID where ROSA cluster will be created"
  type        = string
}

# Network Configuration
variable "vpc_id" {
  description = "VPC ID where ROSA cluster will be deployed"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for worker nodes"
  type        = list(string)
}

# ROSA Configuration
variable "rosa_creator_arn" {
  description = "ARN of the user/role creating the ROSA cluster"
  type        = string
}

# ROSA Account Roles (created via 'rosa create account-roles' command)
variable "installer_role_arn" {
  description = "ARN of the ROSA installer role"
  type        = string
}

variable "support_role_arn" {
  description = "ARN of the ROSA support role"
  type        = string
}

variable "worker_role_arn" {
  description = "ARN of the ROSA worker role"
  type        = string
}

variable "control_plane_role_arn" {
  description = "ARN of the ROSA control plane role"
  type        = string
}

# OIDC Configuration
variable "oidc_config_id" {
  description = "OIDC config ID (created via 'rosa create oidc-config')"
  type        = string
}

# Cluster Operator Roles
variable "operator_role_prefix" {
  description = "Prefix for cluster operator roles"
  type        = string
}

variable "openshift_version" {
  description = "OpenShift version (4.18 or higher)"
  type        = string
  default     = "4.18"
}

# Hardware Mapping Variables
variable "control_plane_instance_override" {
  description = "Override for control plane instance type (defaults to c6i.8xlarge for UCS C220 M7 equivalent)"
  type        = string
  default     = ""
}

variable "gpu_worker_pools" {
  description = "Map of GPU worker node pools. Key is the pool name, value contains instance_type, count, and autoscaling config"
  type = map(object({
    instance_type = string
    count         = number
    min_replicas  = number
    max_replicas  = number
    disk_size     = number
    multi_az      = bool
    labels        = map(string)
    taints = list(object({
      key           = string
      value         = string
      schedule_type = string
    }))
  }))
  default = {}
}

variable "compute_worker_count" {
  description = "Number of general compute worker nodes"
  type        = number
  default     = 3
}


# Tags
variable "tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}

# Scaling Configuration
variable "enable_autoscaling" {
  description = "Whether to enable autoscaling for worker nodes"
  type        = bool
  default     = false
}


variable "compute_worker_min_replicas" {
  description = "Minimum number of compute worker nodes (3 for multi-AZ deployment)"
  type        = number
  default     = 3
}

variable "compute_worker_max_replicas" {
  description = "Maximum number of compute worker nodes"
  type        = number
  default     = 4
}

variable "compute_worker_instance_type" {
  description = "Controller worker nodes AWS Instance type"
  type        = string
  default     = ""
}


variable "multi_az" {
  description = "Whether to deploy the cluster across multiple availability zones"
  type        = bool
  default     = true
}

variable "machine_cidr" {
  description = "CIDR block for the ROSA cluster's machine network (must encompass all subnets)"
  type        = string
}

variable "enable_private_link" {
  description = "Whether to enable AWS PrivateLink for secure API endpoint access"
  type        = bool
  default     = true
}
