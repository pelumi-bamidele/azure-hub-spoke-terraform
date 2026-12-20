variable "name_suffix" {
  description = "Naming suffix from the root locals, e.g. pcng-lab-uks"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource that supports them"
  type        = map(string)
}

variable "address_space" {
  description = "Address range for the hub VNet"
  type        = list(string)
}

variable "bastion_subnet_prefix" {
  description = "Range for AzureBastionSubnet, must be /26 or larger"
  type        = string
}

variable "shared_subnet_prefix" {
  description = "Range for the shared-services subnet"
  type        = string
}