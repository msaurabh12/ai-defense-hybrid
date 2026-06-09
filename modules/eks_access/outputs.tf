output "access_entries" {
  description = "Map of access entries generated based on environment type"
  value       = local.eks_access_entries
}
