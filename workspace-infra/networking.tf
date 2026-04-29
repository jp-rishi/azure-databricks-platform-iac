# Virtual Network for Databricks Workspace Environment
resource "azurerm_virtual_network" "app_vnet" {
  name                = "${local.prefix}-dbw-vnet-${local.tags.Environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.dbw_rg.name
  address_space       = var.dbw_cidr
  tags                = local.tags
  encryption {
    enforcement = "AllowUnencrypted"
  }
}

# Network Security Group
resource "azurerm_network_security_group" "app_sg" {
  name                = "${local.prefix}-dbw-nsg-${local.tags.Environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.dbw_rg.name
  tags                = local.tags
}

# NSG Flow Logs
resource "azurerm_network_watcher_flow_log" "app_sg_flow_log" {
  network_watcher_name = "NetworkWatcher_${var.location}"
  resource_group_name  = "NetworkWatcherRG"
  name                 = "${local.prefix}-dbw-nsg-flow-log-${local.tags.Environment}"

  target_resource_id = azurerm_network_security_group.app_sg.id
  storage_account_id = data.azurerm_storage_account.databricks_logs_str.id
  enabled            = true

  retention_policy {
    enabled = true
    days    = 90 # Adjust based on your retention requirements
  }
}

# NSG Rules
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
  resource_group_name         = azurerm_resource_group.dbw_rg.name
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
  resource_group_name         = azurerm_resource_group.dbw_rg.name
  network_security_group_name = azurerm_network_security_group.app_sg.name
}

# Subnets
# Public Subnet
resource "azurerm_subnet" "app_public" {
  name                 = "${local.prefix}-dbw-public-snet-${local.tags.Environment}"
  resource_group_name  = azurerm_resource_group.dbw_rg.name
  virtual_network_name = azurerm_virtual_network.app_vnet.name
  address_prefixes     = [cidrsubnet(element(var.dbw_cidr, 0), 1, 0)]

  service_endpoints = [
    "Microsoft.CognitiveServices",
  ]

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
}

resource "azurerm_subnet_network_security_group_association" "app_public" {
  subnet_id                 = azurerm_subnet.app_public.id
  network_security_group_id = azurerm_network_security_group.app_sg.id
}

variable "private_subnet_endpoints" {
  default = [
    "Microsoft.CognitiveServices", # Added this to match the current state
  ]
}

# Private Subnet
resource "azurerm_subnet" "app_private" {
  name                 = "${local.prefix}-dbw-private-snet-${local.tags.Environment}"
  resource_group_name  = azurerm_resource_group.dbw_rg.name
  virtual_network_name = azurerm_virtual_network.app_vnet.name
  address_prefixes     = [cidrsubnet(element(var.dbw_cidr, 0), 1, 1)]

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

  service_endpoints = var.private_subnet_endpoints
}

resource "azurerm_subnet_network_security_group_association" "app_private" {
  subnet_id                 = azurerm_subnet.app_private.id
  network_security_group_id = azurerm_network_security_group.app_sg.id
}

# Private Endpoint Subnet
resource "azurerm_subnet" "app_pep_snet" {
  name                              = "${local.prefix}-dbw-pep-snet-${local.tags.Environment}"
  resource_group_name               = azurerm_resource_group.dbw_rg.name
  virtual_network_name              = azurerm_virtual_network.app_vnet.name
  address_prefixes                  = [element(var.dbw_cidr, 1)]
  private_endpoint_network_policies = "Enabled"
  service_endpoints = [
    "Microsoft.CognitiveServices", # Added this to match the current state
  ]
}

# NAT Gateway
resource "azurerm_nat_gateway" "app_nat_gateway" {
  name                = "${local.prefix}-dbw-nat-gateway-${local.tags.Environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.dbw_rg.name
  sku_name            = "Standard"
}

# Public IP for NAT Gateway
resource "azurerm_public_ip" "nat_public_ip" {
  name                = "${local.prefix}-dbw-nat-public-ip-${local.tags.Environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.dbw_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# Associate Public IP to NAT Gateway
resource "azurerm_nat_gateway_public_ip_association" "nat_public_ip_association" {
  nat_gateway_id       = azurerm_nat_gateway.app_nat_gateway.id
  public_ip_address_id = azurerm_public_ip.nat_public_ip.id
}

# Subnet NAT Gateway Associations
resource "azurerm_subnet_nat_gateway_association" "public_subnet_association" {
  subnet_id      = azurerm_subnet.app_public.id
  nat_gateway_id = azurerm_nat_gateway.app_nat_gateway.id
}

resource "azurerm_subnet_nat_gateway_association" "private_subnet_association" {
  subnet_id      = azurerm_subnet.app_private.id
  nat_gateway_id = azurerm_nat_gateway.app_nat_gateway.id
}
