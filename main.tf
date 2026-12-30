resource "azapi_resource" "ai_foundry" {
  type      = "Microsoft.CognitiveServices/accounts@2026-11-15-preview"
  name      = local.account_name
  location  = var.location
  parent_id = var.resource_group.id

  identity {
    type = "SystemAssigned"
  }

  body = {
    kind = "AIServices"
    sku = {
      name = "S0"
    }
    properties = {
      allowProjectManagement = true
      customSubDomainName    = local.account_name
      publicNetworkAccess    = "Enabled"
      disableLocalAuth       = true
      networkAcls = {
        defaultAction       = "Allow"
        virtualNetworkRules = []
        ipRules             = []
      }
    }
  }

  tags = merge(var.tags, { what_is_this = "Foundry Account" })
}

resource "azapi_resource" "ai_project" {
  type      = "Microsoft.CognitiveServices/accounts/projects@2026-11-15-preview"
  name      = local.project_name
  location  = var.location
  parent_id = azapi_resource.ai_foundry.id

  identity {
    type = "SystemAssigned"
  }

  body = {
    properties = {
      description = "${local.setup} agent project"
      displayName = local.project_name
    }
  }

  response_export_values = ["properties.internalId"]

  tags = merge(var.tags, { what_is_this = "Foundry Project" })

  depends_on = [azapi_resource.ai_foundry]
}

resource "azapi_resource" "model_deployment" {
  for_each = var.deployments

  type      = "Microsoft.CognitiveServices/accounts/deployments@2026-11-15-preview"
  name      = each.key
  parent_id = azapi_resource.ai_foundry.id

  body = {
    sku = {
      capacity = each.value.sku.capacity
      name     = each.value.sku.name
    }
    properties = {
      model = {
        name    = each.value.model.name
        format  = each.value.model.format
        version = each.value.model.version
      }
    }
  }

  depends_on = [azapi_resource.ai_project]
}
