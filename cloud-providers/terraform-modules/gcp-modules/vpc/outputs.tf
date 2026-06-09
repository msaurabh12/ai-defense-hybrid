output "vpc" {
  value       = var.create_vpc == true ? google_compute_network.vpc_new[0] : data.google_compute_network.vpc_existing[0]
  description = "VPC Network"
}

output "vpc_subnets" {
  value       = var.create_subnets == true ? module.subnets_new.*.subnet : []
  description = "Subnets from VPC"
}

output "vpc_subnet_cidrs" {
  value       = local.subnet_cidrs
  description = "Calculated subnet CIDRs"
}

output "cloud_router" {
  value       = var.create_cloud_nat == true ? google_compute_router.vpc_router[0] : null
  description = "Cloud Router (if created)"
}

output "cloud_nat" {
  value       = var.create_cloud_nat == true ? google_compute_router_nat.vpc_nat[0] : null
  description = "Cloud NAT (if created)"
}
