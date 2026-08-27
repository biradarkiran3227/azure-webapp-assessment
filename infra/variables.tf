variable "subscription_id" {
  description = "Azure subscription ID."
  type        = string
  default     = null
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID."
  type        = string
  default     = null
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "centralindia"
}

variable "environment" {
  description = "Deployment environment."
  type        = string

  validation {
    condition     = contains(["dev", "preprod", "prod"], var.environment)
    error_message = "environment must be dev, preprod or prod."
  }
}

variable "project_name" {
  description = "Short application/project name used in resource naming."
  type        = string
  default     = "webapp"
}

variable "name_prefix" {
  description = "Environment-specific naming prefix."
  type        = string
}

variable "app_service_sku" {
  description = "App Service Plan SKU."
  type        = string
}

variable "worker_count" {
  description = "Number of App Service workers."
  type        = number
  default     = 1
}

variable "allowed_ip_cidrs" {
  description = "Optional CIDRs allowed to reach the App Service."
  type        = list(string)
  default     = []
}

variable "enable_production_slot" {
  description = "Create a production staging slot."
  type        = bool
  default     = false
}

variable "create_demo_certificate" {
  description = "Create a self-signed demo certificate in Key Vault. Do not use this as the production certificate strategy."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common Azure tags."
  type        = map(string)
  default     = {}
}
