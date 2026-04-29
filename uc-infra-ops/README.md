# Databricks Unity Catalog Management

This Terraform configuration is designed to manage Databricks Unity Catalog resources, including catalogs, schemas, permissions, and workspace bindings. It provides flexibility to manage specific schemas while allowing users to create and manage their own schemas in certain catalogs.

## Overview

This configuration manages the following resources:

* Azure Storage Containers for catalog storage
* Databricks External Locations for catalog storage integration
* Unity Catalogs and their associated schemas
* Workspace Bindings for catalogs
* Permissions for catalogs and schemas
* Support for both Terraform-managed schemas and user-managed schemas

## Core Features

### Azure Storage Integration
* Creates Azure Storage Containers for each catalog
* Configures Databricks External Locations for storage integration

### Unity Catalog Management
* Creates Unity Catalogs with isolation mode and storage root
* Binds catalogs to specific Databricks workspaces

### Schema Management
* Supports both Terraform-managed schemas and user-managed schemas
* Allows granular permissions for schemas

### Permissions Management
* Assigns permissions to groups and service principals for catalogs and schemas
* Supports permissions defined by both privileges and principals

### Extensibility
* Easily extendable to add more catalogs, schemas, or permissions

## Resources Managed

### 1. Azure Storage Containers
* Creates storage containers in Azure for each catalog
* Ensures that the containers are private and cannot be destroyed accidentally

### 2. Databricks External Locations
* Creates external locations in Databricks for each catalog's storage
* Configures credentials and ownership for each external location

### 3. Unity Catalogs
* Creates Unity Catalogs in Databricks with isolation mode and storage root
* Ensures that catalogs are not accidentally destroyed

### 4. Workspace Bindings
* Binds Unity Catalogs to specific Databricks workspaces
* Supports flexible binding types (e.g., BINDING_TYPE_READ_WRITE, BINDING_TYPE_READ_ONLY)

### 5. Schemas
* Manages schemas explicitly defined in the configuration
* Supports user-managed schemas for catalogs where allowed

### 6. Permissions
* Assigns permissions to groups and service principals for catalogs and schemas
* Supports permissions defined by both privileges and principals

## Configuration Reference

### Global Configuration

The global variable defines the catalogs and their associated configurations.

```hcl
variable "global" {
  description = "Global configuration for catalogs and schemas"
  type = object({
    catalogs = map(object({
      schemas                   = optional(list(string), [])
      storage_account           = string
      permissions_by_privileges = optional(map(list(string)), {})
      permissions_by_principals = optional(map(list(string)), {})
      allow_user_schemas        = optional(bool, false)
      schema_permissions = optional(map(object({
        permissions_by_privileges = optional(map(list(string)), {})
        permissions_by_principals = optional(map(list(string)), {})
      })), {})
    }))
  })
}
```

### Workspace Configuration

The workspaces variable defines the environment-specific configurations for Databricks workspaces.

```hcl
variable "workspaces" {
  description = "Map of environment-specific configurations"
  type = map(object({
    workspace_name   = string
    catalog_bindings = map(string)
  }))
}
```

### Databricks Resources

The databricks_resources variable defines shared resources for Databricks.

```hcl
variable "databricks_resources" {
  description = "Databricks-specific resources"
  type = object({
    resource_group        = string
    shared_resource_group = string
    resource_owner        = string
    logs_storage_account  = string
    storage_accounts      = map(string)
    external_credentials  = map(string)
  })
}
```

## Outputs

### Catalogs

Details about the catalogs managed by Terraform.

```hcl
output "catalogs" {
  description = "List of catalogs managed by Terraform"
  value = {
    for catalog, config in var.global.catalogs : catalog => {
      storage_account    = config.storage_account
      allow_user_schemas = lookup(config, "allow_user_schemas", false)
    }
  }
}
```

### Schemas

Details about the schemas managed by Terraform.

```hcl
output "schemas" {
  description = "List of schemas managed by Terraform"
  value = {
    for catalog, config in var.global.catalogs : catalog => {
      schemas = lookup(config, "schemas", [])
    }
  }
}
```

### Workspace Bindings

Details about the workspace bindings for catalogs.

```hcl
output "workspace_bindings" {
  description = "Workspace bindings for catalogs"
  value = {
    for workspace, config in var.workspaces : workspace => {
      workspace_name   = config.workspace_name
      catalog_bindings = config.catalog_bindings
    }
  }
}
```

