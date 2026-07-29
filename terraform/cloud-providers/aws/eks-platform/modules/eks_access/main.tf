# EKS Access Configuration Module
# Provides standardized access configuration for EKS clusters across environments

# Data source to get AWS account ID for ARN construction
data "aws_caller_identity" "current" {}

locals {
  # Use input variables to determine access configuration
  is_production = var.environment == "prod"

  # Select the appropriate access configuration based on environment
  access_roles = jsondecode(local.is_production ? var.prod_access : var.nonprod_access)

  # Pre-calculate role-specific configurations to simplify the main loop
  _role_specific_configs = {
    for role_name, role_config_val in local.access_roles : role_name => {
      kubernetes_groups = (
        var.environment == "prod" ?
        (role_name == "aidevelopersprod" ? ["aiteam:view", "reader"] : ["aiteam:admin"]) :
        (role_name == "aidevelopers" || role_name == "srecontractor" || role_name == "qa" ? ["aiteam:edit"] : ["aiteam:admin"])
      )
      user_name = (
        role_name == "aidevelopers" || role_name == "srecontractor" || role_name == "qa" ?
        role_config_val :
        "arn:aws:sts::${data.aws_caller_identity.current.account_id}:assumed-role/${role_config_val}:{{SessionName}}"
      )
      policy_arn = (
        role_name == "aidevelopersprod" ?
        "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy" :
        "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
      )
    }
  }

  # Map of access entries to be passed to the EKS module
  eks_access_entries = {
    for role_name, role_config in local.access_roles : role_name => {
      kubernetes_groups = local._role_specific_configs[role_name].kubernetes_groups
      principal_arn     = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${role_config}"
      user_name         = local._role_specific_configs[role_name].user_name
      policy_associations = {
        default = {
          policy_arn   = local._role_specific_configs[role_name].policy_arn
          access_scope = { type = "cluster" }
        }
      }
    }
  }
}
