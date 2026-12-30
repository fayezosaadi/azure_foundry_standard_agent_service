locals {
  setup    = var.standard_agent_setup ? "Standard" : "Basic"
  standard = var.standard_agent_setup ? 1 : 0

  project_guid = replace(azapi_resource.ai_project.output.properties.internalId, "/^(.{8})(.{4})(.{4})(.{4})(.{12})$/", "$1-$2-$3-$4-$5")

  account_name         = "${var.ai_services_name_prefix}-${var.name}-${var.name_suffix}"
  project_name         = "${var.project_name_prefix}-${var.name}-${var.name_suffix}"
  storage_account_name = "aifstr${replace(var.name, "-", "")}${var.name_suffix}"
  ai_search_name       = "aif-search-${var.name}-${var.name_suffix}"
  cosmos_account_name  = "aif-cosmos-${var.name}-${var.name_suffix}"
}
