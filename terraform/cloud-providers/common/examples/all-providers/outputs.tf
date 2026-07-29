#################################################################
# AWS Outputs
#################################################################

output "aws_cluster_name" {
  description = "Name of the deployed EKS cluster."
  value       = module.aws.cluster_name
}

output "aws_connect_command" {
  description = "CLI command to configure kubectl for EKS."
  value       = module.aws.connect_command
}

output "aws_vpc_id" {
  description = "AWS VPC ID."
  value       = module.aws.vpc_id
}

output "aws_scripts_directory" {
  description = "Path to generated AWS deployment scripts."
  value       = module.aws.scripts_directory
}

output "aws_combined_install_script" {
  description = "Path to the AWS combined installation script."
  value       = module.aws.combined_install_script
}

output "aws_ingress_fqdn" {
  description = "FQDN for the AWS AI Defense ingress endpoint."
  value       = module.aws.ingress_fqdn
}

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
  description = "Summary of all deployments for quick reference."
  value = {
    aws = {
      cluster  = module.aws.cluster_name
      endpoint = module.aws.ingress_fqdn
      scripts  = module.aws.scripts_directory
    }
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
