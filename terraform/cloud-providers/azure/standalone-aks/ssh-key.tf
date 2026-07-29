data "azurerm_ssh_public_key" "ssh_key_import" {
  name                = var.ssh_key_name
  resource_group_name = module.rg_1.rg.name
}