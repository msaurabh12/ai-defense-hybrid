##################################################################################################################################
# Variables to Determine VPC of Security Group
##################################################################################################################################
variable "sg_vpc" {
  description = "VPC for Test Instances"
}

##################################################################################################################################
# Variables to create test instance security group
##################################################################################################################################

variable "sg_name" {
  type        = string
  description = "Version of Ubunutu Server Being Deployed as VM"
}

variable "sg_ingress_rules" {
  description = "Can be specified multiple times for each ingress rule. "
  type = list(object({
    description = string
    from_port   = number
    protocol    = string
    to_port     = number
    cidr_blocks = list(string)
  }))
  default = [{
    description = "Allow RDP"
    from_port   = 3389
    protocol    = "tcp"
    to_port     = 3389
    cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "Allow SSH"
      from_port   = 22
      protocol    = "tcp"
      to_port     = 22
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "Allow HTTPS ICMP"
      from_port   = -1
      protocol    = "icmp"
      to_port     = -1
      cidr_blocks = ["0.0.0.0/0"]
  }]
}

variable "sg_egress_rules" {
  description = "Can be specified multiple times for each egress rule. "
  type = list(object({
    description = string
    from_port   = number
    protocol    = string
    to_port     = number
    cidr_blocks = list(string)
  }))
  default = [{
    description = "Allow All"
    from_port   = -1
    protocol    = "-1"
    to_port     = -1
    cidr_blocks = ["0.0.0.0/0"]
  }]
}

##################################################################################################################################
# Additional Variables
##################################################################################################################################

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
    "Module"       = "Terraform-Security-Group-Module"
  }
}
