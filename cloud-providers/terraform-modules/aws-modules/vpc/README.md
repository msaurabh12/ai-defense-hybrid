# SecurView VPC Terraform Modules #
This repository allows for the creation or importation of a VPC and its subnets. By inputting a VPC name, subnet names, and a VPC CIDR range, the VPC can be created while the script automatically subdivides the VPC CIDR for the subnets. A VPC name and subnet names can also be inputted to import an existing VPC into your terraform script. This is useful when deploying resources in a VPC which was manually created or deployed by a separate terraform script. The final option is to create new subnets in a VPC that already exists. This is done by entering the name of the VPC and the names of the new subnets. A new CIDR range can be associated to the VPC as well or the existing CIDR range can be utilized.

There are a number of additional inputs which are used to configure other components of the VPC. This includes the internet gateways, nat gateways, route tables, default routes, netmask for the subnet networks, and availability zone count. The availability zone count is important since one subnet for each subnet name entered will be created in EACH availablity zone. This means if three subnet names are included across two availability zones a total of six subnets will be created, with three subnets in each availablity zone.

### README Contents ###

* What is this Module for?
* Using Module
    * Create New VPC and Subnets
    * Import Existing VPC and Create New Subnets in that VPC
    * Import Exisitng VPC and Subnets
    * Resource Tagging
* Module Outputs

## What is this Module for? ##

* Create VPC
* Create Subnets
* Import Existing VPC to Terraform Script
* Create New Subnets in Existing VPC
* Import Existing VPN and Subnets to Terraform Script
* Create IGW and Associated Routing
* Create NAT Gateway and Associated Routing
* Create/Import Subnet Route Tables

## Using Module ##
First copy this module directoy in to he root directory of the terraform script you are working on. Once in the root directory, there are three main ways to utilize this module:

* Create New VPC and Subnets
* Import Existing VPC and Create New Subnets in that VPC
* Import Exisitng VPC and Subnets

### Create New VPC and Subnets ###
When utilizing this module to create a new VPC and subnets the following module block must be added into your main terraform script.

```terraform
module "test_vpc_new" {
  source                     = "./vpc"
  create_vpc                 = true
  create_subnets             = true
  vpc_name                   = "<VPN Name>"
  vpc_cidrs                  = ["<CIDR Prefix>", "CIDR Prefix"]
  subnet_names               = ["<Subnet-1 Name>", "<Subnet-2 Name>", "<Subnet-X Name>"]
  subnet_netmask             = <number 8-24>
  availability_zone_count    = 2 # 1 is the default values
  create_igw                 = bool
  create_ngw                 = [bool, bool, bool]
  internet_via_igw           = [bool, bool, bool]
  internet_via_ngw           = [bool, bool, bool]
  tags                       = var.tags
}
```
```
#Variable Explanantions
  create_vpc               # Value must be set to "true" to create VPC
  create_subnets           # Value must be set to "true" to create Subnets
  vpc_name                 # Name of New VPC
  vpc_cidrs                # CIDR Block for VPC. Formatted as list of strings. The first CIDR prefix item will be used to create subnets.
  subnet_names             # Names of New Subnets. Order is important. The subnets will be outputs in a list, and will be ordered the same as this list.
  subnet_netmask           # Subnet mask for subnets created in VPC. First CIDR value entered in "vpc_cidrs" will be subdivided for the subnets using this netmask. Default is "26"
  availability_zone_count  # Number of availability zone for subnet. One subnet corresponding to each subnet name provided will be create in EACH availability zone.
  create_igw               # To create an Internet Gateway for the VPC set as "true". Default is false.
  create_ngw               # To create NAT Gateway for the Subnet set as "true". Default is false. Number of items should match the subnet name list and should match the same order. The value of item one wil correspond to subnet-1 in subnet name list.
  internet_via_igw         # To enable internet access for a Subnet via the IGW set as "true". Default is false. Number of items should match the subnet name list and should match the same order (see variable explanation for "create_ngw").
  internet_via_ngw         # To enable internet access for a Subnet via the NATGW set as "true". Default is false. Number of items should match the subnet name list and should match the same order (see variable explanation for "create_ngw").
  tags                     # Used to pass tag map variable to module. Go to the bottom of this page for information on how to format the "var.tags" variable.
```

