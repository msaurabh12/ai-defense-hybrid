output "vpc" {
  value       = var.create_vpc == true ? aws_vpc.vpc_new[0] : data.aws_vpc.vpc_existing[0]
  description = "VPC"
}

output "vpc_subnets" {
  value       = var.create_subnets == true ? module.subnets.*.subnets : chunklist(data.aws_subnet.vpc_existing_subnets, var.availability_zone_count)
  description = "Subnets from VPC"
}

output "vpc_subnets_rtables" {
  value       = var.create_subnets == true ? module.subnets.*.subnets_rtables : chunklist(data.aws_route_table.vpc_existing_subnets_rtables, var.availability_zone_count)
  description = "Subnets Route Tables"
}

output "vpc_subnet_cidrs" {
  value = local.subnet_cidrs
}

output "vpc_igw" {
  #  value = var.create_igw == true ? aws_internet_gateway.vpc_igw[0] : contains(var.internet_via_igw, true) == true ? data.aws_internet_gateway.vpc_existing_igw[0] : null
  value       = local.vpc_igw
  description = "VPC Internet Gateways"
}
