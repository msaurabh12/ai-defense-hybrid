locals {
  vn                  = var.create_vn == true ? azurerm_virtual_network.vn_new[0] : data.azurerm_virtual_network.vn_existing[0]
  vn_location         = var.vn_location == "" ? var.vn_rg.location : var.vn_location
  vn_cidr             = var.create_vn == true || length(var.vn_cidrs) > 0 ? var.vn_cidrs[0] : data.azurerm_virtual_network.vn_existing[0].address_space[0]
  vn_cidr_netmask_num = tonumber(substr(local.vn_cidr, -2, -1))
  subnet_cidrs        = chunklist([for index in range(length(var.subnet_names)) : cidrsubnet(local.vn_cidr, var.subnet_netmask - local.vn_cidr_netmask_num, index)], 1)
}

variable "vn_rg" {
  description = "Resource Group for VN"
}

variable "vn_location" {
  default     = ""
  description = "Azure region"
}

variable "create_vn" {
  type        = bool
  description = "Will a VN be created or will an existing vn be used"
  default     = false
}

variable "vn_name" {
  type        = string
  description = "Name of the Virtual Network"
}

variable "create_subnets" {
  type        = bool
  description = "Will new subnets be created or will an existing subnets be used"
  default     = false
}

variable "create_ngw" {
  type        = list(bool)
  description = "Should NAT GW be created in this subnet?"
  default     = [false]
}

variable "internet_via_ngw" {
  type        = list(bool)
  description = "Internet via NAT GW?, should not be used if IGW is used for internet."
  default     = [false]
}

variable "vn_cidrs" {
  type        = list(string)
  description = "CIDR Blocks for vn"
  default     = []
}

variable "subnet_names" {
  type        = list(string)
  description = "Name of subnets being deployed or searched for"
  default     = []
}

variable "subnet_delegation" {
  type        = list(bool)
  description = "Should there be subnet delegation?"
  default     = [false, false, false, false, false, false]
}

variable "subnet_netmask" {
  type        = number
  description = "Subnet netmask value as 16, 20, 24, 28, etc.."
  default     = 26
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
    "Module"       = "Terraform-Resource-Group-Module"
  }
}