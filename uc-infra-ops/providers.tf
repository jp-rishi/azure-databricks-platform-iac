terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">=4.15.0"
    }

    databricks = {
      source  = "databricks/databricks"
      version = ">=1.62.1"
    }
  }
}

provider "azurerm" {
  features {}
}

# Using databricks operations workspace for all databricks unity catalog resource deployments and management
provider "databricks" {
  host                        = data.terraform_remote_state.workspace_infra["ops"].outputs.workspace_url
  azure_workspace_resource_id = data.terraform_remote_state.workspace_infra["ops"].outputs.azure_workspace_resource_id
}
