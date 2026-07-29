#################################################################
# Cisco AI Defense Hybrid Connector - Azure/AKS Cluster
#################################################################

locals {
  gpu_vm_type_map = {
    "A100" = "Standard_NC24ads_A100_v4" # 1x NVIDIA A100 80GB
    "H100" = "Standard_NC40ads_H100_v5" # 1x NVIDIA H100 NVL 94GB
  }
  resolved_gpu_vm_type = var.aks_gpu_vm_type != "" ? var.aks_gpu_vm_type : local.gpu_vm_type_map[var.gpu_model]
}

resource "random_pet" "cluster_name" {
  prefix = "${var.name_prefix}-aks"
}

resource "random_pet" "dns_prefix" {
  prefix = "${var.name_prefix}-dns"
}

resource "azurerm_kubernetes_cluster" "main" {
  name                = random_pet.cluster_name.id
  location            = module.resource_group.rg.location
  resource_group_name = module.resource_group.rg.name
  dns_prefix          = random_pet.dns_prefix.id

  oidc_issuer_enabled       = true
  workload_identity_enabled = true

  depends_on = [
    azurerm_role_assignment.contributor,
    azurerm_role_assignment.managed_identity_operator,
  ]

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.main.id]
  }

  kubelet_identity {
    client_id                 = azurerm_user_assigned_identity.main.client_id
    object_id                 = azurerm_user_assigned_identity.main.principal_id
    user_assigned_identity_id = azurerm_user_assigned_identity.main.id
  }

  default_node_pool {
    name           = lower(var.gpu_node_pool_name)
    vm_size        = local.resolved_gpu_vm_type
    node_count     = var.gpu_node_count
    vnet_subnet_id = module.virtual_network.vn_subnets[1].id
    gpu_driver     = "None"

    upgrade_settings {
      drain_timeout_in_minutes      = 0
      max_surge                     = "10%"
      node_soak_duration_in_minutes = 0
    }
  }

  linux_profile {
    admin_username = var.admin_username
    ssh_key {
      key_data = local.ssh_public_key
    }
  }

  api_server_access_profile {
    authorized_ip_ranges = var.aks_master_authorized_cidrs
  }

  tags = var.tags
}

# When azure_ssh_key_name is provided, look up the existing SSH key.
# Otherwise, generate a new key pair automatically.
data "azurerm_ssh_public_key" "main" {
  count               = var.azure_ssh_key_name != "" ? 1 : 0
  name                = var.azure_ssh_key_name
  resource_group_name = module.resource_group.rg.name
}

resource "tls_private_key" "ssh" {
  count     = var.azure_ssh_key_name == "" ? 1 : 0
  algorithm = "RSA"
  rsa_bits  = 4096
}

locals {
  ssh_public_key = var.azure_ssh_key_name != "" ? data.azurerm_ssh_public_key.main[0].public_key : tls_private_key.ssh[0].public_key_openssh
}
