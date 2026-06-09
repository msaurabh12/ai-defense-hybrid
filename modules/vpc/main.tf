# Shared VPC architecture: VPCs are shared across environments in the same region
# Each region has one VPC that is owned by the primary environment in that region
# All other environments in the same region use the shared VPC

# Optional data source to look up existing VPC if shared_vpc_id is provided
data "aws_vpc" "shared" {
  count = var.shared_vpc_id != "" ? 1 : 0
  id    = var.shared_vpc_id
}

# Optional data source to look up subnets if shared_vpc_id is provided
data "aws_subnets" "private" {
  count = var.shared_vpc_id != "" ? 1 : 0
  filter {
    name   = "vpc-id"
    values = [var.shared_vpc_id]
  }
  filter {
    name   = "tag:Name"
    values = ["*private*"]
  }
}

data "aws_subnets" "public" {
  count = var.shared_vpc_id != "" ? 1 : 0
  filter {
    name   = "vpc-id"
    values = [var.shared_vpc_id]
  }
  filter {
    name   = "tag:Name"
    values = ["*public*"]
  }
}

# Create VPC only if:
# 1. No shared_vpc_id is provided AND
# 2. Either create_vpc is true OR this is the primary environment for the region
locals {
  create_new_vpc = var.shared_vpc_id == "" && (var.create_vpc || var.is_primary_environment)
}

# Create VPC only for primary environment in each region (or if explicitly requested)
module "vpc" {
  source = "../../../../thirdparty/terraform-aws-modules-vpc-aws" # Path seems correct, let's verify the thirdparty folder structure or consider other issues.

  # Only create VPC if no shared VPC ID is provided and either create_vpc is true or this is the primary environment
  create_vpc = local.create_new_vpc

  # Network configuration
  # Uses ai-defense-hybrid-{region} naming pattern for shared regional VPCs
  name                  = var.name != null ? var.name : "ai-defense-hybrid-${split("-", var.region)[0]}"
  azs                   = local.azs
  cidr                  = var.vpc_cidr
  secondary_cidr_blocks = var.secondary_cidr_blocks

  # Subnet configuration using dynamic CIDR calculations
  # If subnet_count is 0 (default, legacy behaviour) keep previous 128/32 setup.
  private_subnets = (
    var.subnet_count != 0 ?
    [for k in range(0, var.subnet_count) : cidrsubnet(var.vpc_cidr, 7, k)] :
    [for k in range(0, 128) : cidrsubnet(var.vpc_cidr, 7, k)]
  )

  # ROSA-specific subnet allocation: both public and private from primary CIDR
  # EKS environments: public subnets from secondary CIDR (existing behavior)
  public_subnets = (
    var.enable_rosa_tags ? (
      var.subnet_count != 0 ?
      [for k in range(0, var.subnet_count) : cidrsubnet(var.vpc_cidr, 8, k + (2 * var.subnet_count))] :
      [for k in range(0, 32) : cidrsubnet(var.vpc_cidr, 8, k + 256)]
      ) : (
      var.subnet_count != 0 ?
      [for k in range(0, var.subnet_count) : cidrsubnet(element(var.secondary_cidr_blocks, 0), 8, k)] :
      [for k in range(0, 32) : cidrsubnet(element(var.secondary_cidr_blocks, 0), 8, k)]
    )
  )

  # Gateway configuration
  create_igw             = local.create_new_vpc
  enable_nat_gateway     = local.create_new_vpc
  enable_vpn_gateway     = false
  one_nat_gateway_per_az = false
  single_nat_gateway     = true

  # Tags - using common_tags from locals with additional tags to indicate shared regional vpc
  tags = merge(local.common_tags, {
    SharedRegionalVPC        = "true"
    SharedAcrossEnvironments = "true"
  })

  # Public subnet specific tags (only applied when enable_rosa_tags is true)
  public_subnet_tags = var.enable_rosa_tags ? var.public_subnet_tags : {}
}

resource "aws_security_group" "cloudwatch_logs_vpce" {
  count       = local.create_new_vpc ? 1 : 0
  name        = "${module.vpc.name}-cloudwatch-logs-vpce"
  description = "Security group for CloudWatch Logs VPC endpoint"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description = "HTTPS from VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = concat([module.vpc.vpc_cidr_block], module.vpc.vpc_secondary_cidr_blocks)
  }

  egress {
    description = "Allow outbound within the VPC"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = concat([module.vpc.vpc_cidr_block], module.vpc.vpc_secondary_cidr_blocks)
  }

  tags = merge(local.common_tags, {
    Name = "${module.vpc.name}-cloudwatch-logs-vpce"
  })
}

resource "aws_vpc_endpoint" "cloudwatch_logs" {
  count               = local.create_new_vpc ? 1 : 0
  vpc_id              = module.vpc.vpc_id
  service_name        = "com.amazonaws.${var.region}.logs"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
  security_group_ids  = [aws_security_group.cloudwatch_logs_vpce[0].id]
  subnet_ids          = slice(module.vpc.private_subnets, 0, 3)

  tags = merge(local.common_tags, {
    Name = "${module.vpc.name}-cloudwatch-logs"
  })
}
