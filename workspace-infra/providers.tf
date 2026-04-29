terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">=3.95.0"
    }

    databricks = {
      source  = "databricks/databricks"
      version = ">=1.38.0"
    }
  }
}

provider "azurerm" {
  features {}
}
