terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.22"
    }
  }

  # Configure Terraform Cloud backend
  backend "remote" {
    organization = "SBG-AITeam"

    workspaces {
      name = "ai-defense-hybrid-preview-us-west-2"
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

# Kubernetes provider configuration will be used after the EKS cluster is created
provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_id]
  }
}
