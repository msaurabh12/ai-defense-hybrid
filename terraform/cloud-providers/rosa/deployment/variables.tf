
variable "environment" {
  description = "Environment name (dev, qa, staging, or prod)"
  type        = string
  validation {
    condition     = contains(["dev", "qa", "staging", "prod"], var.environment)
    error_message = "Environment must be either 'dev', 'qa', 'staging', or 'prod'."
  }
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "create_vpc" {
  description = "Controls if VPC should be created"
  type        = bool
  default     = true
}

variable "is_primary_environment" {
  description = "Whether this environment is the primary one in the region"
  type        = bool
  default     = true
}

variable "shared_vpc_id" {
  description = "ID of an existing VPC to use instead of creating a new one"
  type        = string
  default     = ""
}

variable "vpc_name" {
  description = "Custom name for the VPC"
  type        = string
  default     = null
}

variable "rosa_vpc_cidr" {
  description = "ROSA-specific VPC CIDR block override"
  type        = string
  default     = ""
}

variable "enable_rosa_tags" {
  description = "Whether to enable ROSA-specific public subnet tags"
  type        = bool
  default     = true
}

variable "cluster_count" {
  description = "Number of ROSA clusters to create per environment"
  type        = number
  default     = 1

  validation {
    condition     = var.cluster_count > 0 && var.cluster_count <= 5
    error_message = "Cluster count must be between 1 and 5."
  }
}

variable "openshift_version" {
  description = "OpenShift version for the ROSA cluster (4.18 or higher)"
  type        = string
  default     = "4.18"

  validation {
    condition     = can(regex("^4\\.(1[8-9]|[2-9][0-9]).*", var.openshift_version))
    error_message = "OpenShift version must be 4.18 or higher."
  }
}



variable "compute_worker_count" {
  description = "Number of general compute worker nodes per cluster"
  type        = number
  default     = 3
}

variable "enable_autoscaling" {
  description = "Whether to enable autoscaling for worker nodes"
  type        = bool
  default     = false
}


variable "compute_worker_min_replicas" {
  description = "Minimum number of compute worker nodes when autoscaling"
  type        = number
  default     = 3
}

variable "compute_worker_max_replicas" {
  description = "Maximum number of compute worker nodes when autoscaling"
  type        = number
  default     = 4
}

variable "rhcs_token" {
  description = "Red Hat Cloud Services API token for ROSA management"
  type        = string
  sensitive   = true
}

variable "global_tags" {
  description = "JSON-encoded map of mandatory global tags applied to all resources"
  type        = string
  default     = "{}"
}

variable "rosa_tags" {
  description = "JSON-encoded map of ROSA-specific tags (without spaces for AWS compliance)"
  type        = string
  default     = "{}"
}

variable "environment_tags" {
  description = "JSON-encoded map of environment-specific tags"
  type        = string
  default     = "{}"
}

variable "tags" {
  description = "Additional tags to add to all resources"
  type        = map(string)
  default     = {}
}

variable "AWS_DEFAULT_REGION" {
  description = "AWS Default Region, typically injected by the environment"
  type        = string
  default     = null
}

variable "primary_vpc_environment" {
  description = "The environment name designated as the primary for VPC creation in a region"
  type        = string
  default     = null
}

variable "TFE_TOKEN" {
  description = "Terraform Enterprise/Cloud API token, typically injected by the environment"
  type        = string
  default     = null
  sensitive   = true
}

variable "terraform_version" {
  description = "Terraform version used for the run, typically injected by Terraform Cloud"
  type        = string
  default     = null
}

variable "TFC_WORKSPACE_NAME" {
  description = "Name of the Terraform Cloud workspace, typically injected by Terraform Cloud"
  type        = string
  default     = null
}

variable "aws_region" {
  description = "AWS region for the deployment, typically injected by the environment or a tfvars file"
  type        = string
  default     = null
}

variable "machine_cidr" {
  description = "CIDR block for the ROSA cluster's machine network (must encompass all subnets)"
  type        = string
  default     = "10.150.0.0/16"
}
