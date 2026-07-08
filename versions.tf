terraform {
  required_version = "1.14.5"
  required_providers {
    azuredevops = {
      source  = "microsoft/azuredevops"
      version = "1.13.0"
    }
  }
}

provider "azuredevops" {
  org_service_url = "https://dev.azure.com/YourOrg"
}