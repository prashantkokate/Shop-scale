
resource "aws_secretsmanager_secret" "shopscale_backend_secret" {
  name        = "shopscale/production/backend"
  description = "ShopScale backend production environment secrets"

  tags = {
    Name        = "shopscale-backend-secret"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_secretsmanager_secret" "shopscale_frontend_secret" {
  name        = "shopscale/production/frontend"
  description = "ShopScale frontend production configuration"

  tags = {
    Name        = "shopscale-frontend-secret"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}
