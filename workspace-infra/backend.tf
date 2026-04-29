terraform {
  backend "azurerm" {
    resource_group_name  = "card-dap-shared-rg"
    storage_account_name = "carddapconfig"
    container_name       = "terraform-state"
    key                  = "databricks-platform-iac/workspace-infra/terraform.tfstate"
  }
}

