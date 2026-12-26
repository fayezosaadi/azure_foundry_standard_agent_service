locals {
  environment_map = {
    "staging"    = "stg"
    "production" = "prd"
    "default"    = "stg"
  }

  workspace            = lower(var.network_identity.workspace)
  environment          = local.environment_map[terraform.workspace]
  name_suffix          = "${local.environment}${var.network_identity.iteration}"
  account_name         = lower("${var.ai_services_name_prefix}-${local.workspace}-${local.name_suffix}")
  project_name         = lower("${var.project_name_prefix}-${local.workspace}-${local.name_suffix}")
  storage_account_name = "aifstr${local.workspace}${local.name_suffix}"
  ai_search_name       = "aif-search-${local.workspace}-${local.name_suffix}"
  cosmos_account_name  = "aif-cosmos-${local.workspace}-${local.name_suffix}"
}
