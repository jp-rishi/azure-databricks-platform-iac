# Key Vault Key for Databricks Workspace
resource "azurerm_key_vault_key" "workspace_cmk" {
  name         = "${local.prefix}-dbw-${local.tags.Environment}-key"
  key_vault_id = data.azurerm_key_vault.card_dap_shared_kv.id
  key_type     = "RSA"
  key_size     = 2048
  key_opts = [
    "decrypt",
    "encrypt",
    "sign",
    "unwrapKey",
    "verify",
    "wrapKey",
  ]

  rotation_policy {
    automatic {
      time_after_creation = "P180D"
    }
  }

  lifecycle {
    ignore_changes = [expiration_date]
  }

  tags = local.tags
}

# Disk Encryption Role Assignments
resource "azurerm_role_assignment" "key_vault_role_dbfs" {
  scope                = data.azurerm_key_vault.card_dap_shared_kv.id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = data.azurerm_storage_account.dbfs_str.identity[0].principal_id
  depends_on           = [data.azurerm_storage_account.dbfs_str]
}

resource "azurerm_role_assignment" "disks" {
  scope                = data.azurerm_key_vault.card_dap_shared_kv.id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_databricks_workspace.app_workspace.managed_disk_identity.0.principal_id
  depends_on           = [azurerm_databricks_workspace.app_workspace]
}

resource "azurerm_databricks_workspace_root_dbfs_customer_managed_key" "dbfs_cmk" {
  workspace_id     = azurerm_databricks_workspace.app_workspace.id
  key_vault_key_id = azurerm_key_vault_key.workspace_cmk.id
  depends_on       = [azurerm_role_assignment.key_vault_role_dbfs]
}