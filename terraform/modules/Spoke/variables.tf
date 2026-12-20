variable "spoke_name" {
  description = "Short name for this spoke, e.g. app or data"
  type        = string
}

variable "name_suffix" {
  description = "Naming suffix from the root locals"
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
  description = "Address range for this spoke VNet"
  type        = list(string)
}

variable "subnet_prefix" {
  description = "Range for the workload subnet"
  type        = string
}

variable "hub_vnet_id" {
  description = "ID of the hub VNet to peer with"
  type        = string
}

variable "hub_vnet_name" {
  description = "Name of the hub VNet, for the hub-side peering"
  type        = string
}

variable "hub_resource_group_name" {
  description = "Resource group of the hub VNet"
  type        = string
}

variable "bastion_subnet_prefix" {
  description = "Range of AzureBastionSubnet, allowed to SSH in"
  type        = string
}