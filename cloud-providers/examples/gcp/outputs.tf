output "cluster_name" {
  description = "GKE cluster name."
  value       = module.gcp.cluster_name
}

output "connect_command" {
  description = "Command to configure kubectl."
  value       = module.gcp.connect_command
}

output "vpc_id" {
  description = "VPC self-link ID."
  value       = module.gcp.vpc_id
}

output "scripts_directory" {
  description = "Path to generated deployment scripts."
  value       = module.gcp.scripts_directory
}

output "combined_install_script" {
  description = "Path to the combined installation script."
  value       = module.gcp.combined_install_script
}

output "ingress_fqdn" {
  description = "FQDN for the AI Defense ingress endpoint."
  value       = module.gcp.ingress_fqdn
}
