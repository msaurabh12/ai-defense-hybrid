# ROSA OpenShift Classic Cluster VPC Configuration

# Create VPC for each environment (dev and qa will have separate VPCs)
module "vpc" {
  source = "../../aws/eks-platform/modules/vpc"

  # VPC creation settings
  create_vpc             = var.create_vpc
  is_primary_environment = var.is_primary_environment
  shared_vpc_id          = var.shared_vpc_id

  # VPC naming and configuration
  name                  = "ai-defense-hybrid-rosa-${var.environment}-${substr(var.region, 0, 2)}"
  environment           = var.environment
  region                = var.region
  vpc_cidr              = var.rosa_vpc_cidr
  secondary_cidr_blocks = []

  # Limit to 3 AZ-aligned public/private subnets for ROSA
  subnet_count = 3

  # Enable ROSA-specific tagging
  enable_rosa_tags = true

  # ROSA-specific public subnet tags (applied when enable_rosa_tags is true)
  public_subnet_tags = {
    "kubernetes.io/cluster/unmanaged" = ""
  }

  # Tags
  global_tags      = var.global_tags
  environment_tags = var.environment_tags
  tags             = var.tags
}
