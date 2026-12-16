variable "monitor_scheduled_query_rules_alert_v2s" {
  description = <<EOT
Map of monitor_scheduled_query_rules_alert_v2s, attributes below
Required:
    - evaluation_frequency
    - location
    - name
    - resource_group_name
    - scopes
    - severity
    - window_duration
    - criteria (block):
        - dimension (optional, block):
            - name (required)
            - operator (required)
            - values (required)
        - failing_periods (optional, block):
            - minimum_failing_periods_to_trigger_alert (required)
            - number_of_evaluation_periods (required)
        - metric_measure_column (optional)
        - operator (required)
        - query (required)
        - resource_id_column (optional)
        - threshold (required)
        - time_aggregation_method (required)
Optional:
    - auto_mitigation_enabled
    - description
    - display_name
    - enabled
    - mute_actions_after_alert_duration
    - query_time_range_override
    - skip_query_validation
    - tags
    - target_resource_types
    - workspace_alerts_storage_enabled
    - action (block):
        - action_groups (optional)
        - custom_properties (optional)
        - email_subject (optional)
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    evaluation_frequency              = string
    location                          = string
    name                              = string
    resource_group_name               = string
    scopes                            = list(string)
    severity                          = number
    window_duration                   = string
    auto_mitigation_enabled           = optional(bool)
    description                       = optional(string)
    display_name                      = optional(string)
    enabled                           = optional(bool)
    mute_actions_after_alert_duration = optional(string)
    query_time_range_override         = optional(string)
    skip_query_validation             = optional(bool)
    tags                              = optional(map(string))
    target_resource_types             = optional(list(string))
    workspace_alerts_storage_enabled  = optional(bool)
    criteria = list(object({
      dimension = optional(list(object({
        name     = string
        operator = string
        values   = list(string)
      })))
      failing_periods = optional(object({
        minimum_failing_periods_to_trigger_alert = number
        number_of_evaluation_periods             = number
      }))
      metric_measure_column   = optional(string)
      operator                = string
      query                   = string
      resource_id_column      = optional(string)
      threshold               = number
      time_aggregation_method = string
    }))
    action = optional(object({
      action_groups     = optional(list(string))
      custom_properties = optional(map(string))
      email_subject     = optional(string)
    }))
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
  }))
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        length(v.criteria) >= 1
      )
    ])
    error_message = "Each criteria list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        alltrue([for item in v.criteria : (length(item.query) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        alltrue([for item in v.criteria : (contains(["Equal", "GreaterThan", "GreaterThanOrEqual", "LessThan", "LessThanOrEqual"], item.operator))])
      )
    ])
    error_message = "must be one of: \"Equal\", \"GreaterThan\", \"GreaterThanOrEqual\", \"LessThan\", \"LessThanOrEqual\""
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        alltrue([for item in v.criteria : (contains(["Average", "Count", "Maximum", "Minimum", "Total"], item.time_aggregation_method))])
      )
    ])
    error_message = "must be one of: \"Average\", \"Count\", \"Maximum\", \"Minimum\", \"Total\""
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        alltrue([for item in v.criteria : (item.dimension == null || alltrue([for item in item.dimension : (length(item.name) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        alltrue([for item in v.criteria : (item.dimension == null || alltrue([for item in item.dimension : (contains(["Exclude", "Include"], item.operator))]))])
      )
    ])
    error_message = "must be one of: \"Exclude\", \"Include\""
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        alltrue([for item in v.criteria : (item.dimension == null || alltrue([for item in item.dimension : (alltrue([for x in item.values : length(x) > 0]))]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        alltrue([for item in v.criteria : (item.failing_periods == null || (item.failing_periods.minimum_failing_periods_to_trigger_alert >= 1 && item.failing_periods.minimum_failing_periods_to_trigger_alert <= 6))])
      )
    ])
    error_message = "must be between 1 and 6"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        alltrue([for item in v.criteria : (item.failing_periods == null || (item.failing_periods.number_of_evaluation_periods >= 1 && item.failing_periods.number_of_evaluation_periods <= 6))])
      )
    ])
    error_message = "must be between 1 and 6"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        alltrue([for item in v.criteria : (item.metric_measure_column == null || (length(item.metric_measure_column) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        alltrue([for item in v.criteria : (item.resource_id_column == null || (length(item.resource_id_column) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        contains(["PT1M", "PT5M", "PT10M", "PT15M", "PT30M", "PT45M", "PT1H", "PT2H", "PT3H", "PT4H", "PT5H", "PT6H", "P1D"], v.evaluation_frequency)
      )
    ])
    error_message = "must be one of: \"PT1M\", \"PT5M\", \"PT10M\", \"PT15M\", \"PT30M\", \"PT45M\", \"PT1H\", \"PT2H\", \"PT3H\", \"PT4H\", \"PT5H\", \"PT6H\", \"P1D\""
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        alltrue([for x in v.scopes : can(regex("^(/[^/]+/[^/]+)+$", x))])
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        v.severity >= 0 && v.severity <= 4
      )
    ])
    error_message = "must be between 0 and 4"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        contains(["PT1M", "PT5M", "PT10M", "PT15M", "PT30M", "PT45M", "PT1H", "PT2H", "PT3H", "PT4H", "PT5H", "PT6H", "P1D", "P2D"], v.window_duration)
      )
    ])
    error_message = "must be one of: \"PT1M\", \"PT5M\", \"PT10M\", \"PT15M\", \"PT30M\", \"PT45M\", \"PT1H\", \"PT2H\", \"PT3H\", \"PT4H\", \"PT5H\", \"PT6H\", \"P1D\", \"P2D\""
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        v.action == null || (v.action.action_groups == null || (alltrue([for x in v.action.action_groups : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        v.action == null || (v.action.email_subject == null || (length(v.action.email_subject) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        v.display_name == null || (length(v.display_name) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        v.mute_actions_after_alert_duration == null || (contains(["PT5M", "PT10M", "PT15M", "PT30M", "PT45M", "PT1H", "PT2H", "PT3H", "PT4H", "PT5H", "PT6H", "P1D", "P2D"], v.mute_actions_after_alert_duration))
      )
    ])
    error_message = "must be one of: \"PT5M\", \"PT10M\", \"PT15M\", \"PT30M\", \"PT45M\", \"PT1H\", \"PT2H\", \"PT3H\", \"PT4H\", \"PT5H\", \"PT6H\", \"P1D\", \"P2D\""
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        v.query_time_range_override == null || (contains(["PT5M", "PT10M", "PT15M", "PT20M", "PT30M", "PT45M", "PT1H", "PT2H", "PT3H", "PT4H", "PT5H", "PT6H", "P1D", "P2D"], v.query_time_range_override))
      )
    ])
    error_message = "must be one of: \"PT5M\", \"PT10M\", \"PT15M\", \"PT20M\", \"PT30M\", \"PT45M\", \"PT1H\", \"PT2H\", \"PT3H\", \"PT4H\", \"PT5H\", \"PT6H\", \"P1D\", \"P2D\""
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  validation {
    condition = alltrue([
      for k, v in var.monitor_scheduled_query_rules_alert_v2s : (
        v.target_resource_types == null || (alltrue([for x in v.target_resource_types : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

