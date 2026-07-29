terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    rhcs = {
      source  = "terraform-redhat/rhcs"
      version = "~> 1.7.0"
    }
  }
  # Configure Terraform Cloud backend
  backend "remote" {
    organization = "SBG-AITeam"

    workspaces {
      prefix = "ai-defense-hybrid-rosa-"
    }
  }

}

provider "aws" {
  region = var.region

  # Default tags for all AWS resources
  default_tags {
    tags = {
      Terraform          = "true"
      Environment        = var.environment
      Project            = "ai-defense-hybrid"
      ResourceOwner      = "Cisco SBG AI-SRE"
      DataClassification = "Cisco Private"
      CiscoMailAlias     = "aiteam-sre-global@cisco.com"
    }
  }
}

# Red Hat Cloud Services provider for ROSA management
provider "rhcs" {
  token = var.rhcs_token
}
