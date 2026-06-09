output "vn" {
  value       = var.create_vn == true ? azurerm_virtual_network.vn_new[0] : data.azurerm_virtual_network.vn_existing[0]
  description = "vn"
}

output "vn_subnets" {
  value       = var.create_subnets == true ? module.subnets_new.*.subnets : data.azurerm_subnet.vn_existing_subnets
  description = "Subnets from vn"
}

output "vn_subnet_rtables" {
  value       = var.create_subnets == true ? module.subnets_new.*.subnets_rtables : data.azurerm_subnet.vn_existing_subnets.*.route_table_name
  description = "Subnets Route Tables"
}

output "vn_subnet_rtable_ids" {
  value       = var.create_subnets == true ? module.subnets_new.*.subnets_rtables.id : data.azurerm_subnet.vn_existing_subnets.*.route_table_id
  description = "Subnets Route Tables"
}

output "vn_subnet_cidrs" {
  value = local.subnet_cidrs
}
