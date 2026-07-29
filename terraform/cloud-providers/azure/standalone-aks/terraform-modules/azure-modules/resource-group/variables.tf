variable "create_rg" {
  type        = bool
  description = "Whether to create Resource Group"
  default     = true
}

variable "rg_name" {
  type        = string
  description = "Name of the Resource Group"
}

variable "rg_location" {
  type        = string
  description = "Azure region"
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
    "Module"       = "Terraform-Resource-Group-Module"
  }
}