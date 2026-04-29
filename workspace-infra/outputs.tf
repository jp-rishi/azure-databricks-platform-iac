output "workspace_id" {
  description = "The ID of the Databricks workspace"
  value       = azurerm_databricks_workspace.app_workspace.workspace_id
}

output "azure_workspace_resource_id" {
  description = "The Azure Resource Manager (ARM) ID of the Databricks workspace"
  value       = azurerm_databricks_workspace.app_workspace.id
}


output "workspace_url" {
  value = azurerm_databricks_workspace.app_workspace.workspace_url
}

output "private_endpoint_ip_address" {
  description = "The IP address of the private endpoint"
  value       = azurerm_private_endpoint.card_dap_shared_pep.private_service_connection[0].private_ip_address
}