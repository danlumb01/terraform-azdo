repos = {

  "repo1" = {
    name = "my-repo-1"
    policy = {
      allow_self_approval = true
    }
  }

  "repo2" = {
    name = "my-repo-2"
    build_validations = {
      "network" = {
        enabled             = true
        file_patterns       = ["/network/*", "/.pipeline/*"]
        build_definition_id = 88
        display_name        = "Network build validation"
        valid_duration      = 0 # no expiration
      }
      "core" = {
        enabled             = true
        file_patterns       = ["/core/*", "/.pipeline/*"]
        build_definition_id = 19 
        display_name        = "Core build validation"
        valid_duration      = 0 # no expiration
      }
      "resources" = {
        enabled             = true
        file_patterns       = ["/resources/*", "/.pipeline/*"]
        build_definition_id = 21
        display_name        = "Resources build validation"
        valid_duration      = 0 # no expiration
      }
    }
  }
}