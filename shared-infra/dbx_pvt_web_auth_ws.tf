# Databricks Virtual Network
resource "azurerm_virtual_network" "dbw_web_auth_vnet" {
  name                = "${local.prefix}-dbw-web-auth-vnet"
  location            = var.location
  resource_group_name = var.rg_dbx_shared
  address_space       = [var.cidr_web_auth]
  tags                = local.tags
  encryption {
    enforcement = "AllowUnencrypted"
  }
}

# Databricks Network Security Group
resource "azurerm_network_security_group" "app_sg" {
  name                = "${azurerm_virtual_network.dbw_web_auth_vnet.name}-nsg"
  location            = var.location
  resource_group_name = var.rg_dbx_shared
  tags                = local.tags
}

# Databricks NSG Rules
resource "azurerm_network_security_rule" "app_aad" {
  name                        = "AllowAAD"
  priority                    = 200
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "AzureActiveDirectory"
  resource_group_name         = var.rg_dbx_shared
  network_security_group_name = azurerm_network_security_group.app_sg.name
}

resource "azurerm_network_security_rule" "app_azfrontdoor" {
  name                        = "AllowAzureFrontDoor"
  priority                    = 201
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "AzureFrontDoor.Frontend"
  resource_group_name         = var.rg_dbx_shared
  network_security_group_name = azurerm_network_security_group.app_sg.name
}

# Databricks Subnets
resource "azurerm_subnet" "web_auth_public" {
  name                 = "${local.prefix}-dbw-web-auth-snet-public"
  resource_group_name  = var.rg_dbx_shared
  virtual_network_name = azurerm_virtual_network.dbw_web_auth_vnet.name
  address_prefixes     = [cidrsubnet(var.cidr_web_auth, 1, 0)]

  private_endpoint_network_policies             = "Enabled"
  private_link_service_network_policies_enabled = true

  delegation {
    name = "databricks"
    service_delegation {
      name = "Microsoft.Databricks/workspaces"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
        "Microsoft.Network/virtualNetworks/subnets/prepareNetworkPolicies/action",
        "Microsoft.Network/virtualNetworks/subnets/unprepareNetworkPolicies/action"
      ]
    }
  }

  lifecycle {
    ignore_changes = [
      service_endpoints,
    ]
  }
}

resource "azurerm_subnet" "web_auth_private" {
  name                 = "${local.prefix}-dbw-web-auth-snet-private"
  resource_group_name  = var.rg_dbx_shared
  virtual_network_name = azurerm_virtual_network.dbw_web_auth_vnet.name
  address_prefixes     = [cidrsubnet(var.cidr_web_auth, 1, 1)]

  private_endpoint_network_policies             = "Enabled"
  private_link_service_network_policies_enabled = true

  delegation {
    name = "databricks"
    service_delegation {
      name = "Microsoft.Databricks/workspaces"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
        "Microsoft.Network/virtualNetworks/subnets/prepareNetworkPolicies/action",
        "Microsoft.Network/virtualNetworks/subnets/unprepareNetworkPolicies/action"
      ]
    }
  }

  lifecycle {
    ignore_changes = [
      service_endpoints,
    ]
  }
}

# Subnet NSG Associations
resource "azurerm_subnet_network_security_group_association" "web_auth_private" {
  subnet_id                 = azurerm_subnet.web_auth_private.id
  network_security_group_id = azurerm_network_security_group.shared_sg.id
}

resource "azurerm_subnet_network_security_group_association" "web_auth_public" {
  subnet_id                 = azurerm_subnet.web_auth_public.id
  network_security_group_id = azurerm_network_security_group.shared_sg.id
}

# Databricks Private DNS Zone
resource "azurerm_private_dns_zone" "databricks_private_dns_zone" {
  name                = "privatelink.azuredatabricks.net"
  resource_group_name = var.rg_dbx_shared
}

resource "azurerm_private_dns_zone_virtual_network_link" "databricks_private_dns_vnet_link" {
  name                  = "${azurerm_virtual_network.dbw_web_auth_vnet.name}-dns-link"
  resource_group_name   = var.rg_dbx_shared
  private_dns_zone_name = azurerm_private_dns_zone.databricks_private_dns_zone.name
  virtual_network_id    = azurerm_virtual_network.dbw_web_auth_vnet.id
}

# Databricks Workspace
resource "azurerm_databricks_workspace" "web_auth_workspace" {
  name                                  = "${local.prefix}-dbw-web-auth"
  resource_group_name                   = var.rg_dbx_shared
  location                              = var.location
  sku                                   = "premium"
  public_network_access_enabled         = false
  network_security_group_rules_required = "NoAzureDatabricksRules"
  customer_managed_key_enabled          = true
  infrastructure_encryption_enabled     = true
  managed_resource_group_name           = "${local.prefix}-dbw-web-auth-managed-rg"

  custom_parameters {
    no_public_ip                                         = true
    virtual_network_id                                   = azurerm_virtual_network.dbw_web_auth_vnet.id
    private_subnet_name                                  = azurerm_subnet.web_auth_private.name
    public_subnet_name                                   = azurerm_subnet.web_auth_public.name
    public_subnet_network_security_group_association_id  = azurerm_subnet_network_security_group_association.web_auth_public.id
    private_subnet_network_security_group_association_id = azurerm_subnet_network_security_group_association.web_auth_private.id
    storage_account_name                                 = local.dbfsname
  }

  depends_on = [
    azurerm_subnet_network_security_group_association.web_auth_public,
    azurerm_subnet_network_security_group_association.web_auth_private
  ]
}
