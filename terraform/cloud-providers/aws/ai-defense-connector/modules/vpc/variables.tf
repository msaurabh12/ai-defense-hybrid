locals {
  vpc                  = var.create_vpc == true ? aws_vpc.vpc_new[0] : data.aws_vpc.vpc_existing[0]
  vpc_cidr             = var.create_vpc == true || length(var.vpc_cidrs) > 0 ? var.vpc_cidrs[0] : data.aws_vpc.vpc_existing[0].cidr_block
  vpc_cidr_netmask_num = tonumber(substr(local.vpc_cidr, -2, -1))
  vpc_igw              = var.create_igw == true ? aws_internet_gateway.vpc_igw[0] : contains(var.internet_via_igw, true) == true || var.retrieve_existing_igw == true ? data.aws_internet_gateway.vpc_existing_igw[0] : null
  subnet_cidrs         = chunklist([for index in range(length(var.subnet_names) * var.availability_zone_count) : cidrsubnet(local.vpc_cidr, var.subnet_netmask - local.vpc_cidr_netmask_num, index)], var.availability_zone_count)
}

variable "create_vpc" {
  type        = bool
  description = "Will a VPC be created or will an existing VPC be used"
  default     = false
}

variable "create_subnets" {
  type        = bool
  description = "Will new subnets be created or will an existing subnets be used"
  default     = false
}

variable "create_igw" {
  type        = bool
  description = "Should Internet GW be created?"
  default     = false
}

variable "retrieve_existing_igw" {
  type        = bool
  description = "Should Internet GW be created?"
  default     = false
}

variable "create_ngw" {
  type        = list(bool)
  description = "Should NAT GW be created in this subnet?"
  default     = [false]
}

variable "internet_via_igw" {
  type        = list(bool)
  description = "Internet via IGW?, should not be used if NAT is used for internet."
  default     = [false]
}

variable "internet_via_ngw" {
  type        = list(bool)
  description = "Internet via NAT GW?, should not be used if IGW is used for internet."
  default     = [false]
}

variable "vpc_name" {
  type        = string
  description = "Name of VPC being deployed or searched for"
  default     = ""
}

variable "vpc_cidrs" {
  type        = list(string)
  description = "CIDR Blocks for VPC"
  default     = []
}

variable "subnet_names" {
  type        = list(string)
  description = "Name of subnets being deployed or searched for"
  default     = []
}

variable "subnet_netmask" {
  type        = number
  description = "Subnet netmask value as 16, 20, 24, 28, etc.."
  default     = 26
}

variable "availability_zone_count" {
  type        = number
  description = "Number of availability zones configured for VPC. Subnets will be deplicated in each AZ for redundancy"
  default     = 1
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
    "Module"       = "Terraform-VPC-Module"
  }
}

