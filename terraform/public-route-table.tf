
resource "aws_route_table" "shopscale_public_rt" {
  vpc_id = aws_vpc.shopscale_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.shopscale_igw.id
  }

  tags = {
    Name        = "shopscale-public-rt"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_route_table_association" "public_subnet_association" {
  for_each = {
    public_a = aws_subnet.shopscale_subnets["shopscale_public_1"].id
    public_b = aws_subnet.shopscale_subnets["shopscale_public_2"].id
  }

  subnet_id      = each.value
  route_table_id = aws_route_table.shopscale_public_rt.id
}
