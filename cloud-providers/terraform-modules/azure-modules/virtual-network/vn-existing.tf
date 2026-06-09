data "azurerm_virtual_network" "vn_existing" {
  count               = var.create_vn == false ? 1 : 0
  name                = var.vn_name
  resource_group_name = var.vn_rg.name
}

data "azurerm_subnet" "vn_existing_subnets" {
  count                = var.create_subnets == false ? length(var.subnet_names) : 0
  name                 = var.subnet_names[count.index]
  virtual_network_name = var.vn_name
  resource_group_name  = var.vn_rg.name
}

# data "azurerm_route_table" "example" {
#   count               = var.create_subnets == false ? length(var.subnet_names) : 0
#   id                  = data.azurerm_subnet.vn_existing_subnets.*.route_table_id
#   resource_group_name = var.vn_rg.name
# }