#################################################################
# Cisco AI Defense Hybrid Connector - Azure VNet Route Tables
#################################################################

############################################
# Public Subnet Routes (index 0)
# - VnetLocal: route for traffic within the VNet CIDR
# - Internet:  default route for outbound internet access
############################################

resource "azurerm_route" "pub_subnet_local_vn" {
  count               = 1
  name                = "${var.name_prefix}-pub-sub-${count.index + 1}-local-vn-rt"
  resource_group_name = module.resource_group.rg.name
  route_table_name    = module.virtual_network.vn_subnet_rtables[count.index].name
  address_prefix      = var.vpc_cidr
  next_hop_type       = "VnetLocal"
}

resource "azurerm_route" "pub_subnet_internet" {
  count               = 1
  name                = "${var.name_prefix}-pub-internet-rt"
  resource_group_name = module.resource_group.rg.name
  route_table_name    = module.virtual_network.vn_subnet_rtables[count.index].name
  address_prefix      = "0.0.0.0/0"
  next_hop_type       = "Internet"
}

############################################
# Private Subnet Routes (indices 1 and 2)
# - VnetLocal only; no Internet route
############################################

resource "azurerm_route" "priv_subnet_local_vn" {
  count               = 2
  name                = "${var.name_prefix}-priv-sub-${count.index + 1}-local-vn-rt"
  resource_group_name = module.resource_group.rg.name
  route_table_name    = module.virtual_network.vn_subnet_rtables[count.index + 1].name
  address_prefix      = var.vpc_cidr
  next_hop_type       = "VnetLocal"
}
