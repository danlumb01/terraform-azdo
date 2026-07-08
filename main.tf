locals {
  project_id = "0000000-0000000..." # 

  # Flatten all build validations across all repos into a single map keyed by "<repo_key>__<validation_key>"
  build_validations = merge([
    for repo_key, repo in var.repos : {
      for bv_key, bv in repo.build_validations : "${repo_key}_${bv_key}" => {
        repo_key            = repo_key
        enabled             = bv.enabled
        build_definition_id = bv.build_definition_id
        display_name        = bv.display_name
        valid_duration      = bv.valid_duration
        file_patterns       = bv.file_patterns
      }
    }
  ]...)
}

resource "azuredevops_git_repository" "repo" {
  for_each       = var.repos
  project_id     = local.project_id
  name           = each.value.name
  default_branch = each.value.default_branch
  initialization {
    init_type = "Clean"
  }
  lifecycle {
    ignore_changes = [
      # Ignore changes to initialization to support importing existing repositories
      # Given that a repo now exists, either imported into terraform state or created by terraform,
      # we don't care for the configuration of initialization against the existing resource
      initialization,
    ]
  }
}

resource "azuredevops_branch_policy_min_reviewers" "default_branch_policy" {
  for_each   = var.repos
  project_id = local.project_id
  enabled    = each.value.policy.enforce_min_reviewers
  blocking   = true

  settings {
    reviewer_count                         = each.value.policy.min_reviewers
    submitter_can_vote                     = each.value.policy.allow_self_approval
    last_pusher_cannot_approve             = each.value.policy.allow_self_approval ? false : true # if self approval is allowed, then last pusher can approve, otherwise they cannot
    allow_completion_with_rejects_or_waits = false
    on_push_reset_approved_votes           = true

    scope {
      repository_id  = azuredevops_git_repository.repo[each.key].id
      repository_ref = azuredevops_git_repository.repo[each.key].default_branch
    }
  }
}


resource "azuredevops_branch_policy_comment_resolution" "default_branch_policy" {
  for_each   = var.repos
  project_id = local.project_id
  enabled    = each.value.policy.require_comment_resolution
  blocking   = true

  settings {

    scope {
      repository_id  = azuredevops_git_repository.repo[each.key].id
      repository_ref = azuredevops_git_repository.repo[each.key].default_branch
    }
  }
}

resource "azuredevops_branch_policy_work_item_linking" "default_branch_policy" {
  for_each   = var.repos
  project_id = local.project_id
  enabled    = each.value.policy.require_work_item_linking
  blocking   = true

  settings {
    scope {
      repository_id  = azuredevops_git_repository.repo[each.key].id
      repository_ref = azuredevops_git_repository.repo[each.key].default_branch
    }
  }
}

resource "azuredevops_branch_policy_merge_types" "default_branch_policy" {
  for_each   = var.repos
  project_id = local.project_id

  enabled  = true
  blocking = true

  settings {
    allow_squash                  = each.value.policy.allow_squash_merge
    allow_rebase_and_fast_forward = each.value.policy.allow_rebase_ff_merge
    allow_basic_no_fast_forward   = each.value.policy.allow_basic_merge
    allow_rebase_with_merge       = each.value.policy.allow_rebase_merge_commit

    scope {
      repository_id  = azuredevops_git_repository.repo[each.key].id
      repository_ref = azuredevops_git_repository.repo[each.key].default_branch
    }
  }
}

resource "azuredevops_branch_policy_build_validation" "default_branch_validation" {
  for_each   = local.build_validations
  project_id = local.project_id

  enabled  = each.value.enabled
  blocking = true

  settings {
    display_name                = each.value.display_name
    build_definition_id         = each.value.build_definition_id
    queue_on_source_update_only = true
    valid_duration              = each.value.valid_duration
    filename_patterns           = length(each.value.file_patterns) > 0 ? each.value.file_patterns : null

    scope {
      repository_id  = azuredevops_git_repository.repo[each.value.repo_key].id
      repository_ref = azuredevops_git_repository.repo[each.value.repo_key].default_branch
    }
  }
}

## Variable libraries
## This needs building out a bit more to allow multiple definitons, but I'll leave this here for now

# resource "azuredevops_variable_group" "group" {
#   project_id   = local.project_id
#   name         = "cicd-secrets"
#   description  = "Secrets for CICD pipelines - linked to Key Vault. Managed by Terraform."
#   allow_access = true

#   key_vault {
#     name                = "kv-name"
#     service_endpoint_id = "000000-000000-000..." # To get this go to AZDO -> Project Settings -> Service Connections (it's a parameter in the URL)
#   }


#   # Add secrets to the Keyvault first, then add them here to pull them into the variable group
#   variable {
#     name = "secret-name-in-keyvault"
#   }
# }