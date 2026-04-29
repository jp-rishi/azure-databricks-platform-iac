# Shared Resource Group
resource "azurerm_resource_group" "shared_rg" {
  name     = var.rg_shared
  location = var.location
}

# Shared Virtual Network
resource "azurerm_virtual_network" "shared_vnet" {
  name                = "${local.prefix}-shared-vnet"
  location            = var.location
  resource_group_name = var.rg_shared
  address_space       = [var.cidr_shared]
  tags                = local.tags
  encryption {
    enforcement = "AllowUnencrypted"
  }
}

# Shared Network Security Group
resource "azurerm_network_security_group" "shared_sg" {
  name                = "${azurerm_virtual_network.shared_vnet.name}-nsg"
  location            = var.location
  resource_group_name = var.rg_shared
  tags                = local.tags
}

# Shared NSG Rules
resource "azurerm_network_security_rule" "shared_aad" {
  name                        = "AllowAAD-shared"
  priority                    = 200
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "AzureActiveDirectory"
  resource_group_name         = var.rg_shared
  network_security_group_name = azurerm_network_security_group.shared_sg.name
}

resource "azurerm_network_security_rule" "shared_azfrontdoor" {
  name                        = "AllowAzureFrontDoor-shared"
  priority                    = 201
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "AzureFrontDoor.Frontend"
  resource_group_name         = var.rg_shared
  network_security_group_name = azurerm_network_security_group.shared_sg.name
}

# Shared Private DNS Zone
resource "azurerm_private_dns_zone" "dns_auth_front" {
  name                = "privatelink.azuredatabricks.net"
  resource_group_name = var.rg_shared
}

resource "azurerm_private_dns_zone_virtual_network_link" "shared_dns_vnet_link" {
  name                  = "${azurerm_virtual_network.shared_vnet.name}-dns-link"
  resource_group_name   = var.rg_shared
  private_dns_zone_name = azurerm_private_dns_zone.dns_auth_front.name
  virtual_network_id    = azurerm_virtual_network.shared_vnet.id
}

# Shared Subnet for Private Endpoints
resource "azurerm_subnet" "shared_pep_subnet" {
  name                                      = "${local.prefix}-shared-pep-snet"
  resource_group_name                       = var.rg_shared
  virtual_network_name                      = azurerm_virtual_network.shared_vnet.name
  address_prefixes                          = [cidrsubnet(var.cidr_shared, 2, 0)]
  private_endpoint_network_policies         = "Enabled"

  lifecycle {
    ignore_changes = [
      service_endpoints,
    ]
  }
}

# Shared Private Endpoints
resource "azurerm_private_endpoint" "shared_auth" {
  name                = "${local.prefix}-dbw-aadauth-pep"
  location            = var.location
  resource_group_name = var.rg_shared
  subnet_id           = azurerm_subnet.shared_pep_subnet.id

  private_service_connection {
    name                           = "${local.prefix}-dbw-web-auth-pep"
    private_connection_resource_id = azurerm_databricks_workspace.web_auth_workspace.id
    is_manual_connection           = false
    subresource_names              = ["browser_authentication"]
  }

  private_dns_zone_group {
    name                 = "private-dns-zone-auth"
    private_dns_zone_ids = [azurerm_private_dns_zone.dns_auth_front.id]
  }
}

resource "azurerm_private_endpoint" "front_pe" {
  name                = "${local.prefix}-dbw-web-auth-front-end-pep"
  location            = var.location
  resource_group_name = var.rg_shared
  subnet_id           = azurerm_subnet.shared_pep_subnet.id

  private_service_connection {
    name                           = "${local.prefix}-shared-dbw-web-auth-ui-pep"
    private_connection_resource_id = azurerm_databricks_workspace.web_auth_workspace.id
    is_manual_connection           = false
    subresource_names              = ["databricks_ui_api"]
  }

  private_dns_zone_group {
    name                 = "private-dns-zone-uiapi"
    private_dns_zone_ids = [azurerm_private_dns_zone.dns_auth_front.id]
  }
}
