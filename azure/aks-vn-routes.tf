############################################
# Public Subnet Routes
############################################

resource "azurerm_route" "pub_subnet_local_vn_rts" {
  count               = 1
  name                = "${var.ai_def_azure_name_prefix}-pub-sub-${count.index + 1}-local-vn-rt"
  resource_group_name = module.rg_1.rg.name
  route_table_name    = module.vn_1.vn_subnet_rtables[count.index].name
  address_prefix      = var.ai_def_vnet_cidr_range
  next_hop_type       = "VnetLocal"
}

resource "azurerm_route" "pub_subnet_internet_rts" {
  count               = 1
  name                = "${var.ai_def_azure_name_prefix}-pub-internet-rt"
  resource_group_name = module.rg_1.rg.name
  route_table_name    = module.vn_1.vn_subnet_rtables[count.index].name
  address_prefix      = "0.0.0.0/0"
  next_hop_type       = "Internet"
}

############################################
# Private Subnet Routes
############################################

resource "azurerm_route" "priv_subnet_local_vn_rts" {
  count               = 2
  name                = "${var.ai_def_azure_name_prefix}-priv-sub-${count.index + 1}-local-vn-rt"
  resource_group_name = module.rg_1.rg.name
  route_table_name    = module.vn_1.vn_subnet_rtables[count.index + 1].name
  address_prefix      = var.ai_def_vnet_cidr_range
  next_hop_type       = "VnetLocal"
}