#################################################################
# Cisco AI Defense Hybrid Connector - GCP/GKE Submodule Outputs
#################################################################

#################################################################
# Required Root Module Interface Outputs
#################################################################

output "cluster_name" {
  description = "Name of the deployed GKE cluster."
  value       = google_container_cluster.main.name
}

output "cluster_endpoint" {
  description = "GKE API server endpoint IP address."
  value       = google_container_cluster.main.endpoint
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "Base64-encoded cluster CA certificate for the GKE cluster."
  value       = google_container_cluster.main.master_auth[0].cluster_ca_certificate
  sensitive   = true
}

output "connect_command" {
  description = "gcloud CLI command to configure kubectl for the deployed GKE cluster."
  value       = "gcloud container clusters get-credentials ${google_container_cluster.main.name} --region ${var.gcp_region} --project ${var.gcp_project}"
}

output "vpc_id" {
  description = "Self-link of the GCP VPC network created for the AI Defense deployment."
  value       = module.vpc_1.vpc.id
}

output "scripts_directory" {
  description = "Path to the directory containing all generated and static deployment scripts."
  value       = local.scripts_dir
}

output "combined_install_script" {
  description = "Path to the combined installation script that runs all deployment steps in sequence."
  value       = local_file.script_gke_combined.filename
}

output "ingress_fqdn" {
  description = "Fully qualified domain name for the AI Defense ingress endpoint."
  value       = "${var.dns_record_name}.${var.dns_zone_name}"
}

#################################################################
# Additional GKE Outputs
#################################################################

output "cluster_location" {
  description = "GCP region where the GKE cluster is deployed."
  value       = google_container_cluster.main.location
}

output "node_pool_name" {
  description = "Name of the GKE GPU node pool."
  value       = google_container_node_pool.gpu_pool.name
}

output "gke_node_service_account_email" {
  description = "Email address of the GCP service account attached to GKE node pool VMs."
  value       = google_service_account.gke_node_sa.email
}

output "vpc_self_link" {
  description = "Self-link URL of the VPC network."
  value       = module.vpc_1.vpc.self_link
}

output "vpc_subnet_cidrs" {
  description = "Calculated CIDR blocks for all subnets in the VPC."
  value       = module.vpc_1.vpc_subnet_cidrs
}
