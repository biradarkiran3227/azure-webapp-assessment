environment             = "dev"
name_prefix             = "acme-dev"
location                = "centralindia"
app_service_sku         = "B1"
worker_count            = 1
enable_production_slot  = false
create_demo_certificate = true

# Example only. Replace with real corporate source IPs.
allowed_ip_cidrs = []

tags = {
  Owner       = "platform-team"
  CostCenter  = "engineering"
  Criticality = "low"
}
