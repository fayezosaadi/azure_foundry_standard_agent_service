variable "standard_agent_setup" {
  description = "false (basic): Microsoft stores the agents' files, search indexes and conversations. true (standard): they're stored in your own Storage, AI Search and Cosmos DB, which this creates"
  type        = bool
  default     = false
}

variable "location" {
  description = "The Azure region where resources will be deployed"
  type        = string
}

variable "ai_search_location" {
  description = "The Azure region for AI Search, if it should differ from location. Only for the standard setup"
  type        = string
  default     = null
}

variable "name" {
  description = "Name of the project this belongs to, such as chatapp. Used in every resource name"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]+(-[a-z0-9]+)*$", var.name))
    error_message = "Use lowercase letters, numbers and single hyphens."
  }

  validation {
    condition     = length("aifstr${replace(var.name, "-", "")}${var.name_suffix}") <= 24
    error_message = "Too long: a storage account name can only have 24 characters. With a suffix like prd1, use at most 14, not counting hyphens."
  }
}

variable "name_suffix" {
  description = "Environment and number at the end of every resource name, such as prd1"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]+$", var.name_suffix))
    error_message = "Use only lowercase letters and numbers."
  }
}

variable "resource_group" {
  description = "The resource group to deploy into"
  type = object({
    id   = string
    name = string
  })
}

variable "ai_services_name_prefix" {
  description = "Prefix for AI Foundry account name"
  type        = string
  default     = "aif-acc"
}

variable "project_name_prefix" {
  description = "The name of the project"
  type        = string
  default     = "aif-prj"
}

variable "deployments" {
  description = "Models to deploy. The key is the name your app uses"
  type = map(object({
    model = object({
      name    = string
      format  = string
      version = optional(string, null)
    })
    sku = object({
      name     = string
      capacity = optional(number, 1)
    })
  }))

  default = {}
}

variable "tags" {
  description = "Tags for every resource"
  type        = map(string)
}

variable "extra_connections" {
  description = "More services to connect to the project, such as Application Insights. The key is the connection's name. Leave out credentials when auth_type is AAD or ProjectManagedIdentity. Terraform can't see when credentials change, so increase credentials_version to create the connection again with the new ones"
  type = map(object({
    category            = string
    target              = string
    auth_type           = string
    metadata            = optional(map(string), {})
    credentials         = optional(map(string))
    credentials_version = optional(number, 1)
  }))

  default = {}
}

variable "project_access" {
  description = "Who can use the project, such as the managed identity of an app. The key is any name you like. Use principal_type User for people"
  type = map(object({
    principal_id   = string
    role           = string
    principal_type = optional(string, "ServicePrincipal")
  }))

  default = {}
}
