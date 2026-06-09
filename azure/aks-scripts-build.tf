#########################################
# AKS Connect Script Creation
#########################################

resource "local_file" "aks_connect_script" {
  depends_on = [
    azurerm_kubernetes_cluster.ai_def_cluster
  ]
  content = templatefile(
    "script-templates/template-script-aks-connect.tpl",
    {
      resource_group = module.rg_1.rg.name
      aks_cluster    = azurerm_kubernetes_cluster.ai_def_cluster.name
    }
  )
  filename = "script-aks-connect.sh"
}

resource "local_file" "aks_ai_def_create_cert_script" {
  depends_on = [
    azurerm_kubernetes_cluster.ai_def_cluster
  ]
  content = templatefile(
    "script-templates/template-script-aks-ai-def-create-cert.tpl",
    {
      ai-def-service-ip = var.ai_def_ingress_ip
      ai-def-hostname   = var.record_name
      ai-def-domain     = var.private_dns_zone_name
    }
  )
  filename = "script-aks-ai-def-create-cert.sh"
}

resource "local_file" "aks_kgw_script" {
  depends_on = [
    azurerm_kubernetes_cluster.ai_def_cluster
  ]
  content = templatefile(
    "script-templates/template-script-aks-ai-def-kgw.tpl",
    {
      ai-def-service-ip = var.ai_def_ingress_private_ip
    }
  )
  filename = "script-aks-ai-def-kgw.sh"
}