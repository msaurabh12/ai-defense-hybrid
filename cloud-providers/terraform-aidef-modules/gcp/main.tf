#################################################################
# Cisco AI Defense Hybrid Connector - GCP/GKE Submodule
#
# Provisions a private GKE cluster with a GPU node pool for the
# Cisco AI Defense Hybrid Connector deployment. The cluster uses
# VPC-native networking backed by the VPC created in network.tf.
#
# No provider blocks are defined here; the root module is
# responsible for configuring all providers.
#################################################################

locals {
  gpu_config_map = {
    "A100" = {
      machine_type      = "a2-highgpu-1g" # 1x NVIDIA A100 40GB
      accelerator_type  = "nvidia-tesla-a100"
      accelerator_count = 1
    }
    "H100" = {
      machine_type      = "a3-highgpu-8g" # 8x NVIDIA H100 80GB
      accelerator_type  = "nvidia-h100-80gb"
      accelerator_count = 8
    }
  }

  gpu_config                 = local.gpu_config_map[var.gpu_model]
  resolved_gpu_machine_type  = var.gke_gpu_machine_type != "" ? var.gke_gpu_machine_type : local.gpu_config.machine_type
  resolved_accelerator_type  = var.gke_gpu_accelerator_type != "" ? var.gke_gpu_accelerator_type : local.gpu_config.accelerator_type
  resolved_accelerator_count = var.gke_gpu_accelerator_count > 0 ? var.gke_gpu_accelerator_count : local.gpu_config.accelerator_count
}

resource "random_pet" "gke_cluster_name" {
  prefix = "${var.name_prefix}-gke"
}

################################################################
# GKE Cluster
################################################################

resource "google_container_cluster" "main" {
  name               = random_pet.gke_cluster_name.id
  project            = var.gcp_project
  location           = var.gcp_region
  node_locations     = var.gcp_zones
  min_master_version = var.gcp_gke_node_version

  # Remove the default node pool immediately after cluster creation.
  # All workloads run on the dedicated GPU node pool defined below.
  remove_default_node_pool = true
  initial_node_count       = 1

  networking_mode = "VPC_NATIVE"
  network         = module.vpc_1.vpc.self_link
  subnetwork      = module.vpc_1.vpc_subnets[3].self_link

  ip_allocation_policy {
    cluster_secondary_range_name  = var.gke_pods_secondary_range_name
    services_secondary_range_name = var.gke_services_secondary_range_name
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = "172.16.0.0/28"
  }

  master_authorized_networks_config {
    dynamic "cidr_blocks" {
      for_each = var.gke_master_authorized_cidrs
      content {
        cidr_block   = cidr_blocks.value.cidr
        display_name = cidr_blocks.value.name
      }
    }
  }

  workload_identity_config {
    workload_pool = "${var.gcp_project}.svc.id.goog"
  }

  monitoring_config {
    enable_components = ["SYSTEM_COMPONENTS"]
    managed_prometheus {
      enabled = true
    }
  }

  deletion_protection = false

  resource_labels = merge(
    var.tags
  )
}

################################################################
# GKE GPU Node Pool
################################################################

resource "google_container_node_pool" "gpu_pool" {
  name       = var.gpu_node_pool_name
  project    = var.gcp_project
  location   = var.gcp_region
  cluster    = google_container_cluster.main.name
  node_count = var.gpu_node_count

  node_config {
    machine_type    = local.resolved_gpu_machine_type
    service_account = google_service_account.gke_node_sa.email
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]
    tags            = ["gke-node", "gpu-node"]

    guest_accelerator {
      type  = local.resolved_accelerator_type
      count = local.resolved_accelerator_count
      gpu_driver_installation_config {
        gpu_driver_version = "LATEST"
      }
    }

    gcfs_config {
      enabled = true
    }

    metadata = {
      ssh-keys                 = "${var.admin_username}:${file(var.gcp_ssh_public_key_file)}"
      disable-legacy-endpoints = "true"
    }

    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    gvnic {
      enabled = true
    }

    labels = merge(
      var.tags,
      {
        "node_group" = "dps"
        "gpu-node"   = "true"
      }
    )
  }

  upgrade_settings {
    max_surge       = 1
    max_unavailable = 0
  }
}
