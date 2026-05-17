module "tenant" {
  source = "./modules/tenant"

  tenant_name = var.tenant_name
  db_name     = var.db_name
  namespace   = var.namespace
}
