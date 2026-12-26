# Microsoft Foundry Agent Service: Standard Agent Setup

This Terraform module provisions resources for standard agent setup with bring-your-own search and storage (BYOS).

## Description

- Creates a Cognitive Services Account
- Deploys models provided in the `deployments` variable (e.g., GPT-4.1)
- Creates a project
- **Creates Azure Storage Account for agent data**
- **Creates Azure AI Search for agent indexing**
- **Creates Cosmos DB for agent threads**
- Connects these resources to the project

## Standard Setup

- You manage and control the storage, search, and database resources
- Better for production workloads requiring specific configurations
- Supports customer-managed keys and private networking
- More control over data residency and compliance

## Resources Created

- Microsoft Foundry account
- Microsoft Foundry project
- model deployments
- Storage Account (for agent file storage)
- Azure AI Search (for agent indexing)
- Cosmos DB Account (for agent threads)
- Connections and RBAC assignments

## Documentation

- [Set up your agent environment](https://learn.microsoft.com/en-us/azure/ai-services/agents/environment-setup)
- [azurerm_storage_account - Terraform](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_account)
- [azurerm_search_service - Terraform](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/search_service)
- [AzAPI Provider](https://registry.terraform.io/providers/azure/azapi/latest/docs)

`Tags: Microsoft.CognitiveServices/accounts/projects, Standard Agent, BYOS`

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.7.5 |
| <a name="requirement_azapi"></a> [azapi](#requirement\_azapi) | ~> 2.14.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 5.16.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | ~> 3.9.0 |
| <a name="requirement_time"></a> [time](#requirement\_time) | ~> 0.14.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azapi"></a> [azapi](#provider\_azapi) | 2.14.0 |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 5.16.0 |
| <a name="provider_time"></a> [time](#provider\_time) | 0.14.2 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azapi_resource.account_capability_host](https://registry.terraform.io/providers/azure/azapi/latest/docs/resources/resource) | resource |
| [azapi_resource.ai_foundry](https://registry.terraform.io/providers/azure/azapi/latest/docs/resources/resource) | resource |
| [azapi_resource.ai_project](https://registry.terraform.io/providers/azure/azapi/latest/docs/resources/resource) | resource |
| [azapi_resource.cosmos_connection](https://registry.terraform.io/providers/azure/azapi/latest/docs/resources/resource) | resource |
| [azapi_resource.model_deployment](https://registry.terraform.io/providers/azure/azapi/latest/docs/resources/resource) | resource |
| [azapi_resource.project_capability_host](https://registry.terraform.io/providers/azure/azapi/latest/docs/resources/resource) | resource |
| [azapi_resource.search_connection](https://registry.terraform.io/providers/azure/azapi/latest/docs/resources/resource) | resource |
| [azapi_resource.storage_connection](https://registry.terraform.io/providers/azure/azapi/latest/docs/resources/resource) | resource |
| [azurerm_cosmosdb_account.cosmos](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cosmosdb_account) | resource |
| [azurerm_cosmosdb_sql_role_assignment.cosmos_contributor](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cosmosdb_sql_role_assignment) | resource |
| [azurerm_role_assignment.cosmos_db_operator](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.search_index_data_contributor](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.search_service_contributor](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.storage_blob_data_contributor](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_search_service.search](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/search_service) | resource |
| [azurerm_storage_account.storage](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_account) | resource |
| [time_sleep.wait_for_rbac](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_ai_search_location"></a> [ai\_search\_location](#input\_ai\_search\_location) | The Azure region where AI Search resources will be deployed | `string` | n/a | yes |
| <a name="input_ai_services_name_prefix"></a> [ai\_services\_name\_prefix](#input\_ai\_services\_name\_prefix) | Prefix for AI Foundry account name | `string` | `"aif-acc"` | no |
| <a name="input_deployments"></a> [deployments](#input\_deployments) | n/a | <pre>map(object({<br/>    model = object({<br/>      name    = string<br/>      format  = string<br/>      version = optional(string, null)<br/>    })<br/>    sku = object({<br/>      name     = string<br/>      capacity = optional(number, 1)<br/>    })<br/>  }))</pre> | `{}` | no |
| <a name="input_location"></a> [location](#input\_location) | The Azure region where resources will be deployed | `string` | n/a | yes |
| <a name="input_network_identity"></a> [network\_identity](#input\_network\_identity) | n/a | <pre>object({<br/>    workspace = string<br/>    iteration = string<br/>  })</pre> | n/a | yes |
| <a name="input_project_name_prefix"></a> [project\_name\_prefix](#input\_project\_name\_prefix) | The name of the project | `string` | `"aif-prj"` | no |
| <a name="input_resource_group"></a> [resource\_group](#input\_resource\_group) | n/a | <pre>object({<br/>    id       = string<br/>    name     = string<br/>    location = string<br/>  })</pre> | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | n/a | `object({})` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_ai_foundry_id"></a> [ai\_foundry\_id](#output\_ai\_foundry\_id) | The ID of the AI Foundry account |
| <a name="output_ai_project_id"></a> [ai\_project\_id](#output\_ai\_project\_id) | The ID of the AI Foundry project |
| <a name="output_cosmos_account_name"></a> [cosmos\_account\_name](#output\_cosmos\_account\_name) | The name of the Cosmos DB account |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | The name of the resource group |
| <a name="output_search_service_name"></a> [search\_service\_name](#output\_search\_service\_name) | The name of the search service |
| <a name="output_storage_account_name"></a> [storage\_account\_name](#output\_storage\_account\_name) | The name of the storage account |
<!-- END_TF_DOCS -->
