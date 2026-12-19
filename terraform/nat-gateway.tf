
resource "aws_eip" "shopscale_nat_eip" {
  domain = "vpc"

  tags = {
    Name        = "shopscale-nat-eip"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_nat_gateway" "shopscale_nat" {
  allocation_id = aws_eip.shopscale_nat_eip.id
  subnet_id     = aws_subnet.shopscale_subnets["shopscale_public_1"].id

  tags = {
    Name        = "shopscale-nat-gateway"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }

  depends_on = [aws_internet_gateway.shopscale_igw]
}


resource "aws_route_table" "shopscale_private_app_rt" {
  vpc_id = aws_vpc.shopscale_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.shopscale_nat.id
  }

  tags = {
    Name        = "shopscale-private-app-rt"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_route_table_association" "private_app_subnet_association" {
  for_each = {
    app_a = aws_subnet.shopscale_subnets["shopscale_private_1"].id
    app_b = aws_subnet.shopscale_subnets["shopscale_private_2"].id
  }

  subnet_id      = each.value
  route_table_id = aws_route_table.shopscale_private_app_rt.id
}


resource "aws_route_table" "shopscale_private_db_rt" {
  vpc_id = aws_vpc.shopscale_vpc.id

  tags = {
    Name        = "shopscale-private-db-rt"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_route_table_association" "private_db_subnet_association" {
  for_each = {
    db_a = aws_subnet.shopscale_subnets["shopscale_private_db_1"].id
    db_b = aws_subnet.shopscale_subnets["shopscale_private_db_2"].id
  }

  subnet_id      = each.value
  route_table_id = aws_route_table.shopscale_private_db_rt.id
}
