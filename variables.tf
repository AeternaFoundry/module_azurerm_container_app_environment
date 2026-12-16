variable "container_app_environments" {
  description = <<EOT
Map of container_app_environments, attributes below
Required:
    - location
    - name
    - resource_group_name
Optional:
    - dapr_application_insights_connection_string
    - dapr_application_insights_connection_string_key_vault_id (with dapr_application_insights_connection_string_key_vault_secret_name, reads dapr_application_insights_connection_string from Key Vault instead)
    - dapr_application_insights_connection_string_key_vault_secret_name (with dapr_application_insights_connection_string_key_vault_id, reads dapr_application_insights_connection_string from Key Vault instead)
    - infrastructure_resource_group_name
    - infrastructure_subnet_id
    - internal_load_balancer_enabled
    - log_analytics_workspace_id
    - logs_destination
    - mutual_tls_enabled
    - public_network_access
    - tags
    - zone_redundancy_enabled
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
    - workload_profile (block):
        - maximum_count (optional)
        - minimum_count (optional)
        - name (required)
        - workload_profile_type (required)
EOT

  type = map(object({
    location                                                          = string
    name                                                              = string
    resource_group_name                                               = string
    dapr_application_insights_connection_string                       = optional(string)
    dapr_application_insights_connection_string_key_vault_id          = optional(string)
    dapr_application_insights_connection_string_key_vault_secret_name = optional(string)
    infrastructure_resource_group_name                                = optional(string)
    infrastructure_subnet_id                                          = optional(string)
    internal_load_balancer_enabled                                    = optional(bool)
    log_analytics_workspace_id                                        = optional(string)
    logs_destination                                                  = optional(string)
    mutual_tls_enabled                                                = optional(bool)
    public_network_access                                             = optional(string)
    tags                                                              = optional(map(string))
    zone_redundancy_enabled                                           = optional(bool)
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
    workload_profile = optional(list(object({
      maximum_count         = optional(number)
      minimum_count         = optional(number)
      name                  = string
      workload_profile_type = string
    })))
  }))
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        (v.dapr_application_insights_connection_string_key_vault_id == null) == (v.dapr_application_insights_connection_string_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both dapr_application_insights_connection_string_key_vault_id and dapr_application_insights_connection_string_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        v.dapr_application_insights_connection_string == null || (length(v.dapr_application_insights_connection_string) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        v.log_analytics_workspace_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.log_analytics_workspace_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        v.logs_destination == null || (contains(["azure-monitor", "log-analytics"], v.logs_destination))
      )
    ])
    error_message = "must be one of: \"azure-monitor\", \"log-analytics\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        v.infrastructure_resource_group_name == null || (length(v.infrastructure_resource_group_name) <= 90)
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        v.infrastructure_resource_group_name == null || (!endswith(v.infrastructure_resource_group_name, "."))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        v.infrastructure_resource_group_name == null || (length(v.infrastructure_resource_group_name) != 0)
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        v.infrastructure_resource_group_name == null || (can(regex("^[-\\w._()]+$", v.infrastructure_resource_group_name)))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        v.infrastructure_subnet_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.infrastructure_subnet_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        v.public_network_access == null || (contains(["Disabled", "Enabled"], v.public_network_access))
      )
    ])
    error_message = "must be one of: \"Disabled\", \"Enabled\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        v.workload_profile == null || alltrue([for item in v.workload_profile : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        v.workload_profile == null || alltrue([for item in v.workload_profile : (contains(["Consumption", "Consumption-GPU-NC24-A100", "Consumption-GPU-NC8as-T4", "D4", "D8", "D16", "D32", "E4", "E8", "E16", "E32", "NC24-A100", "NC48-A100", "NC96-A100"], item.workload_profile_type))])
      )
    ])
    error_message = "must be one of: \"Consumption\", \"Consumption-GPU-NC24-A100\", \"Consumption-GPU-NC8as-T4\", \"D4\", \"D8\", \"D16\", \"D32\", \"E4\", \"E8\", \"E16\", \"E32\", \"NC24-A100\", \"NC48-A100\", \"NC96-A100\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environments : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 5 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

