locals {
  availability_zones = chunklist(setproduct(range(var.availability_zone_count), slice(data.aws_availability_zones.available.names, 0, var.availability_zone_count)), var.availability_zone_count)[0]
}

## "availability_zones" local variable calculates a list of lists using the total number of instances and total number of availability zones.
## This list of lists is used to distribute the instances across all available azs. In order to use this list set the az arguement when creating a resource to local.availability_zones[count.index][1]
## The count.index will select the appropriate list item from the list of lists based on which instance in the count is being deployed. The "1" in bracket selects the AZ number from the selecting list.

variable "vpc" {
  description = "VPC the subnets will be created in"
}

variable "availability_zone_count" {
  type        = number
  description = "Number of availability zones configured for VPC. Subnets will be deplicated in each AZ for redundancy"
  default     = 2
}

variable "subnet_name" {
  description = "Name of subnet being deployed or searched for"
  default     = ""
}

variable "subnet_cidrs" {
  description = "List of subnet CIDRs to be applied to the subnets. This should be a list of lists with 'n' items with 'n' equal too the availability zone count"
}

variable "create_ngw" {
  type        = bool
  description = "Should NAT GW be created?"
  default     = false
}

variable "internet_via_igw" {
  type        = bool
  description = "Internet via IGW?, should not be used if NAT is used for internet."
  default     = false
}

variable "internet_via_ngw" {
  type        = bool
  description = "Internet via NAT GW?, should not be used if IGW is used for internet."
  default     = false
}

variable "vpc_igw" {
  description = "Variable to hold IGW object once created"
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
    "Module"       = "Terraform-VPC-Subnet-Module"
  }
}
