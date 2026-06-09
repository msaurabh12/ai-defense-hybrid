################################################################################################################################
# Create Virtual Network
################################################################################################################################

## Virtual Network

resource "azurerm_virtual_network" "vn_new" {
  count               = var.create_vn == true ? 1 : 0
  name                = var.vn_name
  resource_group_name = var.vn_rg.name
  address_space       = var.vn_cidrs
  location            = local.vn_location

  tags = merge(
    var.tags,
    var.module_tags
  )
}

## Subnet

module "subnets_new" {
  count             = var.create_subnets == true ? length(var.subnet_names) : 0
  source            = "./subnets"
  subnet_rg         = var.vn_rg
  subnet_vn         = local.vn
  subnet_name       = var.subnet_names[count.index]
  subnet_delegation = var.subnet_delegation[count.index]
  subnet_cidr       = local.subnet_cidrs[count.index]
  #  create_ngw                           = var.create_ngw[count.index]
}
