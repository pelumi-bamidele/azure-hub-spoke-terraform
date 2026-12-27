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
variable "admin_ssh_public_key" {
  description = "SSH public key text for the test VM. The private key stays on your machine."
  type        = string

  validation {
    condition     = can(regex("^ssh-(rsa|ed25519) ", var.admin_ssh_public_key))
    error_message = "Must be public key text starting with ssh-rsa or ssh-ed25519, not a file path."
  }
}

variable "enable_bastion" {
  description = "Set true only while connecting to the VM. Bastion bills hourly."
  type        = bool
  default     = false
}

variable "alert_email" {
  description = "Email address that receives alerts. Set it in terraform.tfvars, which Git ignores."
  type        = string
  sensitive   = true
}

variable "network_operators_group_id" {
  description = "Object ID of the Entra group that manages the hub network."
  type        = string
}