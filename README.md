# azure-terraform-foundry-agent-service

Terraform module for Microsoft Foundry's Agent Service. It creates a Foundry account, a project and the models you list
in `deployments`. Based on
Microsoft's [samples](https://github.com/microsoft-foundry/foundry-samples/tree/main/infrastructure).

Access keys are turned off everywhere, so people and apps sign in with Entra and need a role.

## Basic or standard

| `standard_agent_setup`                       | `false`: basic (default)     | `true`: standard                                                 |
|----------------------------------------------|------------------------------|------------------------------------------------------------------|
| Agents' files, search indexes, conversations | Stored by Microsoft          | In your own Storage, AI Search and Cosmos DB, which this creates |
| Cost when idle                               | Only files you leave there   | About $74 a month for AI Search                                  |
| Good for                                     | Prototypes without real data | Sensitive data, or full control over it                          |

Choose before you start. Switching later doesn't move existing agents, files or conversations, and may need a new
project.

In both, the model still reads your data. With the `GlobalStandard` type, that can happen in any region. For sensitive
data, use a regional type such as `Standard`, if the model has it.

## Usage

```hcl
module "foundry" {
  source = "git::https://github.com/tech4life-labs/azure-terraform-foundry-agent-service.git?ref=COMMIT" # v1.0.0

  name           = "chatapp"
  name_suffix = var.name_suffix # such as prd1
  resource_group = data.azurerm_resource_group.chatapp
  location       = "eastus2"
  tags           = module.metadata.tags

  standard_agent_setup = false

  # Lets the app talk to agents
  project_access = {
    app = {
      principal_id = azurerm_user_assigned_identity.app.principal_id
      role         = "Foundry Agent Consumer"
    }
  }

  deployments = {
    "gpt-4.1" = {
      model = { name = "gpt-4.1", format = "OpenAI", version = "2025-04-14" }
      sku = { name = "GlobalStandard", capacity = 100 }
    }
  }
}
```

What the calling code needs depends on what you use:

| Needs                                                                   | Basic | Standard | `project_access` |
|-------------------------------------------------------------------------|-------|----------|------------------|
| `Microsoft.CognitiveServices` registered in the subscription            | Yes   | Yes      |                  |
| `Microsoft.DocumentDB`, `Microsoft.Search`, `Microsoft.Storage` too     |       | Yes      |                  |
| Permission to assign roles in the resource group. Contributor can't     |       | Yes      | Yes              |
| `storage_use_azuread = true` in the `azurerm` provider, as keys are off |       | Yes      |                  |

## Giving apps and people access

Use `project_access`, with the narrowest role that works. Any role is accepted, but these are the usual ones:

| Role                     | Can                                                                                    |
|--------------------------|----------------------------------------------------------------------------------------|
| `Foundry Agent Consumer` | Only talk to agents that already exist                                                 |
| `Foundry User`           | Also create, change and delete agents, use models, and read the secrets of connections |

For an app, use a user-assigned identity. It exists before the app does, so it can already have its role when the app
starts. The app connects to `ai_project_endpoint` from the outputs.

## Connecting other services

`extra_connections` tells the project where a service is. Avoid keys if the service allows it: the project then signs in
with its own identity (`ai_project_principal_id`), which needs a role on that service.

For example Application Insights, to trace what agents do. Traces can contain prompts and answers.
`Microsoft.OperationalInsights` and `Microsoft.Insights` must be registered in the subscription.

```hcl
resource "azurerm_log_analytics_workspace" "logs" {
  name                = "log-chatapp-${var.name_suffix}"
  resource_group_name = data.azurerm_resource_group.chatapp.name
  location            = "eastus2"
  retention_in_days   = 30
}

resource "azurerm_application_insights" "insights" {
  name                = "appi-chatapp-${var.name_suffix}"
  resource_group_name = data.azurerm_resource_group.chatapp.name
  location            = "eastus2"
  workspace_id        = azurerm_log_analytics_workspace.logs.id
  application_type    = "web"

  local_authentication_enabled = false # no keys, only Entra sign-in
}

module "foundry" {
  # ...

  extra_connections = {
    appinsights = {
      category  = "AppInsights"
      target    = azurerm_application_insights.insights.id
      auth_type = "ProjectManagedIdentity"
      metadata = {
        ApiType                             = "Azure"
        ResourceId                          = azurerm_application_insights.insights.id
        ApplicationInsightsConnectionString = azurerm_application_insights.insights.connection_string
      }
    }
  }
}

# The first role lets the project send traces. Evaluations need the other two, to read them.
resource "azurerm_role_assignment" "insights" {
  for_each = toset(["Monitoring Metrics Publisher", "Log Analytics Reader", "Privileged Monitoring Data Reader"])

  scope                = azurerm_application_insights.insights.id
  role_definition_name = each.value
  principal_id         = module.foundry.ai_project_principal_id
  principal_type       = "ServicePrincipal"
}
```

For a service that does need a key, use `auth_type = "ApiKey"` and `credentials = { key = ... }`.

## Destroying and creating it again

Azure keeps a deleted Foundry account for 48 hours, and its name stays taken. To use the same name again sooner, or to
erase its data, delete it for good:

```sh
az cognitiveservices account list-deleted --query "[].{name:name, location:location}" -o table
az cognitiveservices account purge --name NAME --resource-group RESOURCE_GROUP --location LOCATION
```

## Documentation

