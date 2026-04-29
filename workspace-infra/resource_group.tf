# Resource Group for Databricks Workspace Environment
resource "azurerm_resource_group" "dbw_rg" {
  name     = "${var.databricks_resources.resource_group}-${local.tags.Environment}"
  location = var.location
  tags     = local.tags
}
