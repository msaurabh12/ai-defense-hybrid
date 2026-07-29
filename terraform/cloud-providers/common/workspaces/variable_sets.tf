locals {
  # Unique prefix for all variable sets to prevent conflicts in Terraform Cloud organization
  # Particularly important when multiple projects share the same TFC organization
  prefix = "ai-defense-hybrid"

  # Dynamically extract environments and regions from workspace configuration
  # This ensures variable sets are only created for environments and regions actually in use
  environments = distinct([for config in local.workspace_configs : config.env])
  regions      = distinct([for config in local.workspace_configs : config.region])

  # Map of environment+region combinations for targeted variable set configuration
  # Used to apply specific variable overrides for environment+region pairs
  env_region_pairs = {
    for key, config in local.workspace_configs : key => config
  }

  # Filter env_region_pairs to only include combinations that actually have variables defined
  env_region_pairs_with_variables = {
    for key, config in local.env_region_pairs : key => config
    if length([
      for var_name, combo_map in local.env_region_variables :
      var_name if contains(keys(combo_map), key)
    ]) > 0
  }

  # Filtered workspaces for selective global variable set application
  # Excludes dev, qa, staging, and prod environments
  # NOTE: dev/qa/staging/prod workspaces currently exist only for ROSA. Removing them here avoids assigning the
  # non-ROSA variable sets to ROSA clusters. If a vanilla EKS staging (or dev/qa) workspace is added later,
  # use a distinct env key (e.g. staging-eks) or adjust these filters so both stacks remain isolated.
  global_variable_set_workspaces = {
    for key, config in local.workspace_configs :
    key => config if config.enabled && !contains(["dev", "qa", "staging", "prod"], config.env)
  }

  # Filtered workspaces for ROSA-specific global variable set application
  # Includes dev, qa, staging, and prod environments - all of which currently correspond to ROSA-only workspaces.
  # Ensure any future non-ROSA use of these env keys either adopts a different key or updates this list.
  rosa_global_variable_set_workspaces = {
    for key, config in local.enabled_workspaces :
    key => config if contains(["dev", "qa", "staging", "prod"], config.env)
  }

  # =========================================================================
  # VARIABLE DEFINITIONS - SINGLE SOURCE OF TRUTH
  # =========================================================================

  # Define all variables in a structured, data-driven way
  # This makes it easy to see all available variables in one place

  # Global variables (apply to all environments and regions)
  global_variables = {
    # Mandatory global tags that apply to all resources across all environments
    "global_tags" = {
      value = jsonencode({
        ResourceOwner         = "Cisco SBG AI-SRE"
        DataClassification    = "Cisco Private"
        CiscoMailAlias        = "aiteam-sre-global@cisco.com"
        Managed_by            = "terraform"
        Project               = "ai-defense-hybrid"
        STO-WizEKSAutoConnect = "True"
      })
      description = "Mandatory tags applied to all resources across all environments"
      category    = "terraform"
      sensitive   = false
    }
    "terraform_version" = {
      value       = var.terraform_version
      description = "Terraform version"
      category    = "terraform"
      sensitive   = false
    }
    "cluster_endpoint_public_access" = {
      value       = "true"
      description = "Whether the Amazon EKS public API server endpoint is enabled"
      category    = "terraform"
      sensitive   = false
    }
    "cluster_service_ipv4_cidr" = {
      value       = "172.20.0.0/16"
      description = "The CIDR block to assign Kubernetes service IP addresses from"
      category    = "terraform"
      sensitive   = false
    }
    "cluster_endpoint_public_access_cidrs" = {
      value = jsonencode([
        "44.227.77.74/32",    # US-West-2 VPC NAT GATEWAY
        "151.186.183.24/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.183.87/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.182.23/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.182.87/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.181.22/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.181.86/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.180.23/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.180.87/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.177.83/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.177.21/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.178.18/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.178.82/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.176.22/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.176.85/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.179.21/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.179.85/32",  # Cisco Secure Access IPSEC/TLS VPN
        "128.107.241.160/27", # Cisco Office Sanjose
        "72.163.220.0/27",    # Cisco Office Bangalore
        "54.215.78.187/32",   # Cisco WIZ connection IP's
        "52.53.114.202/32",   # Cisco WIZ connection IP's
        "52.9.192.95/32"      # Cisco WIZ connection IP's
      ])
      description = "List of public IP CIDRs allowed to access the EKS API server endpoint (e.g., VPN IPs)"
      category    = "terraform"
      sensitive   = false
    }
    "nonprod_access" = {
      value = jsonencode({
        aidevops             = "aidevops"
        admin                = "admin"
        aidevelopers         = "aidevelopers"
        srecontractor        = "srecontractor"
        ai-defence-softserve = "ai-defence-softserve"
        jenkins-agent        = "jenkins-agent"
        st2                  = "st2"
        qacontractor         = "qacontractor"
      })
      description = "List of roles with non-production cluster access"
      category    = "terraform"
      sensitive   = false
    }
    "prod_access" = {
      value = jsonencode({
        aidevelopersprod  = "aidevelopersprod"
        admin             = "admin"
        SreAdmin          = "SreAdmin"
        srecontractorprod = "srecontractorprod"
        asig              = "asig"
        aiteam-ri-sre     = "aiteam-ri-sre"
        st2               = "st2"
      })
      description = "List of roles with production cluster access"
      category    = "terraform"
      sensitive   = false
    }
  }

  # ROSA-specific global variables (only to dev and qa environments)
  rosa_global_variables = {
    "global_tags" = {
      value = jsonencode({
        ResourceOwner      = "Cisco SBG AI-SRE"
        DataClassification = "Cisco Private"
        CiscoMailAlias     = "aiteam-sre-global@cisco.com"
        Managed_by         = "terraform"
        Project            = "ai-defense-hybrid"
      })
      description = "Mandatory tags applied to all resources across all environments"
      category    = "terraform"
      sensitive   = false
    }
    # ROSA-compliant tags (AWS tag validation requires no spaces)
    "rosa_tags" = {
      value = jsonencode({
        ResourceOwner      = "Cisco-SBG-AI-SRE"
        DataClassification = "Cisco-Private"
        CiscoMailAlias     = "aiteam-sre-global@cisco.com"
        Managed_by         = "terraform"
        Project            = "ai-defense-hybrid"
      })
      description = "Mandatory tags applied to all resources across all environments"
      category    = "terraform"
      sensitive   = false
    }
    "terraform_version" = {
      value       = var.terraform_version
      description = "Terraform version"
      category    = "terraform"
      sensitive   = false
    }
    "cluster_endpoint_public_access_cidrs" = {
      value = jsonencode([
        "44.227.77.74/32",    # US-West-2 VPC NAT GATEWAY
        "151.186.183.24/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.183.87/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.182.23/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.182.87/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.181.22/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.181.86/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.180.23/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.180.87/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.177.83/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.177.21/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.178.18/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.178.82/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.176.22/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.176.85/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.179.21/32",  # Cisco Secure Access IPSEC/TLS VPN
        "151.186.179.85/32",  # Cisco Secure Access IPSEC/TLS VPN
        "128.107.241.160/27", # Cisco Office Sanjose
        "72.163.220.0/27",    # Cisco Office Bangalore
        "54.215.78.187/32",   # Cisco WIZ connection IP's
        "52.53.114.202/32",   # Cisco WIZ connection IP's
        "52.9.192.95/32"      # Cisco WIZ connection IP's
      ])
      description = "List of public IP CIDRs allowed to access the EKS API server endpoint (e.g., VPN IPs)"
      category    = "terraform"
      sensitive   = false
    }
    "nonprod_access" = {
      value = jsonencode({
        aidevops             = "aidevops"
        admin                = "admin"
        aidevelopers         = "aidevelopers"
        srecontractor        = "srecontractor"
        ai-defence-softserve = "ai-defence-softserve"
        jenkins-agent        = "jenkins-agent"
        st2                  = "st2"
        qacontractor         = "qacontractor"
      })
      description = "List of roles with non-production cluster access"
      category    = "terraform"
      sensitive   = false
    }
  }

  # Environment-specific variables
  # Define per-environment values in a structured map for clarity
  environment_variables = {
    "environment" = {
      sandbox = {
        value       = "sandbox"
        description = "Environment name"
        category    = "terraform"
        sensitive   = false
      }
      preview = {
        value       = "preview"
        description = "Environment name"
        category    = "terraform"
        sensitive   = false
      }
      staging = {
        value       = "staging"
        description = "Environment name"
        category    = "terraform"
        sensitive   = false
      }
      dev = {
        value       = "dev"
        description = "Environment name"
        category    = "terraform"
        sensitive   = false
      }
      qa = {
        value       = "qa"
        description = "Environment name"
        category    = "terraform"
        sensitive   = false
      }
      prod = {
        value       = "prod"
        description = "Environment name"
        category    = "terraform"
        sensitive   = false
      }
    }
    # EKS cluster version per environment
    "cluster_version" = {
      sandbox = {
        value       = "1.33"
        description = "EKS cluster version for sandbox environment"
        category    = "terraform"
        sensitive   = false
      }
      preview = {
        value       = "1.33"
        description = "EKS cluster version for preview environment"
        category    = "terraform"
        sensitive   = false
      }
    }
    # ROSA VPC CIDR blocks
    "rosa_vpc_cidr" = {
      dev = {
        value       = "10.150.0.0/16"
        description = "ROSA VPC CIDR for dev environment"
        category    = "terraform"
        sensitive   = false
      }
      qa = {
        value       = "10.160.0.0/16"
        description = "ROSA VPC CIDR for qa environment"
        category    = "terraform"
        sensitive   = false
      }
      staging = {
        value       = "10.173.0.0/16"
        description = "ROSA VPC CIDR for staging environment"
        category    = "terraform"
        sensitive   = false
      }
      prod = {
        value       = "10.240.0.0/16"
        description = "ROSA VPC CIDR for prod environment"
        category    = "terraform"
        sensitive   = false
      }
    }

    "machine_cidr" = {
      dev = {
        value       = "10.150.0.0/16"
        description = "ROSA cluster machine CIDR for dev environment (matches VPC CIDR)"
        category    = "terraform"
        sensitive   = false
      }
      qa = {
        value       = "10.160.0.0/16"
        description = "ROSA cluster machine CIDR for qa environment (matches VPC CIDR)"
        category    = "terraform"
        sensitive   = false
      }
      staging = {
        value       = "10.173.0.0/16"
        description = "ROSA cluster machine CIDR for staging environment"
        category    = "terraform"
        sensitive   = false
      }
      prod = {
        value       = "10.240.0.0/16"
        description = "ROSA cluster machine CIDR for prod environment"
        category    = "terraform"
        sensitive   = false
      }
    }

    # ROSA cluster count configuration
    "cluster_count" = {
      dev = {
        value       = "1"
        description = "Number of ROSA clusters to create for dev environment"
        category    = "terraform"
        sensitive   = false
      }
      qa = {
        value       = "2"
        description = "Number of ROSA clusters to create for qa environment"
        category    = "terraform"
        sensitive   = false
      }
      staging = {
        value       = "1"
        description = "Number of ROSA clusters to create for staging environment"
        category    = "terraform"
        sensitive   = false
      }
      prod = {
        value       = "2"
        description = "Number of ROSA clusters to create for prod environment"
        category    = "terraform"
        sensitive   = false
      }
    }

    # VPC creation controls - only primary environments create VPCs
    # All other environments use the VPC from the primary environment in that region
    "is_primary_environment" = {
      sandbox = {
        value       = "true"
        description = "Whether sandbox is a primary environment (creates shared VPC)"
        category    = "terraform"
        sensitive   = false
      }
      preview = {
        value       = "false"
        description = "Whether preview is a primary environment (creates shared VPC)"
        category    = "terraform"
        sensitive   = false
      }
      staging = {
        value       = "false"
        description = "Whether staging is a primary environment (creates shared VPC)"
        category    = "terraform"
        sensitive   = false
      }
      dev = {
        value       = "false"
        description = "Whether dev is a primary environment (creates shared VPC)"
        category    = "terraform"
        sensitive   = false
      }
      qa = {
        value       = "false"
        description = "Whether qa is a primary environment (creates shared VPC)"
        category    = "terraform"
        sensitive   = false
      }
      prod = {
        value       = "false"
        description = "Whether prod is a primary environment (creates shared VPC)"
        category    = "terraform"
        sensitive   = false
      }
    }

    # Explicitly control VPC creation (overrides primary environment setting)
    "create_vpc" = {
      sandbox = {
        value       = "false"
        description = "Default to false - creation controlled by is_primary_environment"
        category    = "terraform"
        sensitive   = false
      }
      preview = {
        value       = "false"
        description = "Default to false - creation controlled by is_primary_environment"
        category    = "terraform"
        sensitive   = false
      }
      staging = {
        value       = "true"
        description = "Enable dedicated staging ROSA VPC creation"
        category    = "terraform"
        sensitive   = false
      }
      dev = {
        value       = "true"
        description = "Default to false - creation controlled by is_primary_environment"
        category    = "terraform"
        sensitive   = false
      }
      qa = {
        value       = "true"
        description = "Default to false - creation controlled by is_primary_environment"
        category    = "terraform"
        sensitive   = false
      }
      prod = {
        value       = "true"
        description = "Create a dedicated ROSA VPC for prod environment"
        category    = "terraform"
        sensitive   = false
      }
    }

    # Note: VPC CIDR blocks are now defined at the region level
    # This is because VPCs are shared across environments in the same region
    "environment_tags" = {
      sandbox = {
        value = jsonencode({
          Environment = "sandbox"
        })
        description = "Environment-specific tags for sandbox environment"
        category    = "terraform"
        sensitive   = false
      }
      preview = {
        value = jsonencode({
          Environment = "preview"
        })
        description = "Environment-specific tags for preview environment"
        category    = "terraform"
        sensitive   = false
      }
      staging = {
        value = jsonencode({
          Environment = "staging"
        })
        description = "Environment-specific tags for staging environment"
        category    = "terraform"
        sensitive   = false
      }
      dev = {
        value = jsonencode({
          Environment = "dev"
        })
        description = "Environment-specific tags for dev environment"
        category    = "terraform"
        sensitive   = false
      }
      qa = {
        value = jsonencode({
          Environment = "qa"
        })
        description = "Environment-specific tags for qa environment"
        category    = "terraform"
        sensitive   = false
      }
      prod = {
        value = jsonencode({
          Environment = "prod"
        })
        description = "Environment-specific tags for prod environment"
        category    = "terraform"
        sensitive   = false
      }
    }

    "cluster_addons" = {
      sandbox = {
        value = jsonencode({
          coredns = {
            most_recent = true
          }
          kube-proxy = {
            most_recent = true
          }
          vpc-cni = {
            addon_version = "v1.21.1-eksbuild.5"
          }
          aws-ebs-csi-driver = {
            most_recent = true
          }
        })
        description = "Cluster addons for sandbox environment"
        category    = "terraform"
        sensitive   = false
      }
      preview = {
        value = jsonencode({
          coredns = {
            most_recent = true
          }
          kube-proxy = {
            most_recent = true
          }
          vpc-cni = {
            addon_version = "v1.21.1-eksbuild.5"
          }
          aws-ebs-csi-driver = {
            most_recent = true
          }
        })
        description = "Cluster addons for preview environment"
        category    = "terraform"
        sensitive   = false
      }
      staging = {
        value = jsonencode({
          coredns = {
            most_recent = true
          }
          kube-proxy = {
            most_recent = true
          }
          vpc-cni = {
            addon_version = "v1.21.1-eksbuild.5"
          }
          aws-ebs-csi-driver = {
            most_recent = true
          }
        })
        description = "Cluster addons for staging environment"
        category    = "terraform"
        sensitive   = false
      }
    },
    "node_groups" = {
      sandbox = {
        value = jsonencode({
          "general-custom" = {
            "instance_types"             = ["m5.xlarge"],
            "ami_id"                     = "ami-06e3c60600523e93c" # devsecops-eks-1_33-al2023-2026-01-19-1768805997
            "ami_type"                   = "CUSTOM",
            "platform"                   = "al2023",
            "capacity_type"              = "ON_DEMAND",
            "enable_bootstrap_user_data" = true,
            "min_size"                   = 1,
            "desired_size"               = 1,
            "max_size"                   = 2,
            "disk_size"                  = 50,
            "labels" = {
              "node_group" = "general-custom",
              "region"     = "us-west-2"
            },
            "block_device_mappings" = {
              "xvda" = {
                "device_name" = "/dev/xvda",
                "ebs" = {
                  "volume_size" = 100
                }
              },
              "sda1" = {
                "device_name" = "/dev/sda1",
                "ebs" = {
                  "volume_size" = 100
                }
              }
            }
          },
          "gpu" = {
            "instance_types"             = ["g6e.xlarge"],
            "ami_id"                     = "ami-06a5c2d793a2fe990" # devsecops-eks-1_33-ubuntu-2026-01-19-1768806003
            "ami_type"                   = "CUSTOM",
            "capacity_type"              = "ON_DEMAND",
            "enable_bootstrap_user_data" = true,
            "min_size"                   = 1,
            "desired_size"               = 6,
            "max_size"                   = 6,
            "disk_size"                  = 100,
            "labels" = {
              "node_group" = "gpu",
              "region"     = "us-west-2"
            },
            "block_device_mappings" = {
              "xvda" = {
                "device_name" = "/dev/xvda",
                "ebs" = {
                  "volume_size" = 100
                }
              },
              "sda1" = {
                "device_name" = "/dev/sda1",
                "ebs" = {
                  "volume_size" = 100
                }
              }
            },
            "taints" = {
              "node_group" = {
                "key"    = "dedicated",
                "value"  = "gpu-dedicated",
                "effect" = "NO_SCHEDULE"
              }
            }
          },
          "dps" = {
            "instance_types"             = ["c5n.4xlarge"],
            "ami_id"                     = "ami-06e3c60600523e93c" # devsecops-eks-1_33-al2023-2026-01-19-1768805997
            "ami_type"                   = "CUSTOM",
            "platform"                   = "al2023",
            "capacity_type"              = "ON_DEMAND",
            "enable_bootstrap_user_data" = true,
            "min_size"                   = 1,
            "desired_size"               = 8,
            "max_size"                   = 10,
            "disk_size"                  = 100,
            "labels" = {
              "node_group" = "dps",
              "region"     = "us-west-2"
            },
            "block_device_mappings" = {
              "xvda" = {
                "device_name" = "/dev/xvda",
                "ebs" = {
                  "volume_size" = 100
                }
              },
              "sda1" = {
                "device_name" = "/dev/sda1",
                "ebs" = {
                  "volume_size" = 100
                }
              }
            },
            "taints" = {
              "node_group" = {
                "key"    = "dedicated",
                "value"  = "dps",
                "effect" = "NO_SCHEDULE"
              }
            }
          }
        })
        description = "Node group configurations for sandbox environment"
        category    = "terraform"
        sensitive   = false
      }
      preview = {
        value = jsonencode({
          "general-custom" = {
            "instance_types"             = ["m5.xlarge"],
            "ami_id"                     = "ami-06e3c60600523e93c" # devsecops-eks-1_33-al2023-2026-01-19-1768805997
            "ami_type"                   = "CUSTOM",
            "platform"                   = "al2023",
            "capacity_type"              = "ON_DEMAND",
            "enable_bootstrap_user_data" = true,
            "min_size"                   = 1,
            "desired_size"               = 1,
            "max_size"                   = 1,
            "disk_size"                  = 50,
            "labels" = {
              "node_group" = "general-custom",
              "region"     = "us-west-2"
            },
            "block_device_mappings" = {
              "xvda" = {
                "device_name" = "/dev/xvda",
                "ebs" = {
                  "volume_size" = 100
                }
              },
              "sda1" = {
                "device_name" = "/dev/sda1",
                "ebs" = {
                  "volume_size" = 100
                }
              }
            }
          },
          "gpu" = {
            "instance_types"             = ["g6e.xlarge"],
            "ami_id"                     = "ami-06a5c2d793a2fe990" # devsecops-eks-1_33-ubuntu-2026-01-19-1768806003
            "ami_type"                   = "CUSTOM",
            "capacity_type"              = "ON_DEMAND",
            "enable_bootstrap_user_data" = true,
            "min_size"                   = 1,
            "desired_size"               = 1,
            "max_size"                   = 1,
            "disk_size"                  = 100,
            "labels" = {
              "node_group" = "gpu",
              "region"     = "us-west-2"
            },
            "block_device_mappings" = {
              "xvda" = {
                "device_name" = "/dev/xvda",
                "ebs" = {
                  "volume_size" = 100
                }
              },
              "sda1" = {
                "device_name" = "/dev/sda1",
                "ebs" = {
                  "volume_size" = 100
                }
              }
            },
            "taints" = {
              "node_group" = {
                "key"    = "dedicated",
                "value"  = "gpu-dedicated",
                "effect" = "NO_SCHEDULE"
              }
            }
          },
          "dps" = {
            "instance_types"             = ["c5n.4xlarge"],
            "ami_id"                     = "ami-06e3c60600523e93c" # devsecops-eks-1_33-al2023-2026-01-19-1768805997
            "ami_type"                   = "CUSTOM",
            "platform"                   = "al2023",
            "capacity_type"              = "ON_DEMAND",
            "enable_bootstrap_user_data" = true,
            "min_size"                   = 1,
            "desired_size"               = 1,
            "max_size"                   = 1,
            "disk_size"                  = 100,
            "labels" = {
              "node_group" = "dps",
              "region"     = "us-west-2"
            },
            "block_device_mappings" = {
              "xvda" = {
                "device_name" = "/dev/xvda",
                "ebs" = {
                  "volume_size" = 100
                }
              },
              "sda1" = {
                "device_name" = "/dev/sda1",
                "ebs" = {
                  "volume_size" = 100
                }
              }
            },
            "taints" = {
              "node_group" = {
                "key"    = "dedicated",
                "value"  = "dps",
                "effect" = "NO_SCHEDULE"
              }
            }
          }
        })
        description = "Node group configurations for preview environment"
        category    = "terraform"
        sensitive   = false
      }
    }
  }

  # Region-specific variables - these override environment-specific ones
  region_variables = {
    "aws_region" = {
      "us-west-2" = {
        value       = "us-west-2"
        description = "AWS region"
        category    = "terraform"
        sensitive   = false
      }
      "us-east-1" = {
        value       = "us-east-1"
        description = "AWS region"
        category    = "terraform"
        sensitive   = false
      }
    }

    # VPC sharing configuration - Define primary environment for each region
    "primary_vpc_environment" = {
      "us-west-2" = {
        value       = "sandbox"
        description = "Primary environment that owns the VPC in us-west-2"
        category    = "terraform"
        sensitive   = false
      }
      "us-east-1" = {
        value       = "sandbox"
        description = "Primary environment that owns the VPC in us-east-1"
        category    = "terraform"
        sensitive   = false
      }
    }

    # Shared VPC CIDR blocks by region to ensure consistent networking
    "vpc_cidr" = {
      "us-west-2" = {
        value       = "10.130.0.0/16"
        description = "VPC CIDR for us-west-2 region"
        category    = "terraform"
        sensitive   = false
      }
      "us-east-1" = {
        value       = "10.140.0.0/16"
        description = "VPC CIDR for us-east-1 region"
        category    = "terraform"
        sensitive   = false
      }
    }

    "secondary_cidr_blocks" = {
      "us-west-2" = {
        value       = jsonencode(["10.131.0.0/16"])
        description = "Secondary CIDR blocks for us-west-2 region"
        category    = "terraform"
        sensitive   = false
      }
      "us-east-1" = {
        value       = jsonencode(["10.141.0.0/16"])
        description = "Secondary CIDR blocks for us-east-1 region"
        category    = "terraform"
        sensitive   = false
      }
    }
    "AWS_DEFAULT_REGION" = {
      "us-west-2" = {
        value       = "us-west-2"
        description = "Default AWS region"
        category    = "env"
        sensitive   = false
      }
      "us-east-1" = {
        value       = "us-east-1"
        description = "Default AWS region"
        category    = "env"
        sensitive   = false
      }
    }
  }

  # Environment+Region specific variable overrides
  # Only define these when you need to override settings from the environment or region level
  env_region_variables = {
    "kms_key_administrators" = {
      "sandbox-us-west-2" = {
        value       = jsonencode(["arn:aws:iam::422940237045:role/sre-terraform"])
        description = "List of ARNs of the KMS key administrators for sandbox-us-west-2"
        category    = "terraform"
        sensitive   = false
      }
      "preview-us-west-2" = {
        value       = jsonencode(["arn:aws:iam::422940237045:role/sre-terraform"])
        description = "List of ARNs of the KMS key administrators for preview-us-west-2"
        category    = "terraform"
        sensitive   = false
      }
      "staging-us-west-2" = {
        value       = jsonencode(["arn:aws:iam::422940237045:role/sre-terraform"])
        description = "List of ARNs of the KMS key administrators for staging-us-west-2"
        category    = "terraform"
        sensitive   = false
      }
      "preview-us-east-1" = {
        value       = jsonencode(["arn:aws:iam::422940237045:role/sre-terraform"])
        description = "List of ARNs of the KMS key administrators for preview-us-east-1"
        category    = "terraform"
        sensitive   = false
      }
    }

  }
}

