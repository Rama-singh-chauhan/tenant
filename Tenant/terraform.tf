resource "random_password" "db_password" {
  name = "tenant-${var.tenant_name}-credentials"
}

resource "aws_secretsmanager_secret_version" "tenant_secret_value" {
  secret_id = aws_secretsmanager_secret.tenant_secret.id

  secret_string = jsonencode({
    username = postgresql_role.tenant_user.name
    password = random_password.db_password.result
    database = postgresql_database.tenant_db.name
  })
}

resource "aws_iam_role" "tenant_irsa_role" {
  name = "${var.tenant_name}-irsa-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = "arn:aws:iam::<ACCOUNT_ID>:oidc-provider/<OIDC_PROVIDER>"
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "<OIDC_PROVIDER>:sub" = "system:serviceaccount:${var.namespace}:${var.tenant_name}-sa"
          }
        }
      }
    ]
  })
}

resource "aws_iam_policy" "tenant_secret_policy" {
  name = "${var.tenant_name}-secret-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue"
        ]
        Resource = aws_secretsmanager_secret.tenant_secret.arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach" {
  role       = aws_iam_role.tenant_irsa_role.name
  policy_arn = aws_iam_policy.tenant_secret_policy.arn
}