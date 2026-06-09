output "cluster_name" {
  description = "AKS cluster name."
  value       = module.azure.cluster_name
}

output "connect_command" {
  description = "Command to configure kubectl."
  value       = module.azure.connect_command
}

output "vpc_id" {
  description = "VNet ID created for the deployment."
  value       = module.azure.vpc_id
}

output "scripts_directory" {
  description = "Path to generated deployment scripts."
  value       = module.azure.scripts_directory
}

output "combined_install_script" {
  description = "Path to the combined installation script."
  value       = module.azure.combined_install_script
}

output "ingress_fqdn" {
  description = "FQDN for the AI Defense ingress endpoint."
  value       = module.azure.ingress_fqdn
}
