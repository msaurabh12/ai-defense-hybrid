
# ROSA OpenShift Classic Cluster Configuration

data "aws_caller_identity" "current" {}

module "rosa_cluster" {
  for_each = toset(local.cluster_ids)
  source   = "../modules/rosa"

  cluster_name      = "aid-rosa-${var.environment}-${each.key}"
  environment       = var.environment
  region            = var.region
  aws_account_id    = data.aws_caller_identity.current.account_id
  openshift_version = var.openshift_version
  rosa_creator_arn  = "arn:aws:iam::422940237045:role/sre-terraform"

  # Network configuration - use created VPC (private cluster only)
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids

  # ROSA Account Roles (created via 'rosa create account-roles --mode auto')
  installer_role_arn     = "arn:aws:iam::422940237045:role/ManagedOpenShift-Installer-Role"
  support_role_arn       = "arn:aws:iam::422940237045:role/ManagedOpenShift-Support-Role"
  worker_role_arn        = "arn:aws:iam::422940237045:role/ManagedOpenShift-Worker-Role"
  control_plane_role_arn = "arn:aws:iam::422940237045:role/ManagedOpenShift-ControlPlane-Role"

  # OIDC and Operator Roles - environment-specific
  oidc_config_id       = local.oidc_config_id
  operator_role_prefix = "aid-rosa-${var.environment}-${each.key}"

  # Node configuration
  gpu_worker_pools             = local.gpu_worker_pools
  compute_worker_count         = var.compute_worker_count
  compute_worker_instance_type = local.compute_worker_instance_type

  # Network CIDR configuration
  machine_cidr = var.machine_cidr

  # Scaling configuration
  enable_autoscaling          = var.enable_autoscaling
  compute_worker_min_replicas = var.compute_worker_min_replicas
  compute_worker_max_replicas = var.compute_worker_max_replicas

  # Tags
  tags = merge(
    jsondecode(var.rosa_tags),
    jsondecode(var.environment_tags),
    var.tags,
    {
      "cluster-type"      = "rosa-classic"
      "openshift-version" = "${var.openshift_version}"
    }
  )
}