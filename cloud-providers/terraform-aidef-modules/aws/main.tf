#################################################################
# Cisco AI Defense Hybrid Connector - AWS/EKS Cluster
#################################################################

locals {
  gpu_instance_type_map = {
    "L40S" = "g6e.xlarge"   # 1x NVIDIA L40S 48GB
    "A100" = "p4d.24xlarge" # 8x NVIDIA A100 40GB
    "H100" = "p5.48xlarge"  # 8x NVIDIA H100 80GB
  }
  resolved_gpu_instance_type = var.eks_gpu_instance_type != "" ? var.eks_gpu_instance_type : local.gpu_instance_type_map[var.gpu_model]
}

resource "random_pet" "cluster_name" {
  prefix = "${var.name_prefix}-eks"
}

resource "aws_eks_cluster" "main" {
  name     = random_pet.cluster_name.id
  role_arn = aws_iam_role.cluster.arn
  version  = var.eks_cluster_version

  access_config {
    authentication_mode                         = "API_AND_CONFIG_MAP"
    bootstrap_cluster_creator_admin_permissions = true
  }

  vpc_config {
    subnet_ids              = [for sub in module.vpc.vpc_subnets[1] : sub.id]
    endpoint_private_access = true
    endpoint_public_access  = true
    public_access_cidrs     = var.eks_master_authorized_cidrs
    security_group_ids      = [aws_security_group.cluster.id]
  }

  depends_on = [
    aws_iam_role_policy_attachment.cluster_policy
  ]

  tags = var.tags
}

resource "aws_eks_node_group" "gpu" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = var.gpu_node_pool_name
  node_role_arn   = aws_iam_role.node.arn
  subnet_ids      = [for sub in module.vpc.vpc_subnets[1] : sub.id]

  scaling_config {
    desired_size = var.gpu_node_count
    max_size     = var.gpu_node_count + 2
    min_size     = 1
  }

  instance_types = [local.resolved_gpu_instance_type]
  ami_type       = "AL2023_x86_64_NVIDIA"

  labels = {
    "node_group" = "dps"
  }

  depends_on = [
    aws_iam_role_policy_attachment.node_policy,
    aws_iam_role_policy_attachment.cni_policy,
    aws_iam_role_policy_attachment.ecr_policy,
    aws_eks_access_entry.node,
  ]

  tags = var.tags
}
