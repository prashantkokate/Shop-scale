data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  subnets = {
    shopscale_public_1 = {
      cidr      = "10.0.1.0/24"
      az_index  = 0
      name      = "shopscale-public-a"
      public_ip = true
    }

    shopscale_public_2 = {
      cidr      = "10.0.2.0/24"
      az_index  = 1
      name      = "shopscale-public-b"
      public_ip = true
    }

    shopscale_private_1 = {
      cidr      = "10.0.11.0/24"
      az_index  = 0
      name      = "shopscale-private-app-a"
      public_ip = false
    }

    shopscale_private_2 = {
      cidr      = "10.0.12.0/24"
      az_index  = 1
      name      = "shopscale-private-app-b"
      public_ip = false
    }

    shopscale_private_db_1 = {
      cidr      = "10.0.21.0/24"
      az_index  = 0
      name      = "shopscale-private-db-a"
      public_ip = false
    }

    shopscale_private_db_2 = {
      cidr      = "10.0.22.0/24"
      az_index  = 1
      name      = "shopscale-private-db-b"
      public_ip = false
    }
  }
}

resource "aws_subnet" "shopscale_subnets" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.shopscale_vpc.id
  cidr_block              = each.value.cidr
  availability_zone       = data.aws_availability_zones.available.names[each.value.az_index]
  map_public_ip_on_launch = each.value.public_ip

  tags = {
    Name        = each.value.name
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}