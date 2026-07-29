variable "create_vpc" {
  description = "Controls if VPC should be created - by default only creates for the first environment in a region"
  type        = bool
  default     = true
}

variable "shared_vpc_id" {
  description = "ID of an existing VPC to use instead of creating a new one (overrides create_vpc)"
  type        = string
  default     = ""
}

variable "is_primary_environment" {
  description = "Whether this environment is the primary one in the region that should own the shared VPC"
  type        = bool
  default     = false
}

variable "name" {
  description = "Custom name for the VPC (overrides automatic naming)"
  type        = string
  default     = null
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "secondary_cidr_blocks" {
  description = "List of secondary CIDR blocks for the VPC"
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

variable "public_subnet_tags" {
  description = "Additional tags to apply only to public subnets (e.g., for ROSA cluster requirements)"
  type        = map(string)
  default     = {}
}

variable "enable_rosa_tags" {
  description = "Whether to enable ROSA-specific public subnet tags"
  type        = bool
  default     = false
}

variable "subnet_count" {
  description = "How many public and private subnets to create (per type) when creating a new VPC"
  type        = number
  default     = 0
}
