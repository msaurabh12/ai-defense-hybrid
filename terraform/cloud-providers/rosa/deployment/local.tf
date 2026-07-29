locals {
  prefix = "ai-defense-hybrid"
  # ROSA cluster identifiers
  cluster_ids = [for i in range(1, var.cluster_count + 1) : format("%02d", i)]

  # Environment-specific OIDC configurations
  oidc_config_ids = {
    dev     = "2mgfce9v180qbegs32u3mv53v579ln6c"
    qa      = "2mgfce9v180qbegs32u3mv53v579ln6c"
    staging = "2m3nfsfh7nrfse7bscg0k2vv48eqovcp"
    prod    = "2m6f1ladi93edspageue0uhnftb613ja"
  }
  oidc_config_id = lookup(local.oidc_config_ids, var.environment, "")

  # UCS C220 M7: Intel I8562Y+ 2.8GHz 32C, 64GB RAM -> c6i.8xlarge (32 vCPU, 64GB RAM)
  compute_worker_instance_type = "c6i.8xlarge"

  # GPU pool catalog allows environments to mix multiple pool types
  gpu_pool_catalog = {
    "gpu-l40s" = {
      instance_type = "g6e.24xlarge" # 8x NVIDIA L40S GPUs
      count         = 3
      min_replicas  = 3
      max_replicas  = 3
      disk_size     = 2400
      multi_az      = true
      labels = {
        "node_group" = "gpu"
      }
      taints = [
        {
          key           = "dedicated"
          value         = "gpu-dedicated"
          schedule_type = "NoSchedule"
        }
      ]
    }

    "gpu-h100" = {
      instance_type = "p5.48xlarge" # 48x NVIDIA H100 GPUs
      count         = 1
      min_replicas  = 1
      max_replicas  = 1
      disk_size     = 2400
      multi_az      = false
      labels = {
        "node_group" = "gpu"
      }
      taints = [
        {
          key           = "dedicated"
          value         = "gpu-dedicated"
          schedule_type = "NoSchedule"
        }
      ]
    }
  }

  default_gpu_pool_names = ["gpu-l40s"]

  # Per-environment pool selections (environments can list multiple pool keys)
  environment_gpu_pool_names = {
    dev = ["gpu-h100"]
    qa  = ["gpu-h100"]
  }

  selected_gpu_pool_names = lookup(local.environment_gpu_pool_names, var.environment, local.default_gpu_pool_names)

  gpu_worker_pools = {
    for pool_name in local.selected_gpu_pool_names :
    pool_name => local.gpu_pool_catalog[pool_name]
  }
}
