#################################################################
# Cisco AI Defense Hybrid Connector - AWS/EKS Submodule Outputs
#################################################################

#################################################################
# Required Root Module Interface Outputs
#################################################################

output "cluster_name" {
  description = "Name of the deployed EKS cluster."
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "EKS API server endpoint URL."
  value       = aws_eks_cluster.main.endpoint
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "Base64-encoded cluster CA certificate for the EKS cluster."
  value       = aws_eks_cluster.main.certificate_authority[0].data
  sensitive   = true
}

output "connect_command" {
  description = "AWS CLI command to configure kubectl for the deployed EKS cluster."
  value       = "aws eks update-kubeconfig --name ${aws_eks_cluster.main.name} --region ${var.aws_region}"
}

output "vpc_id" {
  description = "ID of the VPC created for the AI Defense deployment."
  value       = module.vpc.vpc.id
}

output "scripts_directory" {
  description = "Path to the directory containing all generated and static deployment scripts."
  value       = local.scripts_dir
}

output "combined_install_script" {
  description = "Path to the combined installation script that runs all deployment steps in sequence."
  value       = local_file.eks_combined_script.filename
}

output "ingress_fqdn" {
  description = "Fully qualified domain name for the AI Defense ingress endpoint."
  value       = "${var.dns_record_name}.${var.dns_zone_name}"
}

#################################################################
# Additional EKS Outputs
#################################################################

output "oidc_provider_arn" {
  description = "ARN of the IAM OIDC identity provider created for IRSA (IAM Roles for Service Accounts)."
  value       = aws_iam_openid_connect_provider.main.arn
}

output "oidc_provider_url" {
  description = "URL of the IAM OIDC identity provider for the EKS cluster."
  value       = aws_iam_openid_connect_provider.main.url
}

output "node_role_arn" {
  description = "ARN of the IAM role assigned to the EKS worker node group."
  value       = aws_iam_role.node.arn
}

output "cluster_role_arn" {
  description = "ARN of the IAM role assigned to the EKS control plane."
  value       = aws_iam_role.cluster.arn
}
