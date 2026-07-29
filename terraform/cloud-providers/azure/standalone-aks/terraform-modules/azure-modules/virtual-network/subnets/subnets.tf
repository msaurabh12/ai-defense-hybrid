resource "azurerm_subnet" "subnets_new" {
  name                              = var.subnet_name
  resource_group_name               = var.subnet_rg.name
  virtual_network_name              = var.subnet_vn.name
  address_prefixes                  = var.subnet_cidr
  private_endpoint_network_policies = "Enabled"

  dynamic "delegation" {
    for_each = var.subnet_delegation ? [1] : []

    content {
      name = "Microsoft.Network/applicationGateways"
      service_delegation {
        name    = "Microsoft.Network/applicationGateways"
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  }
}

resource "azurerm_route_table" "subnet_rtables" {
  name                = "${var.subnet_name}-RT"
  location            = var.subnet_rg.location
  resource_group_name = var.subnet_rg.name
  #  disable_bgp_route_propagation = false ## Seems like this option is removed in the newer terraform provider

  tags = merge(
    var.tags,
    var.module_tags
  )
}

resource "azurerm_subnet_route_table_association" "subnet_rtable_association" {
  subnet_id      = azurerm_subnet.subnets_new.id
  route_table_id = azurerm_route_table.subnet_rtables.id
}

# resource "aws_eip" "subnet_ngw_eip" {
#   count = var.create_ngw == true ? var.availability_zone_count : 0
#   vpc   = true
#
#   tags = merge(
#     {Name = "${var.subnet_name}-${count.index + 1}-${local.availability_zones[count.index][1]}-NGW-EIP-${count.index + 1}"},
#     var.tags,
#     var.module_tags
#   )
# }
#
# resource "aws_nat_gateway" "subnet_natgw" {
#   count = var.create_ngw == true ? var.availability_zone_count : 0
#   allocation_id = aws_eip.subnet_ngw_eip[count.index].id
#   subnet_id     = aws_subnet.subnets_new[count.index].id
#
#   tags = merge (
#     {Name = "${var.subnet_name}-${count.index + 1}-${local.availability_zones[count.index][1]}-NGW-${count.index + 1}"},
#     var.tags,
#     var.module_tags
#   )
# }
