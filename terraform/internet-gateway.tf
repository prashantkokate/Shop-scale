
resource "aws_internet_gateway" "shopscale_igw" {
  vpc_id = aws_vpc.shopscale_vpc.id

  tags = {
    Name        = "shopscale-igw"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}
