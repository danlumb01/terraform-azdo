# terraform-azdo
This repo can help configure some aspects of Azure DevOps (AZDO) using Terraform Provider.

This mainly looks at configuring Azure DevOps repositories and branch policies, but it could easily be expanded to cover other elements (environments seem like a good next step).

It also has a very undercooked resource that sets up a variable group linked to a Keyvault using `azuredevops_variable_group` but I have commented this out for now as my use case was pretty narrow.

## To run it

- Amend the `org_service_url` in `versions.tf` to configure the provider against your AZDO organisation. You can grab this via the AZDO API, but it might expose itself somewhere in the GUI as well
- Amend `local.project_id` in `main.tf` with the ID of the project to configure. You can grab this via the AZDO API, but it might expose itself somewhere in the GUI as well
- Populate `var.repos` as needed
- Have a look at the provider version and check it's not woefully out of date

## Required permissions

Run with a user account or principal that has the following permissions:

**Project-level permissions**
- Project Administrator — or the following granular permissions at minimum:
  - Create repository (under Repos / Git Repositories)
  - Rename repository
  - Delete repository
  - Manage permissions on repositories

**Branch policies**
- Edit policies permission on the project or repository (typically granted via Project Administrator or the Project Collection Administrators group for policy management)


**Variable groups** - *if you want to use the variable group resource...*
- Administrator role on the Library (Project Settings → Pipelines → Library) — needed to create/update/delete variable groups

**Service connection (Key Vault)** - *if you want to use the variable group resource...*
- User or Administrator role on the specific service connection (a4014808...) referenced in the Key Vault variable group