variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "uksouth"

  validation {
    condition     = contains(["uksouth", "ukwest"], var.location)
    error_message = "Location must be uksouth or ukwest."
  }
}

variable "environment" {
  description = "Environment name, used in resource names and tags"
  type        = string
  default     = "lab"
}

variable "owner" {
  description = "Who owns these resources, for the owner tag"
  type        = string
  default     = "pelumi"
}