mock_provider "tfe" {}

run "workspace_runtime_floor" {
  command = plan

  variables {
    github_app_id = "gha-in-12345"
  }

  override_data {
    target = data.tfe_organization.cisco-sbg-aiteam
    values = {
      id   = "org-123"
      name = "SBG-AITeam"
    }
  }

  override_data {
    target = data.tfe_project.aws-ai-defence
    values = {
      id           = "prj-123"
      name         = "NonProd AWS AI Defence"
      organization = "SBG-AITeam"
    }
  }

  plan_options {
    target = [
      tfe_workspace.ai-defense-hybrid,
    ]
  }

  assert {
    condition     = length(tfe_workspace.ai-defense-hybrid) == length(local.enabled_workspaces)
    error_message = "Expected one tfe_workspace instance per enabled hybrid workspace."
  }

  assert {
    condition     = local.terraform_version == "1.14.5"
    error_message = "Expected local.terraform_version to be pinned to 1.14.5."
  }

  assert {
    condition     = tfe_workspace.ai-defense-hybrid["dev-us-west-2"].terraform_version == local.terraform_version
    error_message = "Expected dev ROSA workspace to use local.terraform_version."
  }

  assert {
    condition     = tfe_workspace.ai-defense-hybrid["qa-us-west-2"].terraform_version == local.terraform_version
    error_message = "Expected qa ROSA workspace to use local.terraform_version."
  }

  assert {
    condition     = tfe_workspace.ai-defense-hybrid["staging-us-west-2"].terraform_version == local.terraform_version
    error_message = "Expected staging ROSA workspace to use local.terraform_version."
  }

  assert {
    condition     = tfe_workspace.ai-defense-hybrid["prod-us-west-2"].terraform_version == local.terraform_version
    error_message = "Expected prod ROSA workspace to use local.terraform_version."
  }

  assert {
    condition     = contains(keys(tfe_workspace.ai-defense-hybrid), "dev-us-west-2")
    error_message = "Expected dev-us-west-2 workspace to be included in enabled hybrid workspaces."
  }
}

run "workspace_runtime_floor_with_override" {
  command = plan

  variables {
    github_app_id     = "gha-in-12345"
    terraform_version = "1.9.0"
  }

  override_data {
    target = data.tfe_organization.cisco-sbg-aiteam
    values = {
      id   = "org-123"
      name = "SBG-AITeam"
    }
  }

  override_data {
    target = data.tfe_project.aws-ai-defence
    values = {
      id           = "prj-123"
      name         = "NonProd AWS AI Defence"
      organization = "SBG-AITeam"
    }
  }

  plan_options {
    target = [
      tfe_workspace.ai-defense-hybrid,
    ]
  }

  assert {
    condition     = tfe_workspace.ai-defense-hybrid["dev-us-west-2"].terraform_version == local.terraform_version
    error_message = "Expected dev ROSA workspace to stay pinned to local.terraform_version even with override."
  }

  assert {
    condition     = tfe_workspace.ai-defense-hybrid["qa-us-west-2"].terraform_version == local.terraform_version
    error_message = "Expected qa ROSA workspace to stay pinned to local.terraform_version even with override."
  }

  assert {
    condition     = tfe_workspace.ai-defense-hybrid["staging-us-west-2"].terraform_version == local.terraform_version
    error_message = "Expected staging ROSA workspace to stay pinned to local.terraform_version."
  }

  assert {
    condition     = tfe_workspace.ai-defense-hybrid["prod-us-west-2"].terraform_version == local.terraform_version
    error_message = "Expected prod ROSA workspace to stay pinned to local.terraform_version."
  }
}
