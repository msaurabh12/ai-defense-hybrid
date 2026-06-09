## Resource Group Creation
module "rg_1" {
  source      = "./terraform-modules/azure-modules/resource-group"
  create_rg   = true
  rg_name     = var.resource_group_name
  rg_location = var.azure_region
  tags        = var.tags
}

# Create Virtual Networks

module "vn_1" {
  source         = "./terraform-modules/azure-modules/virtual-network"
  vn_rg          = module.rg_1.rg
  create_vn      = true
  vn_name        = "${var.ai_def_azure_name_prefix}-VN-1"
  vn_cidrs       = [var.ai_def_vnet_cidr_range]
  create_subnets = true
  subnet_netmask = var.ai_def_vnet_subnets_netmask
  subnet_names = ["${var.ai_def_azure_name_prefix}-VN-1-Pub-Sub-1",
    "${var.ai_def_azure_name_prefix}-VN-1-Priv-Sub-1",
    "${var.ai_def_azure_name_prefix}-VN-1-Priv-Sub-2"
  ]
  subnet_delegation = [false, false, false]
  tags              = var.tags
}