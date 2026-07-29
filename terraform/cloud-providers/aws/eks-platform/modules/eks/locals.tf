locals {
  eks_cluster_iam_role_name_base = "aidef-${var.environment}-${var.region}-eks-role"
  # Automatic cluster naming based on environment/region combination
  # If a custom name is provided, use that instead
  cluster_name = var.name != null ? var.name : "ai-defense-hybrid-${var.environment}-${var.region}"

  # Merged tags combining global mandatory tags with environment-specific ones
  # This approach preserves mandatory global tags while allowing environment customization
  common_tags = merge(
    jsondecode(var.global_tags),      # Mandatory global tags (from global variable set)
    jsondecode(var.environment_tags), # Environment-specific tags
    var.tags,                         # Any additional tags passed directly
    {
      Region    = var.region, # Always add region tag
      Component = "eks"       # Component-specific tag
    }
  )

  #### Add on Cluster SG rules
  ### Update the new rules here to attach it with Cluster and Node Security Group
  cluster_sg_add_on_rules = {
    bastions = {
      type      = "ingress"
      protocol  = "TCP"
      from_port = 443
      to_port   = 443
      cidr_blocks = [
        # when creating/destroying/updating ec2 instances the new private IPs must go here to have access to cluster
        "10.200.0.189/32", # aidevelopers US bastion
        "10.200.0.184/32", # US SRE bastion
        "10.200.0.110/32", # sre-contractor bastion
        "10.200.1.31/32",  # ri-sre-team bastion
        "10.200.1.163/32"  # asig bastion
      ]
    }
    # additional cluster rules can be added here per need on VPC peering setup/SRE tools
  }
}
