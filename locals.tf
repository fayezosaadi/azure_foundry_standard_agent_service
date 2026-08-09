locals {
  environment_map = {
    "prod"    = "prd"
    "default" = "prd"
  }

  workspace            = lower(var.network_identity.workspace)
  environment          = local.environment_map[terraform.workspace]
  name_suffix          = "${local.environment}${var.network_identity.iteration}"
  account_name         = "aif-acc-${local.workspace}-${local.name_suffix}"
  project_name         = "aif-prj-${local.workspace}-${local.name_suffix}"
  cosmos_account_name  = "cosmos-${local.workspace}-${local.name_suffix}"
  ai_search_name       = "srch-${local.workspace}-${local.name_suffix}"
  storage_account_name = "st${local.workspace}${local.name_suffix}"
}
