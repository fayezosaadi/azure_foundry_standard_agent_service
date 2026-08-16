resource "azapi_resource" "storage_connection" {
  type      = "Microsoft.CognitiveServices/accounts/projects/connections@2025-04-01-preview"
  name      = azurerm_storage_account.storage.name
  parent_id = azurerm_cognitive_account_project.ai_foundry_project.id

  body = {
    properties = {
      category = "AzureStorageAccount"
      target   = azurerm_storage_account.storage.primary_blob_endpoint
      authType = "AAD"
      metadata = {
        ApiType    = "Azure"
        ResourceId = azurerm_storage_account.storage.id
        location   = azurerm_storage_account.storage.location
      }
    }
  }

  depends_on = [
    azurerm_cognitive_account_project.ai_foundry_project
  ]
}

resource "azapi_resource" "search_connection" {
  type      = "Microsoft.CognitiveServices/accounts/projects/connections@2025-04-01-preview"
  name      = azurerm_search_service.search.name
  parent_id = azurerm_cognitive_account_project.ai_foundry_project.id

  body = {
    properties = {
      category = "CognitiveSearch"
      target   = "https://${azurerm_search_service.search.name}.search.windows.net"
      authType = "AAD"
      metadata = {
        ApiType    = "Azure"
        ResourceId = azurerm_search_service.search.id
        location   = azurerm_search_service.search.location
      }
    }
  }

  depends_on = [
    azurerm_cognitive_account_project.ai_foundry_project
  ]
}

resource "azapi_resource" "cosmos_connection" {
  type      = "Microsoft.CognitiveServices/accounts/projects/connections@2025-04-01-preview"
  name      = azurerm_cosmosdb_account.cosmos.name
  parent_id = azurerm_cognitive_account_project.ai_foundry_project.id

  body = {
    properties = {
      category = "CosmosDb"
      target   = azurerm_cosmosdb_account.cosmos.endpoint
      authType = "AAD"
      metadata = {
        ApiType    = "Azure"
        ResourceId = azurerm_cosmosdb_account.cosmos.id
        location   = azurerm_cosmosdb_account.cosmos.location
      }
    }
  }

  depends_on = [
    azurerm_cognitive_account_project.ai_foundry_project
  ]
}

resource "azapi_resource" "additional_connections" {
  for_each = var.connections

  type      = "Microsoft.CognitiveServices/accounts/projects/connections@2025-06-01"
  name      = each.key
  parent_id = azurerm_cognitive_account_project.ai_foundry_project.id

  body = {
    properties = {
      category = each.value.category
      target   = each.value.target
      authType = each.value.authType
      metadata = {
        ApiType    = "Azure"
        ResourceId = each.value.target
        # location   = var.location
      }
    }
  }

  sensitive_body = each.value.credentials == null ? {} : {
    properties = {
      credentials = each.value.credentials
    }
  }

  depends_on = [
    azurerm_cognitive_account_project.ai_foundry_project
  ]
}
