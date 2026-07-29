locals {
  cluster_enabled_log_types = var.cluster_enabled_log_types != null ? var.cluster_enabled_log_types : startswith(var.environment, "prod") ? ["audit"] : []
}

module "eks" {
  source = "../../../../../../thirdparty/terraform-aws-eks"

  # Conditional resource creation
  create = var.create_eks

  # Cluster configuration
  cluster_name    = local.cluster_name
  cluster_version = var.cluster_version
  iam_role_name   = local.eks_cluster_iam_role_name_base

  # Network configuration
  vpc_id     = var.vpc_id
  subnet_ids = concat(var.private_subnet_ids, var.public_subnet_ids)

  # Security and access configuration
  authentication_mode                  = "API"
  kms_key_administrators               = var.kms_key_administrators
  cluster_endpoint_public_access       = var.cluster_endpoint_public_access
  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs
  cluster_service_ipv4_cidr            = var.cluster_service_ipv4_cidr
  access_entries                       = var.access_entries
  cluster_enabled_log_types            = local.cluster_enabled_log_types

  # Environment and region info (handled by naming conventions and tags)

  # Addons
  cluster_addons = var.cluster_addons

  eks_managed_node_group_defaults = {
    iam_role_additional_policies = {
      AmazonEBSCSIDriverPolicy : "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
    }
    block_device_mappings = {
      xvda = {
        device_name = "/dev/xvda"
        ebs = {
          volume_size = 100
        }
      }
      sda1 = {
        device_name = "/dev/sda1"
        ebs = {
          volume_size = 100
        }
      }
    }
  }

  eks_managed_node_groups = var.node_groups

  cluster_security_group_additional_rules = local.cluster_sg_add_on_rules
  node_security_group_additional_rules    = var.node_security_group_additional_rules

  tags = merge(
    var.tags,
    {
      Environment = var.environment
    }
  )
}
