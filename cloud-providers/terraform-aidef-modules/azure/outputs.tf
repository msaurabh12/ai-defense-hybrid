#################################################################
# Cisco AI Defense Hybrid Connector - Azure/AKS Submodule Outputs
#################################################################

#################################################################
# Required Root Module Interface Outputs
#################################################################

output "cluster_name" {
  description = "Name of the deployed AKS cluster."
  value       = azurerm_kubernetes_cluster.main.name
}

output "cluster_endpoint" {
  description = "AKS API server host URL."
  value       = azurerm_kubernetes_cluster.main.kube_config[0].host
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "Base64-encoded cluster CA certificate for the AKS cluster."
  value       = azurerm_kubernetes_cluster.main.kube_config[0].cluster_ca_certificate
  sensitive   = true
}

output "connect_command" {
  description = "az CLI command to configure kubectl for the deployed AKS cluster."
  value       = "az aks get-credentials --resource-group ${module.resource_group.rg.name} --name ${azurerm_kubernetes_cluster.main.name}"
}

output "vpc_id" {
  description = "Azure Virtual Network ID created for the AI Defense deployment."
  value       = module.virtual_network.vn.id
}

output "scripts_directory" {
  description = "Path to the directory containing all generated and static deployment scripts."
  value       = local.scripts_dir
}

output "combined_install_script" {
  description = "Path to the combined installation script that runs all deployment steps in sequence."
  value       = local_file.script_aks_combined.filename
}

output "ingress_fqdn" {
  description = "Fully qualified domain name for the AI Defense ingress endpoint."
  value       = "${var.dns_record_name}.${var.dns_zone_name}"
}

#################################################################
# Additional AKS kube_config Outputs
#################################################################

output "client_certificate" {
  description = "Base64-encoded client certificate from the AKS kube_config."
  value       = azurerm_kubernetes_cluster.main.kube_config[0].client_certificate
  sensitive   = true
}

output "client_key" {
  description = "Base64-encoded client key from the AKS kube_config."
  value       = azurerm_kubernetes_cluster.main.kube_config[0].client_key
  sensitive   = true
}

output "cluster_password" {
  description = "Cluster admin password from the AKS kube_config."
  value       = azurerm_kubernetes_cluster.main.kube_config[0].password
  sensitive   = true
}

output "cluster_username" {
  description = "Cluster admin username from the AKS kube_config."
  value       = azurerm_kubernetes_cluster.main.kube_config[0].username
  sensitive   = true
}

output "kube_config" {
  description = "Raw kubeconfig file content for the AKS cluster."
  value       = azurerm_kubernetes_cluster.main.kube_config_raw
  sensitive   = true
}
