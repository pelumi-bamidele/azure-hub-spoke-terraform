variable "name" {
  description = "Name of the Recovery Services vault."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the vault (shared services live with the hub)."
  type        = string
}

variable "vm_id" {
  description = "Resource ID of the VM to protect."
  type        = string
}

variable "retention_days" {
  description = "How many days of daily backups to keep. 7 is the minimum Azure allows."
  type        = number
  default     = 7
}

variable "backup_time" {
  description = "Time of day (UTC, 24-hour) the daily backup runs."
  type        = string
  default     = "23:00"
}

variable "tags" {
  description = "Tags applied to every resource in the module."
  type        = map(string)
}