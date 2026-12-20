variable "vm_name" {
  description = "Name of the virtual machine."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group the VM and NIC go into (the spoke's RG)."
  type        = string
}

variable "subnet_id" {
  description = "Subnet the VM's network card joins."
  type        = string
}

variable "vm_size" {
  description = "VM size. B2ats_v2 is the cheapest x64 size this subscription can use in UK South (B1s is blocked)."
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "admin_username" {
  description = "Local admin account on the VM."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "Contents of the SSH public key (not a path)."
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource in the module."
  type        = map(string)
}