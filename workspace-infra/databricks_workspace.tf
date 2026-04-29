# Databricks Workspace
resource "azurerm_databricks_workspace" "app_workspace" {
  name                                                = "${local.prefix}-dbw-${local.tags.Environment}"
  resource_group_name                                 = azurerm_resource_group.dbw_rg.name
  location                                            = var.location
  sku                                                 = "premium"
  tags                                                = local.tags
  public_network_access_enabled                       = false # default
  network_security_group_rules_required               = "NoAzureDatabricksRules"
  managed_resource_group_name                         = "${var.databricks_resources.resource_group}-managed-${local.tags.Environment}"
  customer_managed_key_enabled                        = true
  infrastructure_encryption_enabled                   = true
  managed_disk_cmk_key_vault_key_id                   = azurerm_key_vault_key.workspace_cmk.id
  managed_disk_cmk_rotation_to_latest_version_enabled = true
  managed_services_cmk_key_vault_key_id               = azurerm_key_vault_key.workspace_cmk.id
  # default_storage_firewall_enabled                    = true
  # access_connector_id                                 = data.azurerm_databricks_access_connector.app_access_connector.id
  custom_parameters {
    no_public_ip                                         = true
    virtual_network_id                                   = azurerm_virtual_network.app_vnet.id
    private_subnet_name                                  = azurerm_subnet.app_private.name
    public_subnet_name                                   = azurerm_subnet.app_public.name
    public_subnet_network_security_group_association_id  = azurerm_subnet_network_security_group_association.app_public.id
    private_subnet_network_security_group_association_id = azurerm_subnet_network_security_group_association.app_private.id
    storage_account_name                                 = "carddatabricks${local.tags.Environment}dbfs" #max 24 characters allowed in storage account name
  }

  depends_on = [
    azurerm_subnet_network_security_group_association.app_public,
    azurerm_subnet_network_security_group_association.app_private
  ]
}