# Workspace metastore Assignments
# Error: cannot create metastore assignment: Only account admin or workspace+metastore admin can create metastore assignment
# resource "databricks_metastore_assignment" "this" {
#  metastore_id = var.metastore_id
#  workspace_id = azurerm_databricks_workspace.app_workspace.workspace_id
#}

# Workspace Diagnostic Settings
resource "azurerm_monitor_diagnostic_setting" "databricks_logs" {
  name               = "${azurerm_databricks_workspace.app_workspace.name}-logs"
  target_resource_id = azurerm_databricks_workspace.app_workspace.id
  storage_account_id = data.azurerm_storage_account.databricks_logs_str.id

  enabled_log {
    category_group = "allLogs"
  }

  depends_on = [data.azurerm_storage_account.databricks_logs_str]
}

# Setting Workspace Config
provider "databricks" {
  host = azurerm_databricks_workspace.app_workspace.workspace_url
}

resource "databricks_workspace_conf" "workspace_conf" {
  custom_config = {
    "enableVerboseAuditLogs" : true,
    "enableUploadDataUis" : false
  }

  depends_on = [azurerm_databricks_workspace.app_workspace]
}