# ROSA (Red Hat OpenShift Service on AWS) Cluster Module

locals {
  # General compute worker nodes
  general_worker_instance_type = "m6i.4xlarge"

  # Cluster naming (max 15 chars for ROSA)
  cluster_name = var.cluster_name != null ? var.cluster_name : "aid-rosa-${var.environment}-${substr(var.region, -1, 1)}"
}

# Data source to get available OpenShift versions
data "rhcs_versions" "all" {}

# Data sources for private subnets only (private cluster)
data "aws_subnet" "private_subnet" {
  count = length(var.private_subnet_ids)
  id    = var.private_subnet_ids[count.index]
}

data "aws_availability_zones" "available" {
  state = "available"

  # New configuration to exclude Local Zones
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

# Data source to get the latest 4.18+ version
locals {
  available_versions = [
    for version in data.rhcs_versions.all.items : version.name
    if can(regex("^4\\.(1[8-9]|[2-9][0-9])", version.name))
  ]
  selected_version = length(local.available_versions) > 0 ? local.available_versions[0] : "4.18.0"
}

# ROSA Cluster
resource "rhcs_cluster_rosa_classic" "rosa_cluster" {
  name           = local.cluster_name
  cloud_region   = var.region
  aws_account_id = var.aws_account_id
  version        = local.selected_version
  sts = {
    role_arn         = var.installer_role_arn
    support_role_arn = var.support_role_arn
    instance_iam_roles = {
      master_role_arn = var.control_plane_role_arn
      worker_role_arn = var.worker_role_arn
    }
    operator_role_prefix = var.operator_role_prefix
    oidc_config_id       = var.oidc_config_id
  }

  # Network Configuration
  aws_subnet_ids = var.private_subnet_ids
  availability_zones = length(var.private_subnet_ids) > 0 ? (
    distinct([for subnet in data.aws_subnet.private_subnet : subnet.availability_zone])
    ) : (
    slice(data.aws_availability_zones.available.names, 0, var.multi_az == true ? 3 : 1)
  )

  # Machine CIDR for cluster nodes
  machine_cidr     = var.machine_cidr
  host_prefix      = 23
  aws_private_link = var.enable_private_link
  private          = true

  # Network Configuration for Private Cluster
  service_cidr = "172.30.0.0/16"
  pod_cidr     = "10.128.0.0/14"

  # Control Plane Configuration (3 nodes as requested)
  multi_az                    = true
  disable_workload_monitoring = false

  # Security Configuration
  etcd_encryption = true

  # Default compute nodes configured as controller nodes
  compute_machine_type = "m5.xlarge"
  replicas             = 3

  disable_scp_checks = false
  channel_group      = "stable"

  # Tags
  tags = merge(var.tags, {
    "rosa-cluster-name" = local.cluster_name
    "openshift-version" = local.selected_version
  })

  # Cluster properties
  properties = {
    rosa_creator_arn = var.rosa_creator_arn
  }


  wait_for_create_complete = true

  depends_on = [var.vpc_id]
}

# DPS Worker Machine Pool (3 nodes across 3 AZs with GPU equivalent to UCS C845A)
resource "rhcs_machine_pool" "dps_workers" {
  cluster             = rhcs_cluster_rosa_classic.rosa_cluster.id
  name                = "dps-workers"
  machine_type        = var.compute_worker_instance_type
  replicas            = var.enable_autoscaling ? null : var.compute_worker_count
  autoscaling_enabled = var.enable_autoscaling
  min_replicas        = var.enable_autoscaling ? var.compute_worker_min_replicas : null
  max_replicas        = var.enable_autoscaling ? var.compute_worker_max_replicas : null

  # Multi-AZ configuration
  multi_availability_zone = true

  # Taints for GPU workloads
  taints = [
    {
      key           = "dedicated"
      value         = "dps"
      schedule_type = "NoSchedule"
    }
  ]

  # Labels for node selection
  labels = {
    "node_group" = "dps"
  }

  # Disk configuration (equivalent to 2x1.2TB SAS drives - 2.4TB total)
  disk_size = 2400

  depends_on = [rhcs_cluster_rosa_classic.rosa_cluster]
}



# GPU Worker Machine Pools (supports multiple GPU node types)
resource "rhcs_machine_pool" "gpu_workers" {
  for_each = var.gpu_worker_pools

  cluster             = rhcs_cluster_rosa_classic.rosa_cluster.id
  name                = each.key
  machine_type        = each.value.instance_type
  replicas            = var.enable_autoscaling ? null : each.value.count
  autoscaling_enabled = var.enable_autoscaling
  min_replicas        = var.enable_autoscaling ? each.value.min_replicas : null
  max_replicas        = var.enable_autoscaling ? each.value.max_replicas : null

  # Multi-AZ configuration
  multi_availability_zone = each.value.multi_az

  # Taints from configuration
  taints = each.value.taints

  # Labels from configuration
  labels = each.value.labels

  # Disk configuration
  disk_size = each.value.disk_size

  depends_on = [rhcs_cluster_rosa_classic.rosa_cluster]
}
