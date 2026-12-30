# Only created when standard_agent_setup is true: your own storage for files, search indexes and conversations.

resource "azurerm_storage_account" "storage" {
  count = local.standard

  name                            = local.storage_account_name
  resource_group_name             = var.resource_group.name
  location                        = var.location
  account_kind                    = "StorageV2"
  account_tier                    = "Standard"
  account_replication_type        = "ZRS"
  shared_access_key_enabled       = false
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  tags                            = merge(var.tags, { what_is_this = "Storage Account" })

  network_rules {
    default_action = "Allow"
    bypass         = ["AzureServices"]
  }

  blob_properties {
    delete_retention_policy {
      days = 7
    }
  }

  lifecycle {
    prevent_destroy = false
  }
}

resource "azurerm_search_service" "search" {
  count = local.standard

  name                = local.ai_search_name
  resource_group_name = var.resource_group.name
  location            = coalesce(var.ai_search_location, var.location)
  sku                 = "basic"
  semantic_search_sku = "free"

  local_authentication_enabled  = false
  public_network_access_enabled = true

  tags = merge(var.tags, { what_is_this = "Azure AI Search" })
}

resource "azurerm_cosmosdb_account" "cosmos" {
  count = local.standard

  name                = local.cosmos_account_name
  location            = var.location
  resource_group_name = var.resource_group.name
  offer_type          = "Standard"
  kind                = "GlobalDocumentDB"

  # Pay per request instead of for reserved capacity. Changing this later deletes the account and its data.
  capabilities {
    name = "EnableServerless"
  }

  consistency_policy {
    consistency_level = "Session"
  }

  geo_location {
    location          = var.location
    failover_priority = 0
  }

  public_network_access_enabled      = true
  local_authentication_enabled       = false
  access_key_metadata_writes_enabled = false

  tags = merge(var.tags, { what_is_this = "Cosmos DB" })

  lifecycle {
    prevent_destroy = false
  }
}

resource "azapi_resource" "storage_connection" {
  count = local.standard

  type      = "Microsoft.CognitiveServices/accounts/projects/connections@2026-11-15-preview"
  name      = azurerm_storage_account.storage[0].name
  parent_id = azapi_resource.ai_project.id

  body = {
    properties = {
      category = "AzureStorageAccount"
      target   = azurerm_storage_account.storage[0].primary_blob_endpoint
      authType = "AAD"
      metadata = {
        ApiType    = "Azure"
        ResourceId = azurerm_storage_account.storage[0].id
        location   = var.location
      }
    }
  }
}

resource "azapi_resource" "search_connection" {
  count = local.standard

  type      = "Microsoft.CognitiveServices/accounts/projects/connections@2026-11-15-preview"
  name      = azurerm_search_service.search[0].name
  parent_id = azapi_resource.ai_project.id

  body = {
    properties = {
      category = "CognitiveSearch"
      target   = "https://${azurerm_search_service.search[0].name}.search.windows.net"
      authType = "AAD"
      metadata = {
        ApiType    = "Azure"
        ResourceId = azurerm_search_service.search[0].id
        location   = azurerm_search_service.search[0].location
      }
    }
  }
}

resource "azapi_resource" "cosmos_connection" {
  count = local.standard

  type      = "Microsoft.CognitiveServices/accounts/projects/connections@2026-11-15-preview"
  name      = azurerm_cosmosdb_account.cosmos[0].name
  parent_id = azapi_resource.ai_project.id

  body = {
    properties = {
      category = "CosmosDB"
      target   = azurerm_cosmosdb_account.cosmos[0].endpoint
      authType = "AAD"
      metadata = {
        ApiType    = "Azure"
        ResourceId = azurerm_cosmosdb_account.cosmos[0].id
        location   = var.location
      }
    }
  }
}

