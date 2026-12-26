terraform {

  required_providers {
    azapi = {
      source  = "azure/azapi"
      version = "~> 2.14.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.9.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.14.0"
    }
  }

  required_version = ">= 1.7.5"
}