# =========================================================================
# VARIABLE SET MODULES
# =========================================================================

# Global Variable Set - applies to all environments and regions (excluding dev, qa, and staging)
module "global_variable_set" {
  source = "../../../../../../modules/terraform_cloud"

  name = "${local.prefix}-global"

  # Convert from map to list of objects with key, value, hcl format
  variable_values = [
    for k, v in local.global_variables : {
      key   = k
      value = v.value
      hcl   = try(v.hcl, false)
    }
  ]
}

# ROSA Global Variable Set - applies to dev, qa, and staging environments
module "rosa_global_variable_set" {
  source = "../../../../../../modules/terraform_cloud"

  name = "${local.prefix}-rosa-global"

  # Convert from map to list of objects with key, value, hcl format
  variable_values = [
    for k, v in local.rosa_global_variables : {
      key   = k
      value = v.value
      hcl   = try(v.hcl, false)
    }
  ]
}

# Environment-Specific Variable Sets - apply to specific environments across all regions
module "environment_variable_sets" {
  for_each = toset(local.environments)

  source = "../../../../../../modules/terraform_cloud"

  name = contains(["dev", "qa", "staging", "prod"], each.key) ? "${local.prefix}-rosa-${each.key}" : "${local.prefix}-${each.key}"

  # Convert from map to list of objects with key, value, hcl format
  variable_values = [
    for var_name, env_map in local.environment_variables : {
      key   = var_name
      value = env_map[each.key].value
      hcl   = try(env_map[each.key].hcl, false)
    } if contains(keys(env_map), each.key)
  ]
}

