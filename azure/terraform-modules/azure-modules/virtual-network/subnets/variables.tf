variable "subnet_rg" {
  description = "Resource Group for VN"
}

variable "subnet_vn" {
  description = "VN the subnets will be created in"
}

variable "subnet_name" {
  description = "Name of subnet being deployed or searched for"
  default     = ""
}

variable "subnet_delegation" {
  description = "Is there subnet delegation?"
  type        = bool
  default     = false
}

variable "subnet_cidr" {
  description = "List of subnet CIDRs to be applied to the subnets. This should be a list of lists with 'n' items with 'n' equal too the availability zone count"
}

# variable "create_ngw" {
#   type        = bool
#   description = "Should NAT GW be created?"
#   default     = false
# }
#
# variable "internet_via_ngw" {
#   type        = bool
#   description = "Internet via NAT GW?, should not be used if IGW is used for internet."
#   default     = false
# }

## Tagging Variables
variable "tags" {
  description = "Map the tags imported to this module from root module"
  type        = map(any)
  default     = {}
}

variable "module_tags" {
  description = "Map of the tags which get applied when this module is deployed."
  type        = map(any)
  default = {
    "Build-Method" = "Terraform-Script"
    "Module"       = "Terraform-VPC-Subnet-Module"
  }
}
