# Access the Organization and Project
data "tfe_organization" "cisco-sbg-aiteam" {
  name = "SBG-AITeam"
}

# Reference existing AI Defence Project
data "tfe_project" "aws-ai-defence" {
  organization = data.tfe_organization.cisco-sbg-aiteam.name
  name         = "NonProd AWS AI Defence"
}

locals {
  terraform_version = "1.14.5"

  # Configuration map defining explicitly which environment/region combinations should have workspaces
  # This explicit approach follows infrastructure-as-code best practices and improves configuration clarity
  # Each entry represents a workspace for a specific environment and region combination
  workspace_configs = {
    # Format: "{env}-{region}" = { env = "environment_name", region = "region_name", enabled = true/false }

    # Sandbox workspaces
    "sandbox-us-west-2" = {
      env     = "sandbox"
      region  = "us-west-2"
      enabled = true
    }
    # Commented examples for future expansion
    # Preview workspaces
    "preview-us-west-2" = {
      env     = "preview"
      region  = "us-west-2"
      enabled = true
    }

    # Openshift Clusters (ROSA-based) - dedicated workspaces per environment
    "dev-us-west-2" = {
      env     = "dev"
      region  = "us-west-2"
      enabled = true
    }

    "qa-us-west-2" = {
      env     = "qa"
      region  = "us-west-2"
      enabled = true
    }

    "staging-us-west-2" = {
      env     = "staging"
      region  = "us-west-2"
      enabled = true
    }

    "prod-us-west-2" = {
      env     = "prod"
      region  = "us-west-2"
      enabled = true
    }

    # Commented examples for future expansion
    # "preview-us-east-1" = {
    #   env     = "preview"
    #   region  = "us-east-1"
    #   enabled = false  # Disabled for now, but can be enabled when needed
    # }

    # "staging-us-east-1" = {
    #   env     = "staging"
    #   region  = "us-east-1"
    #   enabled = false
    # }
    # "prod-us-west-2" = {
    #   env     = "prod"
    #   region  = "us-west-2"
    #   enabled = false
    # }
  }

  # Filter to only enabled workspaces
  enabled_workspaces = {
    for key, config in local.workspace_configs :
    key => config if config.enabled
  }

}

# Define Terraform Cloud workspaces for each enabled environment-region combination
# Direct tfe_workspace resources provide more granular control over workspace configuration
resource "tfe_workspace" "ai-defense-hybrid" {
  lifecycle {
    ignore_changes = [vcs_repo]
  }
  for_each = local.enabled_workspaces

  organization = data.tfe_organization.cisco-sbg-aiteam.name
  project_id   = data.tfe_project.aws-ai-defence.id
  name         = contains(["dev", "qa", "staging", "prod"], each.value.env) ? "ai-defense-hybrid-rosa-${each.value.env}-${each.value.region}" : "ai-defense-hybrid-${each.value.env}-${each.value.region}"
  description  = "AI Defense Hybrid - ${title(each.value.env)} Environment - ${each.value.region}"
  # Keep ROSA workspaces pinned even if manager workspace var is overridden.
  terraform_version     = local.terraform_version
  working_directory     = contains(["dev", "qa", "staging", "prod"], each.value.env) ? "terraform/cloud-providers/rosa/deployment" : "terraform/cloud-providers/aws/eks-platform/environments/${each.value.env}/${each.value.region}"
  auto_apply            = false
  allow_destroy_plan    = true
  file_triggers_enabled = true
  speculative_enabled   = true

  trigger_prefixes = contains(["dev", "qa", "staging", "prod"], each.value.env) ? ["terraform/cloud-providers/rosa/"] : []

  # VCS Integration - enabled for all environments
  dynamic "vcs_repo" {
    for_each = var.github_app_id != "" ? [1] : []
    content {
      identifier                 = "cisco-sbg/ai-sre-infra"
      branch                     = "develop"
      github_app_installation_id = var.github_app_id
      ingress_submodules         = false
    }
  }

  # Note: Variable sets will be attached to workspaces in a separate step
  # This is because the terraform_cloud module doesn't export variable set IDs
  # The module hierarchy maintains proper precedence:
  # 1. Global (lowest precedence)
  # 2. Environment-specific
  # 3. Region-specific
  # 4. Environment+Region specific (highest precedence)

  tag_names = [
    "ai-defense-hybrid",
    each.value.env,
    each.value.region
  ]
}
