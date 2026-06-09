############################################
# (Optional) Example: AKS subnet NSG (private east/west similar to above)
############################################
resource "azurerm_network_security_group" "nsg_aks" {
  name                = "${var.ai_def_azure_name_prefix}-aks-node-nsg"
  location            = module.rg_1.rg.location
  resource_group_name = module.rg_1.rg.name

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

  # security_rule {
  #   name                       = "allow-agw-gatewaymanager-65200-65535"
  #   priority                   = 101
  #   direction                  = "Outbound"
  #   access                     = "Allow"
  #   protocol                   = "Tcp"
  #   source_port_range          = "*"
  #   destination_port_range     = "65200-65535"
  #   source_address_prefix      = "GatewayManager"
  #   destination_address_prefix = "VirtualNetwork"
  # }
}

resource "azurerm_subnet_network_security_group_association" "assoc_aks" {
  subnet_id                 = module.vn_1.vn_subnets[1].id
  network_security_group_id = azurerm_network_security_group.nsg_aks.id
}

############################################
# - Allow VNet-to-VNet
# - Allow AzureLoadBalancer (health probes from within Azure fabric)
# - DENY everything else inbound (including Internet)
############################################
resource "azurerm_network_security_group" "nsg_ai_def_ingress" {
  name                = "${var.ai_def_azure_name_prefix}-priv-apgw-nsg"
  location            = module.rg_1.rg.location
  resource_group_name = module.rg_1.rg.name

  security_rule {
    name                       = "${var.ai_def_azure_name_prefix}-allow-vnet-inbound"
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
    name                       = "${var.ai_def_azure_name_prefix}-allow-azurelb-inbound"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix = "*"
  }

  ## Allow Explicit Public IPs
  security_rule {
    name                       = "${var.ai_def_azure_name_prefix}-allow-ingress-ips-inbound-443"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = var.allowed_ingress_ip_ranges
    destination_address_prefix = "*"
  }

  # Explicit deny for Internet → Subnet
  security_rule {
    name                       = "${var.ai_def_azure_name_prefix}-deny-internet-inbound"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  # Outbound: allow VNet, allow Azure services; deny Internet if you want to be strict.
  # Many teams keep Internet allowed for CRL/OCSP/etc. Toggle as you wish.

  security_rule {
    name                       = "${var.ai_def_azure_name_prefix}-allow-vnet-outbound"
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
    name                       = "${var.ai_def_azure_name_prefix}-allow-azurelb-outbound"
    priority                   = 110
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "AzureLoadBalancer"
  }

  # (Optional) deny Internet outbound from AppGW
  # Uncomment if you want zero egress to Internet from the gateway
  # security_rule {
  #   name                       = ""{var.ai_def_azure_name_prefix}-deny-internet-outbound"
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

resource "azurerm_subnet_network_security_group_association" "assoc_priv_sub_2" {
  subnet_id                 = module.vn_1.vn_subnets[2].id
  network_security_group_id = azurerm_network_security_group.nsg_ai_def_ingress.id
}