variable "project" {
  type        = string
  description = "GCP Project ID"
}

variable "region" {
  type        = string
  description = "GCP region"
}

variable "vpc_self_link" {
  type        = string
  description = "Self link of the VPC network"
}

variable "subnet_name" {
  type        = string
  description = "Name of subnet being deployed"
  default     = ""
}

variable "subnet_cidr" {
  type        = string
  description = "CIDR for the subnet"
}

variable "is_private" {
  type        = bool
  description = "Enable private Google access for this subnet"
  default     = false
}

variable "secondary_ip_ranges" {
  type = list(object({
    range_name    = string
    ip_cidr_range = string
  }))
  description = "Secondary IP ranges for GKE pods/services (only used on GKE subnet)"
  default     = []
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
    "module"       = "terraform-vpc-subnet-module"
  }
}
