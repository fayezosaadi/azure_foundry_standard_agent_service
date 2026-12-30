output "resource_group_name" {
  description = "The name of the resource group"
  value       = var.resource_group.name
}

output "ai_foundry_id" {
  description = "The ID of the AI Foundry account"
  value       = azapi_resource.ai_foundry.id
}

output "ai_project_id" {
  description = "The ID of the AI Foundry project"
  value       = azapi_resource.ai_project.id
}

output "storage_account_name" {
  description = "The name of the storage account. Empty in the basic setup"
  value       = one(azurerm_storage_account.storage[*].name)
}

output "search_service_name" {
  description = "The name of the search service. Empty in the basic setup"
  value       = one(azurerm_search_service.search[*].name)
}

output "cosmos_account_name" {
  description = "The name of the Cosmos DB account. Empty in the basic setup"
  value       = one(azurerm_cosmosdb_account.cosmos[*].name)
}

output "ai_project_endpoint" {
  description = "The address apps use to reach the project"
  value       = "https://${local.account_name}.services.ai.azure.com/api/projects/${local.project_name}"
}

output "ai_project_principal_id" {
  description = "The ID of the project's own identity. Give it a role on the services you connect"
  value       = azapi_resource.ai_project.identity[0].principal_id
}
