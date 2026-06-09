#################################################################
# Cisco AI Defense Hybrid Connector - Azure Private DNS
#################################################################

# Create new private DNS zone (when NOT using existing)
resource "azurerm_private_dns_zone" "main" {
  count = var.use_existing_dns_zone ? 0 : 1

  name                = var.dns_zone_name
  resource_group_name = module.resource_group.rg.name
}

# Lookup existing private DNS zone
data "azurerm_private_dns_zone" "existing" {
  count = var.use_existing_dns_zone ? 1 : 0

  name                = var.dns_zone_name
  resource_group_name = local.dns_zone_rg
}

locals {
  dns_zone_rg   = var.use_existing_dns_zone && var.existing_dns_zone_resource_group != "" ? var.existing_dns_zone_resource_group : module.resource_group.rg.name
  dns_zone_name = var.use_existing_dns_zone ? data.azurerm_private_dns_zone.existing[0].name : azurerm_private_dns_zone.main[0].name
}

# A-record: <dns_record_name>.<dns_zone_name> -> <ingress_ip>
resource "azurerm_private_dns_a_record" "main" {
  name                = var.dns_record_name
  zone_name           = local.dns_zone_name
  resource_group_name = local.dns_zone_rg
  ttl                 = var.dns_record_ttl
  records             = [var.ingress_ip]
}

# Link the DNS zone to the AKS VNet so cluster nodes can resolve it
resource "azurerm_private_dns_zone_virtual_network_link" "main" {
  name                  = "${var.name_prefix}-vn-dns-link"
  resource_group_name   = local.dns_zone_rg
  private_dns_zone_name = local.dns_zone_name
  virtual_network_id    = module.virtual_network.vn.id
  registration_enabled  = false
}
