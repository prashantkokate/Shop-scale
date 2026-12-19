
resource "aws_db_subnet_group" "shopscale_db_subnet_group" {
  name = "shopscale-db-subnet-group"

  subnet_ids = [
    aws_subnet.shopscale_subnets["shopscale_private_db_1"].id,
    aws_subnet.shopscale_subnets["shopscale_private_db_2"].id
  ]

  tags = {
    Name        = "shopscale-db-subnet-group"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_db_instance" "shopscale_postgres" {
  identifier     = "shopscale-postgres"
  engine         = "postgres"
  instance_class = "db.t4g.micro"

  allocated_storage     = 20
  max_allocated_storage = 100
  storage_encrypted     = true

  db_name  = "shopscale"
  username = "shopscale_admin"

  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.shopscale_db_subnet_group.name
  vpc_security_group_ids = [aws_security_group.shopscale_rds_sg.id]

  publicly_accessible = false
  multi_az            = false

  # backup_retention_period = 7
  deletion_protection = false

  skip_final_snapshot       = false
  final_snapshot_identifier = "shopscale-postgres-final"

  tags = {
    Name        = "shopscale-postgres"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}
