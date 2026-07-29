#################################################################
# Cisco AI Defense Hybrid Connector - Azure User-Assigned Identity
#################################################################

resource "azurerm_user_assigned_identity" "main" {
  depends_on          = [module.resource_group]
  name                = var.azure_user_managed_identity_name
  location            = module.resource_group.rg.location
  resource_group_name = module.resource_group.rg.name
}

resource "azurerm_role_assignment" "contributor" {
  depends_on           = [module.resource_group]
  scope                = module.resource_group.rg.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.main.principal_id
}

# AKS requires the control plane identity to have "Managed Identity Operator"
# over itself when using a custom kubelet identity.
resource "azurerm_role_assignment" "managed_identity_operator" {
  depends_on           = [azurerm_user_assigned_identity.main]
  scope                = azurerm_user_assigned_identity.main.id
  role_definition_name = "Managed Identity Operator"
  principal_id         = azurerm_user_assigned_identity.main.principal_id
}
