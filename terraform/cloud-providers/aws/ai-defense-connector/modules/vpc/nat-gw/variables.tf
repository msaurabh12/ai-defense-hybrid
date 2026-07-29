
variable "availability_zone_count" {
  type        = number
  description = "Number of availability zones configured for VPC. Subnets will be deplicated in each AZ for redundancy"
  default     = 2
}

variable "internet_via_ngw" {
  type        = bool
  description = "Internet via NAT GW?, should not be used if IGW is used for internet."
  default     = false
}

variable "subnet_rtables" {
  description = "Variable to hold Subnet Route Table objects once created"
  default     = null
}

variable "subnet_natgw" {
  description = "Variable to hold Subnet Route Table objects once created"
  default     = null
}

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
    "Module"       = "Terraform-VPC-Subnet-NGW-Module"
  }
}