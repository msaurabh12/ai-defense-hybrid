# Sandbox environment in us-west-2
# Implements shared VPC architecture where VPCs are shared across environments in same region
# In this example, sandbox is the primary environment for us-west-2 that creates and owns the VPC

# Create or reference the shared VPC
module "vpc" {
  source = "../../../modules/vpc"

  # This environment is the primary environment for this region, so it will create the VPC
  # In other environments, is_primary_environment would be false
  is_primary_environment = var.is_primary_environment

  # Conditional resource creation - now based on primary environment status
  create_vpc = var.create_vpc

  # If shared_vpc_id is provided, use that instead of creating a new one
  shared_vpc_id = var.shared_vpc_id

  # Regional naming convention for shared VPCs - named by region, not by environment
  # Name format: ai-defense-hybrid-{region} (e.g., ai-defense-hybrid-us)
  name = var.vpc_name

  # Standard configuration
  environment           = var.environment
  region                = var.region
  vpc_cidr              = var.vpc_cidr
  secondary_cidr_blocks = jsondecode(var.secondary_cidr_blocks)

  # Tags - provides all three tag types for proper merging
  global_tags      = var.global_tags
  environment_tags = var.environment_tags
  tags             = var.tags
}

# Use the centralized EKS access configuration module to get consistent access entries across environments
module "eks_access" {
  source = "../../../modules/eks_access"

  environment    = var.environment
  nonprod_access = var.nonprod_access
  prod_access    = var.prod_access
}

locals {
  # Decode the node_groups JSON string from variables
  node_groups_from_vars = jsondecode(var.node_groups)

  # Add the dynamic private_subnet_ids to each node group
  node_groups_with_subnets = {
    for key, group in local.node_groups_from_vars : key => merge(group, {
      subnet_ids = module.vpc.private_subnet_ids
    })
  }
}

# Create the EKS cluster
module "eks" {
  source = "../../../modules/eks"

  # Conditional resource creation (defaults to true)
  create_eks = var.create_eks

  # Auto-generated name based on environment/region
  # Override with custom name if provided
  name = var.eks_name

  # VPC details from the VPC module
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  public_subnet_ids  = module.vpc.public_subnet_ids

  # Environment info
  environment = var.environment
  region      = var.region

  # Tags - provides all three tag types for proper merging
  global_tags      = var.global_tags
  environment_tags = var.environment_tags
  tags             = merge(var.tags, { STO-WizEKSAutoConnect = "True" })

  # EKS configuration
  cluster_version        = var.cluster_version
  kms_key_administrators = jsondecode(var.kms_key_administrators)

  # Node groups are dynamically configured using the locals block to inject subnet IDs
  node_groups = local.node_groups_with_subnets

  # EKS Add-ons
  cluster_addons = jsondecode(var.cluster_addons)

  # Access configuration using the reusable module for consistent access control across environments
  access_entries = module.eks_access.access_entries

  # Additional configuration
  cluster_endpoint_public_access       = var.cluster_endpoint_public_access
  cluster_endpoint_public_access_cidrs = jsondecode(var.cluster_endpoint_public_access_cidrs)
  cluster_service_ipv4_cidr            = var.cluster_service_ipv4_cidr

  depends_on = [module.vpc]
}
