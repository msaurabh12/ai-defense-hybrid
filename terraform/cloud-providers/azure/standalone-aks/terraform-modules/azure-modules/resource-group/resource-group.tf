## Create Resource Group

resource "azurerm_resource_group" "rg" {
  count    = var.create_rg == true ? 1 : 0
  name     = var.rg_name
  location = var.rg_location

  tags = merge(
    var.tags,
    var.module_tags
  )
}
## Retrieve Existing Resource Group

data "azurerm_resource_group" "rg_existing" {
  count = var.create_rg == false ? 1 : 0
  name  = var.rg_name
}