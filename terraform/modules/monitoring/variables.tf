variable "name" {
  description = "Name of the Log Analytics workspace."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the workspace (shared services live with the hub)."
  type        = string
}

variable "retention_in_days" {
  description = "How long logs are kept. 30 is the minimum for this tier and is enough for a lab."
  type        = number
  default     = 30
}

variable "daily_quota_gb" {
  description = "Daily ingestion cap in GB. Stops a runaway log source from costing money."
  type        = number
  default     = 0.1
}

variable "nsg_ids" {
  description = "Map of label to NSG resource ID. Each NSG gets a diagnostic setting sending its logs to the workspace."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags applied to every resource in the module."
  type        = map(string)
}

variable "alert_email" {
  description = "Email address that receives alerts."
  type        = string
  sensitive   = true
}

variable "action_group_name" {
  description = "Name of the action group."
  type        = string
}

variable "vm_id" {
  description = "Resource ID of the VM the CPU alert watches."
  type        = string
}

variable "vm_name" {
  description = "Name of the VM, used to name the alert."
  type        = string
}

variable "cpu_threshold" {
  description = "Average CPU percentage that triggers the alert."
  type        = number
  default     = 80
}