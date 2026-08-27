locals {
  name_prefix = lower(replace("${var.name_prefix}-${var.project_name}", "_", "-"))

  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      ManagedBy   = "Terraform"
      Project     = var.project_name
    }
  )
}
