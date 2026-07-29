# ROSA Cluster Outputs

output "cluster_id" {
  description = "The ID of the ROSA cluster"
  value       = rhcs_cluster_rosa_classic.rosa_cluster.id
}

output "cluster_name" {
  description = "The name of the ROSA cluster"
  value       = rhcs_cluster_rosa_classic.rosa_cluster.name
}

output "cluster_state" {
  description = "The state of the ROSA cluster"
  value       = rhcs_cluster_rosa_classic.rosa_cluster.state
}

output "api_url" {
  description = "The API URL of the ROSA cluster"
  value       = rhcs_cluster_rosa_classic.rosa_cluster.api_url
}

output "console_url" {
  description = "The web console URL of the ROSA cluster"
  value       = rhcs_cluster_rosa_classic.rosa_cluster.console_url
}

output "domain" {
  description = "The domain of the ROSA cluster"
  value       = rhcs_cluster_rosa_classic.rosa_cluster.domain
}

# Machine Pool Information
output "gpu_worker_pool_ids" {
  description = "Map of GPU worker machine pool IDs by pool name"
  value       = { for k, v in rhcs_machine_pool.gpu_workers : k => v.id }
}