### Catalog Permissions

Permissions applied to catalogs.

```hcl
output "catalog_permissions" {
  description = "Permissions applied to catalogs"
  value = {
    for catalog, config in var.global.catalogs : catalog => {
      permissions_by_privileges = lookup(config, "permissions_by_privileges", {})
      permissions_by_principals = lookup(config, "permissions_by_principals", {})
    }
  }
}
```

### Schema Permissions

Permissions applied to schemas.

```hcl
output "schema_permissions" {
  description = "Permissions applied to schemas"
  value = {
    for catalog, config in var.global.catalogs : catalog => {
      schema_permissions = lookup(config, "schema_permissions", {})
    }
  }
}
```

### Workspace IDs

Workspace IDs for all workspaces.

```hcl
output "workspace_ids" {
  description = "Workspace IDs for all workspaces"
  value = {
    for workspace, config in var.workspaces : workspace => data.terraform_remote_state.workspace_infra[workspace].outputs.workspace_id
  }
}
```

### External Locations

External locations for catalogs.

```hcl
output "external_locations" {
  description = "External locations for catalogs"
  value = {
    for catalog, config in var.global.catalogs : catalog => {
      storage_account = config.storage_account
    }
  }
}
```

### Managed Resources

Summary of all resources managed by Terraform.

```hcl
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
```

## **Authentication with Azure**

This repository uses a **service principal** to authenticate with Azure. The service principal must have **Contributor** access on the subscription.

Before running Terraform, you need to export the following environment variables:

```bash
export ARM_CLIENT_ID=<service-principal-client-id>
export ARM_CLIENT_SECRET=<service-principal-client-secret>
export ARM_SUBSCRIPTION_ID=<azure-subscription-id>
export ARM_TENANT_ID=<azure-tenant-id>
```

Alternatively, you can configure these values directly in Terraform by adding them to the `providers.tf` file:

```hcl
provider "azurerm" {
  features = {}

  client_id       = var.client_id
  client_secret   = var.client_secret
  subscription_id = var.subscription_id
  tenant_id       = var.tenant_id
}
```

And define the variables in `variables.tf` or pass them via `.tfvars` files.

---

## **Private Communication Requirements**

Some resources in this Terraform configuration are **private-only**, such as:
- Databricks workspaces
- Key Vaults
- Storage accounts (Blob storage)

### **Private IP Resolution**
1. **Databricks and Blob Storage**:
   - The private IP addresses of these resources can be resolved from **on-premises servers** because they are connected to Azure via **ExpressRoute**.

2. **Other Resources (e.g., Key Vault)**:
   - For some Azure resources, the private IP address may not be automatically resolved.
   - Communication to these resources should still be possible via **ExpressRoute**.
   - If the private IP cannot be resolved, you may need to manually add a record to the `hosts` file on the server where Terraform is running.

### **How to Verify Connectivity**
1. Use `telnet` or similar tools to confirm connectivity to the private IP address of the resource:
   ```bash
   telnet <private-ip> 443
   ```

2. If connectivity fails due to DNS resolution issues, add an entry to the `hosts` file:
   ```bash
   sudo vi /etc/hosts
   # Add the following line
   <private-ip> <resource-name>.privatelink.azure.com
   ```

   For example:
   ```bash
   10.0.0.5 my-keyvault-name.vaultcore.azure.net
   ```

3. Retry the Terraform command after updating the `hosts` file.

---

## Deployment Guide

### Setup
1. Navigate to the `shared-infra/` folder:
    ```bash
    cd uc-infra-ops/
    ```

2. Initialize Terraform:
    ```bash
    terraform init
    ```

3. Validate the configuration:
    ```bash
    terraform validate
    ```

### Deployment

1. Plan the changes:
    ```bash
    terraform plan -var-file="config.tfvars"
    ```

2. Apply the changes:
    ```bash
    terraform apply -var-file="config.tfvars"
    ```

3. View outputs:
    ```bash
    terraform output
    ```

## Roadmap

### Planned Improvements

* Dynamic Resource Creation:
  * Automate catalog and schema generation based on external inputs (e.g., CSV or database)

* Enhanced Monitoring:
  * Add audit logging and change tracking

* DevOps Integration:
  * Integrate with CI/CD pipelines for automated deployment

## Contributing

Contributions are welcome! Please submit pull requests or open issues for improvements.
