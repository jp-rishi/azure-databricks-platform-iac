# Fetch existing Key Vault
data "azurerm_key_vault" "card_dap_shared_kv" {
  name                = var.shared_resources.key_vault
  resource_group_name = var.shared_resources.resource_group
}

# data "azurerm_storage_account" "databricks_storage_accounts" {
#   for_each = var.databricks_resources.storage_accounts

#   name                = each.value
#   resource_group_name = var.databricks_resources.shared_resource_group
# }

# Fetch existing Storage Account for Databricks Logs
data "azurerm_storage_account" "databricks_logs_str" {
  name                = var.databricks_resources.logs_storage_account
  resource_group_name = var.databricks_resources.shared_resource_group
}

# Fetch existing Storage Account for DBFS
data "azurerm_storage_account" "dbfs_str" {
  name                = "carddatabricks${local.tags.Environment}dbfs"
  resource_group_name = "${var.databricks_resources.resource_group}-managed-${local.tags.Environment}"
  depends_on          = [azurerm_databricks_workspace.app_workspace]
}

# Fetch existing Subnet in Shared VNet
data "azurerm_subnet" "card_dap_shared_pep_snet" {
  name                 = var.shared_resources.vnet_pep_subnet
  virtual_network_name = var.shared_resources.vnet
  resource_group_name  = var.shared_resources.resource_group
}

# Fetch existing Resource Group
data "azurerm_resource_group" "shared_rg" {
  name = var.shared_resources.resource_group
}

# Fetch existing Virtual Network
data "azurerm_virtual_network" "shared_vnet" {
  name                = var.shared_resources.vnet
  resource_group_name = var.shared_resources.resource_group
}

# Fetch existing Private DNS Zone for Databricks
data "azurerm_private_dns_zone" "shared_databricks_private_dns_zone" {
  name                = "privatelink.azuredatabricks.net"
  resource_group_name = data.azurerm_resource_group.shared_rg.name
}

# Fetch existing Workspaces
data "terraform_remote_state" "workspace_infra" {
  for_each = var.is_ops_workspace ? {
    sbx   = "sbx"
    dev   = "dev"
    stg   = "stg"
    prd   = "prd"
    drprd = "drprd"
    bis   = "bis"
    dmz   = "dmz"
  } : {}

  backend = "azurerm"

  config = {
    resource_group_name  = "card-dap-shared-rg"
    storage_account_name = "carddapconfig"
    container_name       = "terraform-state"
    key                  = "databricks-platform-iac/workspace-infra/terraform.tfstateenv:${each.value}"
  }
}
