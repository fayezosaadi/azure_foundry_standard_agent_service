resource "azapi_resource" "extra_connection" {
  for_each = var.extra_connections

  type      = "Microsoft.CognitiveServices/accounts/projects/connections@2026-11-15-preview"
  name      = each.key
  parent_id = azapi_resource.ai_project.id

  # The provider doesn't know every auth_type yet, such as ProjectManagedIdentity. Azure still checks it.
  schema_validation_enabled = false

  body = {
    properties = {
      category = each.value.category
      target   = each.value.target
      authType = each.value.auth_type
      metadata = each.value.metadata
    }
  }

  # Kept out of the plan and the state. Azure expects custom keys one level deeper than other credentials.
  sensitive_body = each.value.credentials == null ? null : {
    properties = {
      credentials = {
        "true"  = { keys = each.value.credentials }
        "false" = each.value.credentials
      }[tostring(each.value.auth_type == "CustomKeys")]
    }
  }

  # Terraform can't see when a key changes. A new version number creates the connection again, with the new key.
  replace_triggers_external_values = [each.value.credentials_version]
}