# Region-Specific Variable Sets - apply to specific regions across all environments
module "region_variable_sets" {
  for_each = toset(local.regions)
  source   = "../../../../../../modules/terraform_cloud"
  name     = "${local.prefix}-region-${each.key}"
  variable_values = [
    for var_name, region_map in local.region_variables : {
      key   = var_name
      value = region_map[each.key].value
      hcl   = try(region_map[each.key].hcl, false)
    } if contains(keys(region_map), each.key)
  ]
}

# Environment+Region Specific Variable Sets - apply to specific environment+region combinations
module "env_region_variable_sets" {
  for_each = local.env_region_pairs_with_variables
  source   = "../../../../../../modules/terraform_cloud"
  name     = "${local.prefix}-${each.value.env}-${each.value.region}"
  variable_values = [
    for var_name, combo_map in local.env_region_variables : {
      key   = var_name
      value = combo_map["${each.value.env}-${each.value.region}"].value
      hcl   = try(combo_map["${each.value.env}-${each.value.region}"].hcl, false)
    } if contains(keys(combo_map), "${each.value.env}-${each.value.region}")
  ]
}

# =========================================================================
# VARIABLE SET ASSOCIATION
# =========================================================================

# We need to get the actual IDs of the variable sets created by the module
# Since the module doesn't output them, we'll use data sources to find them