resource "azurerm_role_assignment" "storage_blob_data_contributor" {
  count = local.standard

  scope                = azurerm_storage_account.storage[0].id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azapi_resource.ai_project.identity[0].principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "search_index_data_contributor" {
  count = local.standard

  scope                = azurerm_search_service.search[0].id
  role_definition_name = "Search Index Data Contributor"
  principal_id         = azapi_resource.ai_project.identity[0].principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "search_service_contributor" {
  count = local.standard

  scope                = azurerm_search_service.search[0].id
  role_definition_name = "Search Service Contributor"
  principal_id         = azapi_resource.ai_project.identity[0].principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "cosmos_db_operator" {
  count = local.standard

  scope                = azurerm_cosmosdb_account.cosmos[0].id
  role_definition_name = "Cosmos DB Operator"
  principal_id         = azapi_resource.ai_project.identity[0].principal_id
  principal_type       = "ServicePrincipal"
}

resource "time_sleep" "wait_for_rbac" {
  count = local.standard

  depends_on = [
    azurerm_role_assignment.storage_blob_data_contributor,
    azurerm_role_assignment.search_index_data_contributor,
    azurerm_role_assignment.search_service_contributor,
    azurerm_role_assignment.cosmos_db_operator
  ]
  create_duration = "60s"
}

resource "azapi_resource" "account_capability_host" {
  count = local.standard

  type                      = "Microsoft.CognitiveServices/accounts/capabilityHosts@2026-11-15-preview"
  name                      = "${local.account_name}-capHost"
  parent_id                 = azapi_resource.ai_foundry.id
  schema_validation_enabled = false

  body = {
    properties = {
      capabilityHostKind = "Agents"
    }
  }

  timeouts {
    create = "60m"
  }

  depends_on = [
    azapi_resource.ai_project,
    azapi_resource.storage_connection,
    azapi_resource.search_connection,
    azapi_resource.cosmos_connection,
    time_sleep.wait_for_rbac
  ]
}

resource "azapi_resource" "project_capability_host" {
  count = local.standard

  type                      = "Microsoft.CognitiveServices/accounts/projects/capabilityHosts@2026-11-15-preview"
  name                      = "${local.project_name}-capHost"
  parent_id                 = azapi_resource.ai_project.id
  schema_validation_enabled = false

  body = {
    properties = {
      capabilityHostKind       = "Agents"
      storageConnections       = [azurerm_storage_account.storage[0].name]
      vectorStoreConnections   = [azurerm_search_service.search[0].name]
      threadStorageConnections = [azurerm_cosmosdb_account.cosmos[0].name]
    }
  }

  timeouts {
    create = "60m"
  }

  depends_on = [azapi_resource.account_capability_host]
}

resource "azurerm_cosmosdb_sql_role_assignment" "cosmos_contributor" {
  count = local.standard

  resource_group_name = var.resource_group.name
  account_name        = azurerm_cosmosdb_account.cosmos[0].name
  role_definition_id  = "${azurerm_cosmosdb_account.cosmos[0].id}/sqlRoleDefinitions/00000000-0000-0000-0000-000000000002"
  principal_id        = azapi_resource.ai_project.identity[0].principal_id
  scope               = "${azurerm_cosmosdb_account.cosmos[0].id}/dbs/enterprise_memory"

  depends_on = [azapi_resource.project_capability_host]
}

# The agents' own containers need more than Contributor. The condition limits it to those containers.
resource "azurerm_role_assignment" "storage_blob_data_owner" {
  count = local.standard

  scope                = azurerm_storage_account.storage[0].id
  role_definition_name = "Storage Blob Data Owner"
  principal_id         = azapi_resource.ai_project.identity[0].principal_id
  principal_type       = "ServicePrincipal"
  condition_version    = "2.0"
  condition            = <<-EOT
    (
      (
        !(ActionMatches{'Microsoft.Storage/storageAccounts/blobServices/containers/blobs/tags/read'})
        AND !(ActionMatches{'Microsoft.Storage/storageAccounts/blobServices/containers/blobs/filter/action'})
        AND !(ActionMatches{'Microsoft.Storage/storageAccounts/blobServices/containers/blobs/tags/write'})
      )
      OR
      (
        @Resource[Microsoft.Storage/storageAccounts/blobServices/containers:name] StringStartsWithIgnoreCase '${local.project_guid}'
        AND @Resource[Microsoft.Storage/storageAccounts/blobServices/containers:name] StringLikeIgnoreCase '*-azureml-agent'
      )
    )
  EOT

  depends_on = [azapi_resource.project_capability_host]
}
