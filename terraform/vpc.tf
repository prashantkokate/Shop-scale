resource "aws_vpc" "shopscale_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "shopscale-vpc"
    Environment = "production"
    Project     = "ShopScale"
    ManagedBy   = "Terraform"
  }
}