- [Standard agent setup](https://learn.microsoft.com/en-us/azure/foundry/agents/concepts/standard-agent-setup)
- [Use your own resources](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/use-your-own-resources)

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.3 |
| <a name="requirement_azapi"></a> [azapi](#requirement\_azapi) | ~> 2.14.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 5.16.0 |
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
| [azapi_resource.extra_connection](https://registry.terraform.io/providers/azure/azapi/latest/docs/resources/resource) | resource |
| [azapi_resource.model_deployment](https://registry.terraform.io/providers/azure/azapi/latest/docs/resources/resource) | resource |
| [azapi_resource.project_capability_host](https://registry.terraform.io/providers/azure/azapi/latest/docs/resources/resource) | resource |
| [azapi_resource.search_connection](https://registry.terraform.io/providers/azure/azapi/latest/docs/resources/resource) | resource |
| [azapi_resource.storage_connection](https://registry.terraform.io/providers/azure/azapi/latest/docs/resources/resource) | resource |
| [azurerm_cosmosdb_account.cosmos](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cosmosdb_account) | resource |
| [azurerm_cosmosdb_sql_role_assignment.cosmos_contributor](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/cosmosdb_sql_role_assignment) | resource |
| [azurerm_role_assignment.cosmos_db_operator](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.project_access](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.search_index_data_contributor](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.search_service_contributor](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.storage_blob_data_contributor](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.storage_blob_data_owner](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_search_service.search](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/search_service) | resource |
| [azurerm_storage_account.storage](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_account) | resource |
| [time_sleep.wait_for_rbac](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_ai_search_location"></a> [ai\_search\_location](#input\_ai\_search\_location) | The Azure region for AI Search, if it should differ from location. Only for the standard setup | `string` | `null` | no |
| <a name="input_ai_services_name_prefix"></a> [ai\_services\_name\_prefix](#input\_ai\_services\_name\_prefix) | Prefix for AI Foundry account name | `string` | `"aif-acc"` | no |
| <a name="input_deployments"></a> [deployments](#input\_deployments) | Models to deploy. The key is the name your app uses | <pre>map(object({<br/>    model = object({<br/>      name    = string<br/>      format  = string<br/>      version = optional(string, null)<br/>    })<br/>    sku = object({<br/>      name     = string<br/>      capacity = optional(number, 1)<br/>    })<br/>  }))</pre> | `{}` | no |
| <a name="input_extra_connections"></a> [extra\_connections](#input\_extra\_connections) | More services to connect to the project, such as Application Insights. The key is the connection's name. Leave out credentials when auth\_type is AAD or ProjectManagedIdentity. Terraform can't see when credentials change, so increase credentials\_version to create the connection again with the new ones | <pre>map(object({<br/>    category            = string<br/>    target              = string<br/>    auth_type           = string<br/>    metadata            = optional(map(string), {})<br/>    credentials         = optional(map(string))<br/>    credentials_version = optional(number, 1)<br/>  }))</pre> | `{}` | no |
| <a name="input_location"></a> [location](#input\_location) | The Azure region where resources will be deployed | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the project this belongs to, such as chatapp. Used in every resource name | `string` | n/a | yes |
| <a name="input_name_suffix"></a> [name\_suffix](#input\_name\_suffix) | Environment and number at the end of every resource name, such as prd1 | `string` | n/a | yes |
| <a name="input_project_access"></a> [project\_access](#input\_project\_access) | Who can use the project, such as the managed identity of an app. The key is any name you like. Use principal\_type User for people | <pre>map(object({<br/>    principal_id   = string<br/>    role           = string<br/>    principal_type = optional(string, "ServicePrincipal")<br/>  }))</pre> | `{}` | no |
| <a name="input_project_name_prefix"></a> [project\_name\_prefix](#input\_project\_name\_prefix) | The name of the project | `string` | `"aif-prj"` | no |
| <a name="input_resource_group"></a> [resource\_group](#input\_resource\_group) | The resource group to deploy into | <pre>object({<br/>    id   = string<br/>    name = string<br/>  })</pre> | n/a | yes |
| <a name="input_standard_agent_setup"></a> [standard\_agent\_setup](#input\_standard\_agent\_setup) | false (basic): Microsoft stores the agents' files, search indexes and conversations. true (standard): they're stored in your own Storage, AI Search and Cosmos DB, which this creates | `bool` | `false` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags for every resource | `map(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_ai_foundry_id"></a> [ai\_foundry\_id](#output\_ai\_foundry\_id) | The ID of the AI Foundry account |
| <a name="output_ai_project_endpoint"></a> [ai\_project\_endpoint](#output\_ai\_project\_endpoint) | The address apps use to reach the project |
| <a name="output_ai_project_id"></a> [ai\_project\_id](#output\_ai\_project\_id) | The ID of the AI Foundry project |
| <a name="output_ai_project_principal_id"></a> [ai\_project\_principal\_id](#output\_ai\_project\_principal\_id) | The ID of the project's own identity. Give it a role on the services you connect |
| <a name="output_cosmos_account_name"></a> [cosmos\_account\_name](#output\_cosmos\_account\_name) | The name of the Cosmos DB account. Empty in the basic setup |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | The name of the resource group |
| <a name="output_search_service_name"></a> [search\_service\_name](#output\_search\_service\_name) | The name of the search service. Empty in the basic setup |
| <a name="output_storage_account_name"></a> [storage\_account\_name](#output\_storage\_account\_name) | The name of the storage account. Empty in the basic setup |
<!-- END_TF_DOCS -->
