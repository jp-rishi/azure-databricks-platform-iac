output "catalogs" {
  description = "List of catalogs managed by Terraform"
  value = {
    for catalog, config in var.global.catalogs : catalog => {
      storage_account    = config.storage_account
      allow_user_schemas = lookup(config, "allow_user_schemas", false)
    }
  }
}

output "schemas" {
  description = "List of schemas managed by Terraform"
  value = {
    for catalog, config in var.global.catalogs : catalog => {
      schemas = lookup(config, "schemas", [])
    }
  }
}

output "workspace_bindings" {
  description = "Workspace bindings for catalogs"
  value = {
    for workspace, config in var.workspaces : workspace => {
      workspace_name   = config.workspace_name
      catalog_bindings = config.catalog_bindings
    }
  }
}

output "catalog_permissions" {
  description = "Permissions applied to catalogs"
  value = {
    for catalog, config in var.global.catalogs : catalog => {
      permissions_by_privileges = lookup(config, "permissions_by_privileges", {})
      permissions_by_principals = lookup(config, "permissions_by_principals", {})
    }
  }
}

output "schema_permissions" {
  description = "Permissions applied to schemas"
  value = {
    for catalog, config in var.global.catalogs : catalog => {
      schema_permissions = lookup(config, "schema_permissions", {})
    }
  }
}

output "workspace_ids" {
  description = "Workspace IDs for all workspaces"
  value = {
    for workspace, config in var.workspaces : workspace => data.terraform_remote_state.workspace_infra[workspace].outputs.workspace_id
  }
}

output "external_locations" {
  description = "External locations for catalogs"
  value = {
    for catalog, config in var.global.catalogs : catalog => {
      storage_account = config.storage_account
    }
  }
}

output "managed_resources" {
  description = "Summary of all resources managed by Terraform"
  value = {
    catalogs = keys(var.global.catalogs)
    schemas = flatten([
      for catalog, config in var.global.catalogs : lookup(config, "schemas", [])
    ])
    workspaces = keys(var.workspaces)
  }
}
