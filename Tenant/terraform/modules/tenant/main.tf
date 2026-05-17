resource "aws_secretsmanager_secret" "tenant_secret" {
  name = "tenant-${var.tenant_name}-credentials"
}
