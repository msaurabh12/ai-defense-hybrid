data "aws_vpc" "vpc_existing" {
  count = var.create_vpc == false ? 1 : 0

  tags = { Name = var.vpc_name }
}

data "aws_subnet" "vpc_existing_subnets" {
  count = var.create_subnets == false ? length(var.subnet_names) : 0

  vpc_id = local.vpc.id
  tags   = { Name = var.subnet_names[count.index] }

  # filter {
  #   name   = "tag:Name"
  #   values = [var.vpc_subnet_names[count.index]] # insert value here
  # }
}

data "aws_route_table" "vpc_existing_subnets_rtables" {
  count     = var.create_subnets == false ? length(var.subnet_names) : 0
  subnet_id = data.aws_subnet.vpc_existing_subnets[count.index].id
}

data "aws_internet_gateway" "vpc_existing_igw" {
  count = (var.create_igw == false && contains(var.internet_via_ngw, true) == true) || var.retrieve_existing_igw == true ? 1 : 0
  filter {
    name   = "attachment.vpc-id"
    values = [local.vpc.id]
  }
}

resource "aws_vpc_ipv4_cidr_block_association" "vpc_existing_additional_cidrs" {
  count      = length(var.vpc_cidrs) > 0 && var.create_vpc == false ? length(var.vpc_cidrs) : 0
  vpc_id     = local.vpc.id
  cidr_block = var.vpc_cidrs[count.index]
}