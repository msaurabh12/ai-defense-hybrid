terraform {
  required_version = ">= 1.3.0"

  # Remote backend configuration for workspace management
  # State is stored in Terraform Cloud for team collaboration and consistency
  backend "remote" {
    organization = "SBG-AITeam"

    workspaces {
      name = "ai-defense-hybrid-workspace-manager"
    }
  }

  required_providers {
    tfe = {
      source  = "hashicorp/tfe"
      version = "~> 0.74.0"
    }
  }
}

provider "tfe" {
  # Token will be provided via TFE_TOKEN environment variable
}
