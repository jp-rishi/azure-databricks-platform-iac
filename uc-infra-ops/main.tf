# Create Azure Storage Containers for Databricks Catalogs
resource "azurerm_storage_container" "catalog_containers" {
  for_each = var.global.catalogs

  name                  = replace(each.key, "_", "-")
  storage_account_id    = data.azurerm_storage_account.databricks_storage_accounts[each.value.storage_account].id
  container_access_type = "private"

  lifecycle {
    prevent_destroy = true
  }
}

# Create External Location on Storage Account Container for Unity Catalog
resource "databricks_external_location" "external_locations" {
  for_each = var.global.catalogs

  name            = "${each.value.storage_account}_${each.key}"
  comment         = "External location for catalog: ${each.key}"
  url             = "abfss://${replace(each.key, "_", "-")}@${each.value.storage_account}.dfs.core.windows.net/"
  credential_name = lookup(var.databricks_resources.external_credentials, each.value.storage_account)
  owner           = var.databricks_resources.resource_owner

  lifecycle {
    prevent_destroy = true
  }
}

# Create Unity Catalog
resource "databricks_catalog" "catalogs" {
  for_each = var.global.catalogs

  name           = each.key
  comment        = "Unity Catalog for ${each.key}"
  storage_root   = "abfss://${replace(each.key, "_", "-")}@${each.value.storage_account}.dfs.core.windows.net/"
  isolation_mode = "ISOLATED"
  owner          = var.databricks_resources.resource_owner

  lifecycle {
    ignore_changes  = [comment, owner, storage_root]
    prevent_destroy = true
  }
}

# Create Unity Catalog Bindings
resource "databricks_workspace_binding" "ws_catalog_binding" {
  for_each = merge([
    for env, config in var.workspaces : {
      for catalog, binding_type in config.catalog_bindings :
      "${env}_${catalog}" => {
        catalog      = catalog
        binding_type = binding_type
        workspace_id = data.terraform_remote_state.workspace_infra[env].outputs.workspace_id
      }
    }
  ]...)

  securable_name = each.value.catalog
  workspace_id   = each.value.workspace_id
  binding_type   = each.value.binding_type

  depends_on = [databricks_catalog.catalogs]
}

# Assign permissions to groups and service principals on Unity Catalogs
resource "databricks_grants" "catalog_permissions" {
  for_each = var.global.catalogs

  catalog = each.key

  dynamic "grant" {
    for_each = flatten([
      # Handle permissions by privileges
      [for privilege, principals in lookup(each.value, "permissions_by_privileges", {}) : [
        for principal in principals : {
          privilege = privilege
          principal = principal
        }
      ]],
      # Handle permissions by principals  
      [for principal, privileges in lookup(each.value, "permissions_by_principals", {}) : [
        for privilege in privileges : {
          privilege = privilege
          principal = principal
        }
      ]]
    ])

    content {
      principal  = grant.value.principal
      privileges = [grant.value.privilege]
    }
  }
}

# Create Schemas in Unity Catalog
resource "databricks_schema" "user_managed_schemas" {
  for_each = tomap(flatten([
    for catalog, config in var.global.catalogs : [
      for schema in lookup(config, "schemas", []) : {
        catalog            = catalog
        schema             = schema
        allow_user_schemas = lookup(config, "allow_user_schemas", false)
      } if lookup(config, "allow_user_schemas", false) # Only include catalogs with user-managed schemas
    ]
  ]))

  catalog_name = each.value.catalog
  name         = each.value.schema
  comment      = "Schema ${each.value.schema} in catalog ${each.value.catalog}"

  lifecycle {
    prevent_destroy = true
    ignore_changes  = all # Ignore all changes for user-managed schemas
  }

  depends_on = [databricks_catalog.catalogs]
}

resource "databricks_schema" "terraform_managed_schemas" {
  for_each = tomap(flatten([
    for catalog, config in var.global.catalogs : [
      for schema in lookup(config, "schemas", []) : {
        catalog            = catalog
        schema             = schema
        allow_user_schemas = lookup(config, "allow_user_schemas", false)
      } if !lookup(config, "allow_user_schemas", false) # Only include catalogs without user-managed schemas
    ]
  ]))

  catalog_name = each.value.catalog
  name         = each.value.schema
  comment      = "Schema ${each.value.schema} in catalog ${each.value.catalog}"

  lifecycle {
    prevent_destroy = true
  }

  depends_on = [databricks_catalog.catalogs]
}

# Assign permissions to groups and service principals on Schemas
resource "databricks_grants" "schema_permissions" {
  for_each = tomap(flatten([
    for catalog, config in var.global.catalogs : [
      for schema, schema_config in lookup(config, "schema_permissions", {}) : {
        catalog                   = catalog
        schema                    = schema
        permissions_by_privileges = lookup(schema_config, "permissions_by_privileges", {})
        permissions_by_principals = lookup(schema_config, "permissions_by_principals", {})
      }
    ]
  ]))

  catalog = each.value.catalog
  schema  = each.value.schema

  dynamic "grant" {
    for_each = flatten([
      # Handle permissions by privileges
      [for privilege, principals in each.value.permissions_by_privileges : [
        for principal in principals : {
          privilege = privilege
          principal = principal
        }
      ]],
      # Handle permissions by principals
      [for principal, privileges in each.value.permissions_by_principals : [
        for privilege in privileges : {
          privilege = privilege
          principal = principal
        }
      ]]
    ])

    content {
      principal  = grant.value.principal
      privileges = [grant.value.privilege]
    }
  }

  depends_on = [databricks_schema.terraform_managed_schemas]
}