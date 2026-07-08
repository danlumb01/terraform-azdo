variable "repos" {
  type = map(object({
    name           = string
    default_branch = optional(string, "refs/heads/main")
    policy = optional(object({
      enforce_min_reviewers      = optional(bool, true)
      min_reviewers              = optional(number, 1)
      allow_self_approval        = optional(bool, false)
      require_comment_resolution = optional(bool, true)
      require_work_item_linking  = optional(bool, true)
      allow_squash_merge         = optional(bool, true)  # linear git history by condensing source branch commits into single merge commit
      allow_rebase_ff_merge      = optional(bool, false) # linear git history by relaying all source branch commits on to main without final merge commit
      allow_rebase_merge_commit  = optional(bool, false) # relays source branch commits, then adds a final merge commit
      allow_basic_merge          = optional(bool, false) # preserves everything as-is during development in terms of commits when merged
    }), {})
    build_validations = optional(map(object({
      enabled             = optional(bool, false)
      build_definition_id = optional(number, 0)
      display_name        = optional(string, "build validation")
      valid_duration      = optional(number, 0) # in minutes, 0 means no expiration
      file_patterns       = optional(list(string), [])
    })), {})
  }))
  description = "Git repositories to be created and managed in AZDO Project"
  default     = {}
}
