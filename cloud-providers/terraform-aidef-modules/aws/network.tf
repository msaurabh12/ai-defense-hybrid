#################################################################
# Cisco AI Defense Hybrid Connector - AWS Network Resources
#################################################################

module "vpc" {
  source         = "../../terraform-modules/aws-modules/vpc"
  create_vpc     = !var.use_existing_network
  vpc_name       = var.use_existing_network ? var.existing_network_name : "${var.name_prefix}-vpc-1"
  vpc_cidrs      = [var.vpc_cidr]
  create_subnets = true
  subnet_netmask = var.subnet_netmask
  subnet_names = [
    "${var.name_prefix}-vpc-1-pub-sub-1",
    "${var.name_prefix}-vpc-1-priv-sub-1",
  ]
  create_igw              = var.use_existing_network ? false : true
  retrieve_existing_igw   = var.use_existing_network ? true : false
  create_ngw              = [true, false]
  internet_via_igw        = [true, false]
  internet_via_ngw        = [false, true]
  availability_zone_count = 3
  tags = merge(var.tags, {
    "kubernetes.io/cluster/${random_pet.cluster_name.id}" = "shared"
  })
}

resource "aws_ec2_tag" "private_subnet_internal_elb" {
  count       = length(module.vpc.vpc_subnets[1])
  resource_id = module.vpc.vpc_subnets[1][count.index].id
  key         = "kubernetes.io/role/internal-elb"
  value       = "1"
}

resource "aws_ec2_tag" "public_subnet_elb" {
  count       = length(module.vpc.vpc_subnets[0])
  resource_id = module.vpc.vpc_subnets[0][count.index].id
  key         = "kubernetes.io/role/elb"
  value       = "1"
}
