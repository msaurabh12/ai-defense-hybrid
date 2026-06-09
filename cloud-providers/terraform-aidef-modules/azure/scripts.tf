#################################################################
# Cisco AI Defense Hybrid Connector - Azure/AKS Script Generation
#
# Generates all deployment scripts from templates and copies
# static support files into the root-relative scripts/azure/
# directory. All scripts are ready to run after `terraform apply`.
#################################################################

locals {
  scripts_dir = "${path.root}/scripts/azure"
}

#################################################################
# Templated Scripts and Config Files
#################################################################

resource "local_file" "script_aks_connect" {
  depends_on = [azurerm_kubernetes_cluster.main]

  content = templatefile(
    "${path.module}/templates/script-aks-connect.sh.tftpl",
    {
      resource_group = module.resource_group.rg.name
      aks_cluster    = azurerm_kubernetes_cluster.main.name
    }
  )
  filename        = "${local.scripts_dir}/script-aks-connect.sh"
  file_permission = "0755"
}

resource "local_file" "script_aks_create_cert" {
  depends_on = [azurerm_kubernetes_cluster.main]

  content = templatefile(
    "${path.module}/templates/script-aks-ai-def-create-cert.sh.tftpl",
    {
      service_ip             = var.ingress_ip
      hostname               = var.dns_record_name
      domain                 = var.dns_zone_name
      use_custom_certificate = var.use_custom_certificate ? "true" : "false"
    }
  )
  filename        = "${local.scripts_dir}/script-aks-ai-def-create-cert.sh"
  file_permission = "0755"
}

resource "local_file" "script_aks_kgw" {
  depends_on = [azurerm_kubernetes_cluster.main]

  content = templatefile(
    "${path.module}/templates/script-aks-ai-def-kgw.sh.tftpl",
    {
      service_ip = var.ingress_ip
      hostname   = var.dns_record_name
      domain     = var.dns_zone_name
    }
  )
  filename        = "${local.scripts_dir}/script-aks-ai-def-kgw.sh"
  file_permission = "0755"
}

resource "local_file" "script_aks_monitor" {
  depends_on = [azurerm_kubernetes_cluster.main]

  content = templatefile(
    "${path.module}/templates/script-aks-ai-def-monitor.sh.tftpl",
    {
      resource_group = module.resource_group.rg.name
      aks_cluster    = azurerm_kubernetes_cluster.main.name
      location       = module.resource_group.rg.location
    }
  )
  filename        = "${local.scripts_dir}/script-aks-ai-def-monitor.sh"
  file_permission = "0755"
}

resource "local_file" "script_aks_combined" {
  depends_on = [azurerm_kubernetes_cluster.main]

  content = templatefile(
    "${path.module}/templates/script-aks-ai-def-combined.sh.tftpl",
    {
      scripts_dir = local.scripts_dir
    }
  )
  filename        = "${local.scripts_dir}/script-aks-ai-def-combined.sh"
  file_permission = "0755"
}

#################################################################
# Static Files Copied to Scripts Directory
#################################################################

resource "local_file" "script_cluster_prep" {
  content         = file("${path.module}/files/script-aks-ai-def-cluster-prep.sh")
  filename        = "${local.scripts_dir}/script-aks-ai-def-cluster-prep.sh"
  file_permission = "0755"
}

resource "local_file" "script_install" {
  content = templatefile("${path.module}/templates/script-aks-ai-def-install.sh.tftpl", {
    aidef_api_key      = var.aidef_api_key != "" ? var.aidef_api_key : "<Insert AI Def Install API Key>"
    install_script_dir = "${path.root}/prerequisites/aidef-install-script"
  })
  filename        = "${local.scripts_dir}/script-aks-ai-def-install.sh"
  file_permission = "0755"
}

resource "local_file" "kserve_values_yaml" {
  content         = file("${path.module}/files/aid-kserve-values.yaml")
  filename        = "${local.scripts_dir}/aid-kserve-values.yaml"
  file_permission = "0644"
}

resource "local_file" "nvidia_operator_values_yaml" {
  content         = file("${path.module}/files/aid-nvidia-operator-values.yaml")
  filename        = "${local.scripts_dir}/aid-nvidia-operator-values.yaml"
  file_permission = "0644"
}

resource "local_file" "kgw_config_yaml" {
  content         = file("${path.module}/files/aks-ingress-kgw-config.yaml")
  filename        = "${local.scripts_dir}/aks-ingress-kgw-config.yaml"
  file_permission = "0644"
}

resource "local_file" "otel_values" {
  content         = file("${path.module}/files/otel-collector-values-azure.tpl")
  filename        = "${local.scripts_dir}/otel-collector-values-azure.tpl"
  file_permission = "0644"
}

#################################################################
# Custom Certificate Files (BYOC)
#################################################################

resource "local_file" "custom_cert_public" {
  count           = var.use_custom_certificate ? 1 : 0
  content         = var.custom_cert_public
  filename        = "${local.scripts_dir}/key-files/aid-rte-onprem.crt"
  file_permission = "0600"
}

resource "local_sensitive_file" "custom_cert_private" {
  count           = var.use_custom_certificate ? 1 : 0
  content         = var.custom_cert_private
  filename        = "${local.scripts_dir}/key-files/aid-rte-onprem.key"
  file_permission = "0600"
}
