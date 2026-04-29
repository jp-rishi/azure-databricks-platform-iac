# Subscription and Location
variable "subscription_id" {
  type    = string
  default = "2046fac5-14df-4d2a-a6fb-f7971d3472af"
}

variable "location" {
  type    = string
  default = "japaneast"
}

# Databricks Metastore ID in japaneast
variable "metastore_id" {
  type    = string
  default = "cd99f7d9-bf94-48e0-8e13-9093f0219db6"
}

# Environment
variable "environment" {
  type = string
}

# Shared Resources
variable "shared_resources" {
  description = "Shared resources for the environment"
  type = object({
    resource_group  = string
    vnet            = string
    vnet_pep_subnet = string
    key_vault       = string
  })
  default = {
    resource_group  = "card-dap-shared-rg"
    vnet            = "card-dap-shared-vnet"
    vnet_pep_subnet = "card-dap-shared-pep-snet"
    key_vault       = "card-dap-shared-kv"
  }
}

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
    }
    external_credentials = {
      carddatabricksnonprd = "card-dap-databricks-access-connector-non-prd"
      carddatabricksprd    = "card-dap-databricks-access-connector-prd"
      carddatabricksdrprd  = "card-dap-databricks-access-connector-prd"
    }
  }
}

# CIDR Blocks for VNet
variable "dbw_cidr" {
  description = "CIDR blocks for the virtual network"
  type        = list(string)
}

# Workspace Storage Account Connections
variable "workspace_storage_account_pep_connections" {
  description = "Map of storage accounts to connect with each workspace"
  type        = map(list(string))
}

# Flag to indicate if this is the Operations workspace
variable "is_ops_workspace" {
  description = "Flag to indicate if this is the operations workspace"
  type        = bool
  default     = false
}

# Local Variables
locals {
  prefix = "card-dap"
  tags = {
    Environment = var.environment
  }
}
