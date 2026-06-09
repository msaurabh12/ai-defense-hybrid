variable "organization" {
  description = "The name of the Terraform Cloud organization"
  type        = string
  default     = "SBG-AITeam"
}

variable "terraform_version" {
  description = "The version of Terraform to use for the workspaces"
  type        = string
  default     = "1.12.2"
}

variable "github_app_id" {
  description = "The ID of the GitHub App installation for VCS integration"
  type        = string
  default     = ""
}
