variable "location" {
  description = "The Azure region where resources will be deployed"
  type        = string
}

variable "ai_search_location" {
  description = "The Azure region where AI Search resources will be deployed"
  type        = string
}

variable "network_identity" {
  type = object({
    workspace = string
    iteration = string
  })
}

variable "resource_group" {
  type = object({
    id       = string
    name     = string
    location = string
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
  type = object({})
}
