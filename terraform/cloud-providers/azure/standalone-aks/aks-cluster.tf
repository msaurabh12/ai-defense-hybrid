resource "random_pet" "az_k8_cluster_name" {
  prefix = "${var.ai_def_azure_name_prefix}-cluster"
}

resource "random_pet" "az_k8_cluster_dns_prefix" {
  prefix = "${var.ai_def_azure_name_prefix}-dns"
}

resource "azurerm_kubernetes_cluster" "ai_def_cluster" {
  name                = random_pet.az_k8_cluster_name.id
  location            = module.rg_1.rg.location
  resource_group_name = module.rg_1.rg.name
  dns_prefix          = random_pet.az_k8_cluster_dns_prefix.id

  identity {
    type         = "UserAssigned"
    identity_ids = ["/subscriptions/7bb42d27-feb3-4e97-b730-9a93ef5c2062/resourceGroups/AI-Def-GV-RG-1/providers/Microsoft.ManagedIdentity/userAssignedIdentities/${data.azurerm_user_assigned_identity.aidef_cluster_identity.name}"]
  }


  kubelet_identity {
    client_id                 = data.azurerm_user_assigned_identity.aidef_cluster_identity.client_id
    object_id                 = data.azurerm_user_assigned_identity.aidef_cluster_identity.principal_id
    user_assigned_identity_id = "/subscriptions/7bb42d27-feb3-4e97-b730-9a93ef5c2062/resourceGroups/AI-Def-GV-RG-1/providers/Microsoft.ManagedIdentity/userAssignedIdentities/${data.azurerm_user_assigned_identity.aidef_cluster_identity.name}"
  }

  default_node_pool {
    name           = lower(var.aks_gpu_node_pool_name)
    vm_size        = var.aks_gpu_node_pool_vm_type
    node_count     = var.aks_gpu_node_pool_count
    vnet_subnet_id = module.vn_1.vn_subnets[1].id
    gpu_driver     = "None"

    upgrade_settings {
      drain_timeout_in_minutes      = 0
      max_surge                     = "10%"
      node_soak_duration_in_minutes = 0
    }
  }
  linux_profile {
    admin_username = var.ai_def_cluster_username

    ssh_key {
      key_data = data.azurerm_ssh_public_key.ssh_key_import.public_key
    }
  }

  api_server_access_profile {
    authorized_ip_ranges = var.ai_def_cluster_access_ips
  }

  tags = merge(
    var.tags
  )
}

########################################
## Outputs
########################################

output "kubernetes_cluster_name" {
  value = azurerm_kubernetes_cluster.ai_def_cluster.name
}

output "client_certificate" {
  value     = azurerm_kubernetes_cluster.ai_def_cluster.kube_config[0].client_certificate
  sensitive = true
}

output "client_key" {
  value     = azurerm_kubernetes_cluster.ai_def_cluster.kube_config[0].client_key
  sensitive = true
}

output "cluster_ca_certificate" {
  value     = azurerm_kubernetes_cluster.ai_def_cluster.kube_config[0].cluster_ca_certificate
  sensitive = true
}

output "cluster_password" {
  value     = azurerm_kubernetes_cluster.ai_def_cluster.kube_config[0].password
  sensitive = true
}

output "cluster_username" {
  value     = azurerm_kubernetes_cluster.ai_def_cluster.kube_config[0].username
  sensitive = true
}

output "host" {
  value     = azurerm_kubernetes_cluster.ai_def_cluster.kube_config[0].host
  sensitive = true
}

output "kube_config" {
  value     = azurerm_kubernetes_cluster.ai_def_cluster.kube_config_raw
  sensitive = true
}