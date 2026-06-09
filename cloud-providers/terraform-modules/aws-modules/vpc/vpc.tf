resource "aws_vpc" "vpc_new" {
  count                = var.create_vpc == true ? 1 : 0
  cidr_block           = var.vpc_cidrs[0]
  enable_dns_support   = true
  enable_dns_hostnames = true
  instance_tenancy     = "default"

  tags = merge(
    { Name = var.vpc_name },
    var.tags,
    var.module_tags
  )
}

resource "aws_vpc_ipv4_cidr_block_association" "vpc_additional_cidrs" {
  count      = var.create_vpc == true ? length(var.vpc_cidrs) - 1 : 0
  vpc_id     = local.vpc.id
  cidr_block = var.vpc_cidrs[count.index + 1]
}

resource "aws_internet_gateway" "vpc_igw" {
  count  = var.create_igw == true ? 1 : 0
  vpc_id = local.vpc.id

  tags = merge(
    { Name = "${var.vpc_name}-IGW" },
    var.tags,
    var.module_tags
  )
}

module "subnets" {
  count                   = var.create_subnets == true ? length(var.subnet_names) : 0
  source                  = "./subnets"
  vpc                     = local.vpc
  availability_zone_count = var.availability_zone_count
  subnet_name             = var.subnet_names[count.index]
  subnet_cidrs            = local.subnet_cidrs[count.index]
  create_ngw              = var.create_ngw[count.index]
  internet_via_igw        = var.internet_via_igw[count.index]
  vpc_igw                 = local.vpc_igw
}

locals {
  natgw_route_indices = {
    for idx, ngw_route_index in var.internet_via_ngw : idx => idx if ngw_route_index == true
  }
  natgw_subnet_indices = [for idx, ngw in var.create_ngw : idx if ngw == true][0]
}

module "natgw-route" {
  for_each         = local.natgw_route_indices
  source           = "./nat-gw"
  internet_via_ngw = true
  subnet_rtables   = module.subnets[tonumber(each.key)].subnets_rtables
  subnet_natgw     = module.subnets[local.natgw_subnet_indices].subnets_natgw
}
