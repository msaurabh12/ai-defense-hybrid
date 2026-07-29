

## Create Azure User Assigned Identity to be applied to cluster.
## Comment out the two resource blocks below if importing a pre-build user-managed identity.
resource "azurerm_user_assigned_identity" "aidef_cluster_identity" {
  depends_on = [module.rg_1]

  name                = var.ai_def_azure_user_managed_identity_name
  location            = module.rg_1.rg.location
  resource_group_name = module.rg_1.rg.name
}

resource "azurerm_role_assignment" "aidef_cluster_identity_assignment" {
  depends_on = [module.rg_1]

  scope                = module.rg_1.rg.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.aidef_cluster_identity.id
}

## Import Azure User Assigned Identity to be applied to cluster.
## Comment the blocks above if using a pre-build user-managed identity.
## Be sure to edit the "ai_def_azure_user_managed_identity_name" variable to reference the name of the pre-build identity

data "azurerm_user_assigned_identity" "aidef_cluster_identity" {
  depends_on          = [module.rg_1]
  name                = var.ai_def_azure_user_managed_identity_name
  resource_group_name = module.rg_1.rg.name
}
