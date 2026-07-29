output "cluster_name" {
  description = "EKS cluster name."
  value       = module.aws.cluster_name
}

output "connect_command" {
  description = "Command to configure kubectl."
  value       = module.aws.connect_command
}

output "vpc_id" {
  description = "VPC ID created for the deployment."
  value       = module.aws.vpc_id
}

output "scripts_directory" {
  description = "Path to generated deployment scripts."
  value       = module.aws.scripts_directory
}

output "combined_install_script" {
  description = "Path to the combined installation script."
  value       = module.aws.combined_install_script
}

output "ingress_fqdn" {
  description = "FQDN for the AI Defense ingress endpoint."
  value       = module.aws.ingress_fqdn
}
