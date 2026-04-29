data "terraform_remote_state" "workspace_infra" {
  for_each = {
    ops   = "ops"
    sbx   = "sbx"
    dev   = "dev"
    stg   = "stg"
    prd   = "prd"
    drprd = "drprd"
    bis   = "bis"
    dmz   = "dmz"
  }

  backend = "azurerm"

  config = {
    resource_group_name  = "card-dap-shared-rg"
    storage_account_name = "carddapconfig"
    container_name       = "terraform-state"
    key                  = "databricks-platform-iac/workspace-infra/terraform.tfstateenv:${each.value}"
  }
}

data "azurerm_storage_account" "databricks_storage_accounts" {
  for_each = var.databricks_resources.storage_accounts

  name                = each.key
  resource_group_name = var.databricks_resources.shared_resource_group
}