# Reference all the variable sets we created
data "tfe_variable_set" "global" {
  name         = "${local.prefix}-global"
  organization = var.organization
  depends_on   = [module.global_variable_set]
}

data "tfe_variable_set" "rosa_global" {
  name         = "${local.prefix}-rosa-global"
  organization = var.organization
  depends_on   = [module.rosa_global_variable_set]
}

data "tfe_variable_set" "environment" {
  for_each     = toset(local.environments)
  name         = contains(["dev", "qa", "staging", "prod"], each.key) ? "${local.prefix}-rosa-${each.key}" : "${local.prefix}-${each.key}"
  organization = var.organization
  depends_on   = [module.environment_variable_sets]
}

data "tfe_variable_set" "region" {
  for_each     = toset(local.regions)
  name         = "${local.prefix}-region-${each.key}"
  organization = var.organization
  depends_on   = [module.region_variable_sets]
}

data "tfe_variable_set" "env_region" {
  for_each     = local.env_region_pairs_with_variables
  name         = "${local.prefix}-${each.value.env}-${each.value.region}"
  organization = var.organization
  depends_on   = [module.env_region_variable_sets]
}

# Reference existing aws-nonprod-tfc-auth variable set
data "tfe_variable_set" "aws_nonprod_tfc_auth" {
  name         = "aws-nonprod-tfc-auth"
  organization = "SBG-AITeam"
}

