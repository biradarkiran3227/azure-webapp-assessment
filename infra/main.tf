module "web_platform" {
  source = "./modules/web-platform"

  environment              = var.environment
  project_name             = var.project_name
  name_prefix              = local.name_prefix
  location                 = var.location
  app_service_sku          = var.app_service_sku
  worker_count             = var.worker_count
  allowed_ip_cidrs         = var.allowed_ip_cidrs
  enable_production_slot   = var.enable_production_slot
  create_demo_certificate  = var.create_demo_certificate
  tags                     = local.common_tags
}