### Import Existing VPC and Create New Subnets ###
When utilizing this module to import an existing VPC and create new subnets in that VPC the following module block must be added into your main terraform script.

```terraform
module "test_vpc_new" {
  source                     = "../vpc"
  create_vpc                 = false
  create_subnets             = true
  vpc_name                   = "Test-VPC"
  vpc_cidrs                  = ["172.18.0.0/16", "172.19.0.0/16"]
  subnet_names               = ["Mgmt-Sub", "Outside-Sub", "Inside-Sub"]
  subnet_netmask             = <number 8-24>
  availability_zone_count    = 2 # 1 is the default values
  create_igw                 = bool
  create_ngw                 = [bool, bool, bool]
  internet_via_igw           = [bool, bool, bool]
  internet_via_ngw           = [bool, bool, bool]
  tags                       = var.tags
}
```
```
#Variable Explanantions
  create_vpc               # Value must be set to "false" to import VPC
  create_subnets           # Value must be set to "true" to create Subnets
  vpc_name                 # Name of Existing VPC
  vpc_cidrs                # New CIDR Block to associate to existing VPC. The first CIDR prefix item will be used to create subnets. Can be left blank if using primary CIDR block configured for existing VPC to create new subnets. This may lead to conflict.
  subnet_names             # Names of New Subnets. Order is important. The subnets will be outputs in a list, and will be ordered the same as this list.
  subnet_netmask           # Subnet mask for subnets created in VPC. First CIDR value entered in "vpc_cidrs" (or primary CIDR currently associated with VPC) will be subdivided for the subnets using this netmask. Default is "26"
  availability_zone_count  # Number of availability zone for VPC. One subnet corresponding to each subnet name provided will be created in EACH availability zone.
  create_igw               # To create an Internet Gateway for the existing VPC set as "true". Default is "false". If an IGW already exists set value to "false".
  create_ngw               # To create NAT Gateway for the subnet set as "true". Default is false. Number of items should match the subnet name list and should match the same order. The value of item one wil correspond to subnet-1 in subnet name list.
  internet_via_igw         # To enable internet access for a Subnet via the IGW set as "true". Default is false. Number of items should match the subnet name list and should match the same order (see variable explanation for "create_ngw").
  internet_via_ngw         # To enable internet access for a Subnet via the NATGW set as "true". Default is false. Number of items should match the subnet name list and should match the same order (see variable explanation for "create_ngw").
  tags                     # Used to pass tag map variable to module. Go to the bottom of this page for information on how to format the "var.tags" variable.
```

#### Resource Tagging ####
Each module automatically tags the resources it creates. These tags will show the resource has been deployed using terrform and by which module. Additional tags can be passed through to the modules using a "var.tag" mapped variable for project tagging purposes. This is shown with the example module in the figure below. Every module will have a variable "tags" which can be used to pass through the tag values. In your main terraform script create a "var.tags" variable using the format shown below. Then pass the "var.tags" value to the module:

```terraform

## Create "var.tags" Variable with Following Structure:
variable "tags" {
  description = "Map of the tags which get applied when this module is deployed."
  type = map
  default = {
    "Tag-1-Name"  = "<value>"
    "Module"      = "Terraform-VPC-Module"
  }
}

## Pass "var.tags" Value to Module
module "example" {
  source             = "./example-module"
  variable-1         = <value>
  variable-1         = <value>
  variable-etc...    = <value>
  tags               = var.tags
}
```

## Module Outputs ##

* "vpc" - Outputs VPC Object (new or existing) from Module.
* "vpc_subnets" - Outputs list of Subnet Objects (new or existing) from Module.
* "vpc_subnets_rtables" - Outputs list of Subnet Route Table Object (new or existing) from Module
* "vpc_igw" - Outputs Internet Gateway Object (new or existing) from Module.
