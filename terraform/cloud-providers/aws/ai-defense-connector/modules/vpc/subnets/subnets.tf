
data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_subnet" "subnets_new" {
  count             = var.availability_zone_count
  vpc_id            = var.vpc.id
  cidr_block        = var.subnet_cidrs[count.index]
  availability_zone = local.availability_zones[count.index][1]

  # map_public_ip_on_launch = var.needs_internet

  tags = merge(
    { Name = "${var.subnet_name}-${local.availability_zones[count.index][1]}" },
    var.tags,
    var.module_tags
  )
}

resource "aws_route_table" "subnet_rtables" {
  count  = var.availability_zone_count
  vpc_id = var.vpc.id

  tags = merge(
    { Name = "${var.subnet_name}-Route-Table-${local.availability_zones[count.index][1]}" },
    var.tags,
    var.module_tags
  )
}

resource "aws_route_table_association" "subnet_rtable_association" {
  count          = var.availability_zone_count
  subnet_id      = aws_subnet.subnets_new[count.index].id
  route_table_id = aws_route_table.subnet_rtables[count.index].id
}

resource "aws_eip" "subnet_ngw_eip" {
  count  = var.create_ngw == true ? var.availability_zone_count : 0
  domain = "vpc"

  tags = merge(
    { Name = "${var.subnet_name}-${count.index + 1}-${local.availability_zones[count.index][1]}-NGW-EIP-${count.index + 1}" },
    var.tags,
    var.module_tags
  )
}

resource "aws_nat_gateway" "subnet_natgw" {
  count         = var.create_ngw == true ? var.availability_zone_count : 0
  allocation_id = aws_eip.subnet_ngw_eip[count.index].id
  subnet_id     = aws_subnet.subnets_new[count.index].id

  tags = merge(
    { Name = "${var.subnet_name}-${count.index + 1}-${local.availability_zones[count.index][1]}-NGW-${count.index + 1}" },
    var.tags,
    var.module_tags
  )
}

resource "aws_route" "subnet_route_igw" {
  count                  = var.internet_via_igw == true ? var.availability_zone_count : 0
  route_table_id         = aws_route_table.subnet_rtables[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = var.vpc_igw.id
  depends_on             = [aws_route_table.subnet_rtables]
}
