variable "resource_group_name" {
  description = "Name of the resource group to create/use."
  type        = string
  default     = "rg-aks-devtest"
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "eastus"
}

variable "aks_name" {
  description = "Name of the AKS cluster."
  type        = string
  default     = "aks-devtest"
  validation {
    condition     = can(regex("^[A-Za-z0-9-]{1,63}$", var.aks_name))
    error_message = "aks_name may contain letters, numbers, and hyphens only, 1-63 chars."
  }
}

variable "node_count" {
  description = "Number of nodes in the system node pool."
  type        = number
  default     = 2
  validation {
    condition     = var.node_count >= 1
    error_message = "node_count must be at least 1."
  }
}

variable "node_vm_size" {
  description = "VM size for AKS nodes."
  type        = string
  default     = "Standard_DS2_v2"
}

variable "enable_auto_scaling" {
  description = "Enable cluster autoscaler on the system node pool (Dev/Test preset)."
  type        = bool
  default     = true
}

variable "min_count" {
  description = "Minimum node count for autoscaling (Dev/Test: 2)."
  type        = number
  default     = 2
}

variable "max_count" {
  description = "Maximum node count for autoscaling (Dev/Test: 100)."
  type        = number
  default     = 100
}

variable "acr_name_prefix" {
  description = "Prefix for the ACR name (lowercase alphanumeric, will get a random suffix)."
  type        = string
  default     = "acr"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,}$", var.acr_name_prefix))
    error_message = "acr_name_prefix must start with a letter and be at least 3 chars of lowercase letters, numbers or hyphens."
  }
}

variable "acr_sku" {
  description = "SKU for the Azure Container Registry. One of Basic, Standard, Premium."
  type        = string
  default     = "Basic"
  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.acr_sku)
    error_message = "acr_sku must be one of: Basic, Standard, Premium."
  }
}

variable "aks_sku_tier" {
  description = "AKS SKU tier. One of Free or Paid."
  type        = string
  default     = "Free"
  validation {
    condition     = contains(["Free", "Paid"], var.aks_sku_tier)
    error_message = "aks_sku_tier must be one of: Free, Paid."
  }
}

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default = {
    environment = "dev"
  }
}
