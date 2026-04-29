# Global configuration for catalogs and schemas
variable "global" {
  description = "Global configuration for catalogs and schemas"
  type = object({
    catalogs = map(object({
      schemas                   = optional(list(string), []) # Default to an empty list
      storage_account           = string
      permissions_by_privileges = optional(map(list(string)), {}) # Default to an empty map
      permissions_by_principals = optional(map(list(string)), {}) # Default to an empty map
      allow_user_schemas        = optional(bool, false)           # Default to false
      schema_permissions = optional(map(object({
        permissions_by_privileges = optional(map(list(string)), {}) # Default to an empty map
        permissions_by_principals = optional(map(list(string)), {}) # Default to an empty map
      })), {})                                                      # Default to an empty map
    }))
  })
}

# Workspace-specific configurations
variable "workspaces" {
  description = "Map of environment-specific configurations"
  type = map(object({
    workspace_name   = string
    catalog_bindings = map(string) # Map of catalog names to binding types
  }))
}

# Databricks-specific resources
variable "databricks_resources" {
  description = "Databricks-specific resources"
  type = object({
    resource_group        = string
    shared_resource_group = string
    resource_owner        = string
    logs_storage_account  = string
    storage_accounts      = map(string) # Full storage account names as keys
    external_credentials  = map(string)
  })
  default = {
    resource_group        = "card-dap-databricks-rg"
    shared_resource_group = "card-dap-databricks-shared-rg"
    resource_owner        = "card_data_engineer_admins"
    logs_storage_account  = "carddatabrickslogs"
    storage_accounts = {
      carddatabricksnonprd = "nonprd"
      carddatabricksprd    = "prd"
      carddatabricksdrprd  = "drprd"
      carddatabricksrgidpaas = "rgidpaas"
    }
    external_credentials = {
      carddatabricksnonprd = "card-dap-databricks-access-connector-non-prd"
      carddatabricksprd    = "card-dap-databricks-access-connector-prd"
      carddatabricksdrprd  = "card-dap-databricks-access-connector-prd"
      carddatabricksrgidpaas = "card-dap-databricks-access-connector-rgi-dpaas"
    }
  }
}
