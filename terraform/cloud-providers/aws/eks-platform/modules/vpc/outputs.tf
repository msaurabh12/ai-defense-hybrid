# VPC outputs that work regardless of whether we're creating a new VPC or using a shared one

output "vpc_id" {
  description = "The ID of the VPC"
  value       = var.shared_vpc_id != "" ? var.shared_vpc_id : module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "List of IDs of private subnets"
  value       = var.shared_vpc_id != "" ? data.aws_subnets.private[0].ids : module.vpc.private_subnets
}

output "public_subnet_ids" {
  description = "List of IDs of public subnets"
  value       = var.shared_vpc_id != "" ? data.aws_subnets.public[0].ids : module.vpc.public_subnets
}

# Additional VPC metadata useful for cross-environment references
output "is_shared_vpc" {
  description = "Whether this VPC is shared across multiple environments"
  value       = var.shared_vpc_id != "" || var.is_primary_environment
}

output "vpc_owner_environment" {
  description = "The environment that owns this VPC (empty string if using shared_vpc_id)"
  value       = var.shared_vpc_id != "" ? "" : (var.is_primary_environment ? var.environment : "")
}

output "private_route_table_ids" {
  description = "List of IDs of private route tables"
  value       = module.vpc.private_route_table_ids
}

output "public_route_table_ids" {
  description = "List of IDs of public route tables"
  value       = module.vpc.public_route_table_ids
}

output "vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = module.vpc.vpc_cidr_block
}

output "vpc_secondary_cidr_blocks" {
  description = "List of secondary CIDR blocks of the VPC"
  value       = module.vpc.vpc_secondary_cidr_blocks
}
