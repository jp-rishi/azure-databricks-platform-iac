variable "cidr_shared" {
  type    = string
  default = "10.32.9.0/24"
}

variable "cidr_web_auth" {
  type    = string
  default = "10.32.11.0/27"

}

variable "rg_shared" {
  type    = string
  default = "card-dap-shared-rg"
}

variable "rg_dbx_shared" {
  type    = string
  default = "card-dap-databricks-shared-rg"
}

variable "location" {
  type    = string
  default = "Japan East"
}

data "azurerm_client_config" "current" {
}

data "external" "me" {
  program = ["az", "account", "show", "--query", "user"]
}

locals {
  prefix   = "card-dap"
  dbfsname = "dbfs6cng4n"
  tags = {
  }
}