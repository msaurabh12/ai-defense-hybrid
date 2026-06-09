############################################
# Resources
############################################

# Private DNS zone (e.g., gruveai.com)
resource "azurerm_private_dns_zone" "zone" {
  name                = var.private_dns_zone_name
  resource_group_name = module.rg_1.rg.name
}

# A-record: aid-rte-onprem.gruveai.com -> <ai_def_ingress_ip>
resource "azurerm_private_dns_a_record" "appgw_record" {
  name                = var.record_name
  zone_name           = azurerm_private_dns_zone.zone.name
  resource_group_name = module.rg_1.rg.name
  ttl                 = var.a_record_ttl
  records             = [var.ai_def_ingress_ip]
}

# Link the zone to each VNet that must resolve it (AKS VNet, jumpbox, hubs, spokes)
resource "azurerm_private_dns_zone_virtual_network_link" "links" {
  #  for_each              = { for idx, vnet_id in var.vnet_ids : idx => vnet_id }
  name                  = "${var.ai_def_azure_name_prefix}-VN-DNS-Link"
  resource_group_name   = module.rg_1.rg.name
  private_dns_zone_name = azurerm_private_dns_zone.zone.name
  virtual_network_id    = module.vn_1.vn.id

  # Keep this false unless you're linking a spoke where VMs create records automatically.
  registration_enabled = false
}
