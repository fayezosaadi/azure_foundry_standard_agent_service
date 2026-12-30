resource "azurerm_role_assignment" "project_access" {
  for_each = var.project_access

  scope                = azapi_resource.ai_project.id
  role_definition_name = each.value.role
  principal_id         = each.value.principal_id
  principal_type       = each.value.principal_type
}
