environment             = "preprod"
name_prefix             = "acme-preprod"
location                = "centralindia"
app_service_sku         = "P1v3"
worker_count            = 2
enable_production_slot  = false
create_demo_certificate = false

allowed_ip_cidrs = []

tags = {
  Owner       = "platform-team"
  CostCenter  = "engineering"
  Criticality = "medium"
}
