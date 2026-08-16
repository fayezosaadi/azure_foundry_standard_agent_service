variable "network_identity" {
  type = object({
    workspace = string
    iteration = string
  })
}

variable "resource_group" {
  type = object({
    id   = string
    name = string
  })
}

variable "location" {
  type = string
}

variable "search_location" {
  type = string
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

variable "role_assignments" {
  type = map(object({
    role_definition_name = string
    principal_id         = string
  }))

  default = {}
}

variable "connections" {
  type = map(object({
    category = string
    target   = string
    authType = string
    metadata = object({
      ApiType    = string
      ResourceId = string
      location   = string
    })
    credentials = optional(object({
      key = string
    }))
  }))

  default = {}

  description = "A map of connections to be created for the Foundry project."
}
