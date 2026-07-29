output "rg" {
  value       = var.create_rg == true ? azurerm_resource_group.rg[0] : data.azurerm_resource_group.rg_existing[0]
  description = "Resource Group"
}