environment             = "prod"
name_prefix             = "acme-prod"
location                = "centralindia"
app_service_sku         = "P2v3"
worker_count            = 3
enable_production_slot  = true
create_demo_certificate = false

allowed_ip_cidrs = []

tags = {
  Owner       = "platform-team"
  CostCenter  = "engineering"
  Criticality = "high"
}