# Associate all variable sets with appropriate workspaces

# Global variable set - attach to workspaces excluding dev, qa, and staging environments
resource "tfe_workspace_variable_set" "global_association" {
  for_each        = local.global_variable_set_workspaces
  workspace_id    = tfe_workspace.ai-defense-hybrid[each.key].id
  variable_set_id = data.tfe_variable_set.global.id
}

# ROSA global variable set - attach only to dev, qa, and staging workspaces
resource "tfe_workspace_variable_set" "rosa_global_association" {
  for_each        = local.rosa_global_variable_set_workspaces
  workspace_id    = tfe_workspace.ai-defense-hybrid[each.key].id
  variable_set_id = data.tfe_variable_set.rosa_global.id
}

# Environment-specific variable sets - attach to workspaces in that environment
resource "tfe_workspace_variable_set" "environment_association" {
  for_each        = local.enabled_workspaces
  workspace_id    = tfe_workspace.ai-defense-hybrid[each.key].id
  variable_set_id = data.tfe_variable_set.environment[each.value.env].id
}

# Region-specific variable sets - attach to workspaces in that region (excluding dev, qa, staging)
resource "tfe_workspace_variable_set" "region_association" {
  for_each = {
    for key, config in local.enabled_workspaces :
    key => config if !contains(["dev", "qa", "staging", "prod"], config.env)
  }
  workspace_id    = tfe_workspace.ai-defense-hybrid[each.key].id
  variable_set_id = data.tfe_variable_set.region[each.value.region].id
}

# Environment+Region specific variable sets - attach to matching workspaces
resource "tfe_workspace_variable_set" "env_region_association" {
  for_each        = local.env_region_pairs_with_variables
  workspace_id    = tfe_workspace.ai-defense-hybrid[each.key].id
  variable_set_id = data.tfe_variable_set.env_region[each.key].id
}

# Associate the aws-nonprod-tfc-auth variable set with all workspaces
resource "tfe_workspace_variable_set" "aws_nonprod_tfc_auth_association" {
  for_each        = local.enabled_workspaces
  workspace_id    = tfe_workspace.ai-defense-hybrid[each.key].id
  variable_set_id = data.tfe_variable_set.aws_nonprod_tfc_auth.id
}
