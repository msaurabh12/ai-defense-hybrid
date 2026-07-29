variable "environment" {
  description = "Environment name (sandbox, preview, staging, prod)"
  type        = string
}

variable "nonprod_access" {
  description = "JSON-encoded map of non-production access roles"
  type        = string
}

variable "prod_access" {
  description = "JSON-encoded map of production access roles"
  type        = string
}
