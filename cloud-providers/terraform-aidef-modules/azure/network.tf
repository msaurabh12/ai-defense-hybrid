#################################################################
# Cisco AI Defense Hybrid Connector - Azure Network Resources
#################################################################

module "resource_group" {
  source      = "../../terraform-modules/azure-modules/resource-group"
  create_rg   = !var.use_existing_resource_group
  rg_name     = var.azure_resource_group_name
  rg_location = var.azure_region
  tags        = var.tags
}

module "virtual_network" {
  source         = "../../terraform-modules/azure-modules/virtual-network"
  vn_rg          = module.resource_group.rg
  create_vn      = !var.use_existing_network
  vn_name        = var.use_existing_network ? var.existing_network_name : "${var.name_prefix}-vn-1"
  vn_cidrs       = [var.vpc_cidr]
  create_subnets = true
  subnet_netmask = var.subnet_netmask
  subnet_names = [
    "${var.name_prefix}-vn-1-pub-sub-1",
    "${var.name_prefix}-vn-1-priv-sub-1",
    "${var.name_prefix}-vn-1-priv-sub-2"
  ]
  subnet_delegation = [false, false, false]
  tags              = var.tags
}
