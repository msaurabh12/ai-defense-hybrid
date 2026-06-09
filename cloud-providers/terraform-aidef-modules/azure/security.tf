#################################################################
# Cisco AI Defense Hybrid Connector - Azure Network Security Groups
#################################################################

############################################
# AKS Node NSG - Private east/west traffic
############################################
resource "azurerm_network_security_group" "nsg_aks" {
  name                = "${var.name_prefix}-aks-node-nsg"
  location            = module.resource_group.rg.location
  resource_group_name = module.resource_group.rg.name

  security_rule {
    name                       = "allow-vnet-inbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }

  security_rule {
    name                       = "allow-azurelb-inbound"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "allow-vnet-outbound"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }

  security_rule {
    name                       = "allow-azurelb-outbound"
    priority                   = 110
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "AzureLoadBalancer"
  }
}

resource "azurerm_subnet_network_security_group_association" "assoc_aks" {
  subnet_id                 = module.virtual_network.vn_subnets[1].id
  network_security_group_id = azurerm_network_security_group.nsg_aks.id
}

############################################
# Ingress NSG
# - Allow VNet-to-VNet
# - Allow AzureLoadBalancer (health probes from within Azure fabric)
# - DENY everything else inbound (including Internet)
############################################
resource "azurerm_network_security_group" "nsg_ingress" {
  name                = "${var.name_prefix}-priv-apgw-nsg"
  location            = module.resource_group.rg.location
  resource_group_name = module.resource_group.rg.name

  security_rule {
    name                       = "${var.name_prefix}-allow-vnet-inbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }

  security_rule {
    name                       = "${var.name_prefix}-allow-azurelb-inbound"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix = "*"
  }

  # Explicit deny for Internet -> Subnet
  security_rule {
    name                       = "${var.name_prefix}-deny-internet-inbound"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  # Outbound: allow VNet traffic
  security_rule {
    name                       = "${var.name_prefix}-allow-vnet-outbound"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }

  security_rule {
    name                       = "${var.name_prefix}-allow-azurelb-outbound"
    priority                   = 110
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "AzureLoadBalancer"
  }

  # (Optional) deny Internet outbound from the ingress subnet
  # Uncomment if you want zero egress to Internet from this subnet
  # security_rule {
  #   name                       = "${var.name_prefix}-deny-internet-outbound"
  #   priority                   = 200
  #   direction                  = "Outbound"
  #   access                     = "Deny"
  #   protocol                   = "*"
  #   source_port_range          = "*"
  #   destination_port_range     = "*"
  #   source_address_prefix      = "*"
  #   destination_address_prefix = "Internet"
  # }
}

resource "azurerm_subnet_network_security_group_association" "assoc_ingress" {
  subnet_id                 = module.virtual_network.vn_subnets[2].id
  network_security_group_id = azurerm_network_security_group.nsg_ingress.id
}
