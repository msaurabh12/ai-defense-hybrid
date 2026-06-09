resource "aws_route" "subnet_route_ngw" {
  count                  = var.internet_via_ngw == true ? var.availability_zone_count : 0
  route_table_id         = var.subnet_rtables[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = var.subnet_natgw[count.index].id
}