# Private Endpoint for Key Vault
resource "azurerm_private_endpoint" "card-dap-shared-kv-pep" {
  name                = "${var.shared_resources.key_vault}-pep-${local.tags.Environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.dbw_rg.name
  subnet_id           = azurerm_subnet.app_pep_snet.id

  private_service_connection {
    name                           = "${var.shared_resources.key_vault}-pep-connection-${local.tags.Environment}"
    is_manual_connection           = false
    private_connection_resource_id = data.azurerm_key_vault.card_dap_shared_kv.id
    subresource_names              = ["Vault"]
  }

  private_dns_zone_group {
    name                 = "key-vault-private-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.key_vault_private_dns_zone.id]
  }
}

# Databricks Vnet Key Vault private DNS Zone
resource "azurerm_private_dns_zone" "key_vault_private_dns_zone" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = azurerm_resource_group.dbw_rg.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "databricks_key_vault_private_dns_vnet_link" {
  name                  = "databricks_key_vault_dns_vnet_link"
  resource_group_name   = azurerm_resource_group.dbw_rg.name
  private_dns_zone_name = azurerm_private_dns_zone.key_vault_private_dns_zone.name
  virtual_network_id    = azurerm_virtual_network.app_vnet.id
}

# PEs for Storage Accounts in DBW Vnet
resource "azurerm_private_endpoint" "storage_account_pep" {
  for_each = { for sa in var.workspace_storage_account_pep_connections[var.environment] : sa => true }

  name                = "${each.key}-dfs-pep-dbw-${local.tags.Environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.dbw_rg.name
  subnet_id           = azurerm_subnet.app_pep_snet.id

  private_service_connection {
    name                           = "${each.key}-dfs-pep-connection-dbw-${local.tags.Environment}"
    private_connection_resource_id = "/subscriptions/${var.subscription_id}/resourceGroups/card-dap-databricks-shared-rg/providers/Microsoft.Storage/storageAccounts/${each.key}"
    is_manual_connection           = false
    subresource_names              = ["dfs"]
  }

  private_dns_zone_group {
    name                 = "dfs-private-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.dfs_private_dns_zone.id]
  }

  depends_on = [azurerm_databricks_workspace.app_workspace]
}

# DFS PE for DBFS Storage Account
resource "azurerm_private_endpoint" "dbfs_pe_dfs" {
  name                = "${local.prefix}-dbw-dbfs-dfs-pep-${local.tags.Environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.dbw_rg.name
  subnet_id           = azurerm_subnet.app_pep_snet.id

  private_service_connection {
    name                           = "${local.prefix}-dbw-dbfs-dfs-connection-${local.tags.Environment}"
    private_connection_resource_id = join("", [azurerm_databricks_workspace.app_workspace.managed_resource_group_id, "/providers/Microsoft.Storage/storageAccounts/carddatabricks${local.tags.Environment}dbfs"])
    is_manual_connection           = false
    subresource_names              = ["dfs"]
  }

  private_dns_zone_group {
    name                 = "dfs-private-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.dfs_private_dns_zone.id]
  }

  depends_on = [azurerm_databricks_workspace.app_workspace]
}


