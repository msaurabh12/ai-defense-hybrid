#################################################################
# Azure Outputs
#################################################################

output "azure_cluster_name" {
  description = "Name of the deployed AKS cluster."
  value       = module.azure.cluster_name
}

output "azure_connect_command" {
  description = "CLI command to configure kubectl for AKS."
  value       = module.azure.connect_command
}

output "azure_vpc_id" {
  description = "Azure VNet ID."
  value       = module.azure.vpc_id
}

output "azure_scripts_directory" {
  description = "Path to generated Azure deployment scripts."
  value       = module.azure.scripts_directory
}

output "azure_combined_install_script" {
  description = "Path to the Azure combined installation script."
  value       = module.azure.combined_install_script
}

output "azure_ingress_fqdn" {
  description = "FQDN for the Azure AI Defense ingress endpoint."
  value       = module.azure.ingress_fqdn
}

#################################################################
# GCP Outputs
#################################################################

output "gcp_cluster_name" {
  description = "Name of the deployed GKE cluster."
  value       = module.gcp.cluster_name
}

output "gcp_connect_command" {
  description = "CLI command to configure kubectl for GKE."
  value       = module.gcp.connect_command
}

output "gcp_vpc_id" {
  description = "GCP VPC self-link ID."
  value       = module.gcp.vpc_id
}

output "gcp_scripts_directory" {
  description = "Path to generated GCP deployment scripts."
  value       = module.gcp.scripts_directory
}

output "gcp_combined_install_script" {
  description = "Path to the GCP combined installation script."
  value       = module.gcp.combined_install_script
}

output "gcp_ingress_fqdn" {
  description = "FQDN for the GCP AI Defense ingress endpoint."
  value       = module.gcp.ingress_fqdn
}

#################################################################
# Summary
#################################################################

output "deployment_summary" {
  description = "Summary of both deployments for quick reference."
  value = {
    azure = {
      cluster  = module.azure.cluster_name
      endpoint = module.azure.ingress_fqdn
      scripts  = module.azure.scripts_directory
    }
    gcp = {
      cluster  = module.gcp.cluster_name
      endpoint = module.gcp.ingress_fqdn
      scripts  = module.gcp.scripts_directory
    }
  }
}
