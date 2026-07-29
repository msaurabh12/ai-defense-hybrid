# VPC OUTPUTS

output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = module.vpc.vpc_cidr_block
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.vpc.private_subnet_ids
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.vpc.public_subnet_ids
}

# ROSA CLUSTER OUTPUTS

output "rosa_cluster_ids" {
  description = "Map of cluster IDs by cluster identifier"
  value = {
    for cluster_id, cluster in module.rosa_cluster :
    cluster_id => cluster.cluster_id
  }
}

output "rosa_cluster_names" {
  description = "Map of cluster names by cluster identifier"
  value = {
    for cluster_id, cluster in module.rosa_cluster :
    cluster_id => cluster.cluster_name
  }
}

output "rosa_api_urls" {
  description = "Map of API URLs by cluster identifier"
  value = {
    for cluster_id, cluster in module.rosa_cluster :
    cluster_id => cluster.api_url
  }
  sensitive = false
}

output "rosa_console_urls" {
  description = "Map of console URLs by cluster identifier"
  value = {
    for cluster_id, cluster in module.rosa_cluster :
    cluster_id => cluster.console_url
  }
  sensitive = false
}

output "rosa_cluster_id" {
  description = "ID of the first ROSA cluster (backward compatibility)"
  value       = try(values(module.rosa_cluster)[0].cluster_id, null)
}

output "rosa_cluster_name" {
  description = "Name of the first ROSA cluster (backward compatibility)"
  value       = try(values(module.rosa_cluster)[0].cluster_name, null)
}

output "rosa_cluster_state" {
  description = "Current state of the first ROSA cluster (backward compatibility)"
  value       = try(values(module.rosa_cluster)[0].cluster_state, null)
}

output "rosa_api_url" {
  description = "API URL of the first ROSA cluster (backward compatibility)"
  value       = try(values(module.rosa_cluster)[0].api_url, null)
  sensitive   = false
}

output "rosa_console_url" {
  description = "Console URL of the first ROSA cluster (backward compatibility)"
  value       = try(values(module.rosa_cluster)[0].console_url, null)
  sensitive   = false
}

output "rosa_openshift_version" {
  description = "OpenShift version of the first ROSA cluster (backward compatibility)"
  value       = try(values(module.rosa_cluster)[0].openshift_version, null)
}