# Databricks Vnet DFS Storage Private DNS Zone
resource "azurerm_private_dns_zone" "dfs_private_dns_zone" {
  name                = "privatelink.dfs.core.windows.net"
  resource_group_name = azurerm_resource_group.dbw_rg.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "dfs_private_dns_vnet_link" {
  name                  = "dfs_dns_vnet_link"
  resource_group_name   = azurerm_resource_group.dbw_rg.name
  private_dns_zone_name = azurerm_private_dns_zone.dfs_private_dns_zone.name
  virtual_network_id    = azurerm_virtual_network.app_vnet.id
}

# Blob PE for DBFS Storage Account
resource "azurerm_private_endpoint" "dbfs_pe_blob" {
  name                = "${local.prefix}-dbw-dbfs-blob-pep-${local.tags.Environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.dbw_rg.name
  subnet_id           = azurerm_subnet.app_pep_snet.id

  private_service_connection {
    name                           = "${local.prefix}-dbw-dbfs-blob-connection-${local.tags.Environment}"
    private_connection_resource_id = join("", [azurerm_databricks_workspace.app_workspace.managed_resource_group_id, "/providers/Microsoft.Storage/storageAccounts/carddatabricks${local.tags.Environment}dbfs"])
    is_manual_connection           = false
    subresource_names              = ["blob"]
  }

  private_dns_zone_group {
    name                 = "blob-private-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.blob_private_dns_zone.id]
  }

  depends_on = [azurerm_databricks_workspace.app_workspace]
}

# Blob Storage Private DNS Zone
resource "azurerm_private_dns_zone" "blob_private_dns_zone" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.dbw_rg.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "blob_private_dns_vnet_link" {
  name                  = "blob_dns_vnet_link"
  resource_group_name   = azurerm_resource_group.dbw_rg.name
  private_dns_zone_name = azurerm_private_dns_zone.blob_private_dns_zone.name
  virtual_network_id    = azurerm_virtual_network.app_vnet.id
}


# Backend Private Endpoint for Databricks UI
resource "azurerm_private_endpoint" "app_dbx_ui_pep" {
  count               = 1
  name                = "${local.prefix}-dbw-backend-ui-pep-${local.tags.Environment}"
  resource_group_name = azurerm_resource_group.dbw_rg.name
  location            = var.location
  subnet_id           = azurerm_subnet.app_pep_snet.id

  private_service_connection {
    name                           = "${local.prefix}-dbw-backend-ui-pep-connection-${local.tags.Environment}"
    private_connection_resource_id = azurerm_databricks_workspace.app_workspace.id
    is_manual_connection           = false
    subresource_names              = ["databricks_ui_api"]
  }

  private_dns_zone_group {
    name                 = "databricks-private-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.databricks_vnet_private_dns_zone.id]
  }

  depends_on = [azurerm_databricks_workspace.app_workspace]
}

# Databricks Vnet Private DNS Zone
resource "azurerm_private_dns_zone" "databricks_vnet_private_dns_zone" {
  name                = "privatelink.azuredatabricks.net"
  resource_group_name = azurerm_resource_group.dbw_rg.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "databricks_vnet_private_dns_vnet_link" {
  name                  = "databricks_dns_vnet_link"
  resource_group_name   = azurerm_resource_group.dbw_rg.name
  private_dns_zone_name = azurerm_private_dns_zone.databricks_vnet_private_dns_zone.name
  virtual_network_id    = azurerm_virtual_network.app_vnet.id
}

resource "azurerm_private_endpoint" "card_dap_shared_pep" {
  name                = "${local.prefix}-shared-vnet-dbw-ui-pep-${local.tags.Environment}"
  resource_group_name = var.databricks_resources.shared_resource_group
  location            = var.location
  subnet_id           = data.azurerm_subnet.card_dap_shared_pep_snet.id
  tags                = local.tags

  private_service_connection {
    name                           = "${local.prefix}-shared-vnet-dbw-ui-pep-connection-${local.tags.Environment}"
    private_connection_resource_id = azurerm_databricks_workspace.app_workspace.id
    is_manual_connection           = false
    subresource_names              = ["databricks_ui_api"]
  }

  private_dns_zone_group {
    name                 = "shared-databricks-private-dns-zone-group"
    private_dns_zone_ids = [data.azurerm_private_dns_zone.shared_databricks_private_dns_zone.id]
  }

  depends_on = [azurerm_private_endpoint.app_dbx_ui_pep]
}

# Private Endpoint for Other Workspaces UI in Operations Workspace
resource "azurerm_private_endpoint" "other_workspaces_ui_pep" {
  for_each = data.terraform_remote_state.workspace_infra

  name                = "${local.prefix}-dbw-${each.key}-ui-pep-${local.tags.Environment}"
  resource_group_name = azurerm_resource_group.dbw_rg.name
  location            = var.location
  subnet_id           = azurerm_subnet.app_pep_snet.id

  private_service_connection {
    name                           = "${local.prefix}-dbw-${each.key}-ui-pep-connection-${local.tags.Environment}"
    private_connection_resource_id = each.value.outputs.azure_workspace_resource_id
    is_manual_connection           = false
    subresource_names              = ["databricks_ui_api"]
  }

  private_dns_zone_group {
    name                 = "${each.key}-databricks-private-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.databricks_vnet_private_dns_zone.id]
  }
}
