
resource "aws_security_group" "shopscale_alb_sg" {
  name        = "shopscale-alb-sg"
  description = "Allow HTTP and HTTPS traffic to ALB"
  vpc_id      = aws_vpc.shopscale_vpc.id

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "shopscale-alb-sg"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_security_group" "shopscale_ecs_sg" {
  name        = "shopscale-ecs-sg"
  description = "Allow traffic from ALB to ECS"
  vpc_id      = aws_vpc.shopscale_vpc.id

  ingress {
    description     = "Allow frontend traffic from ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.shopscale_alb_sg.id]
  }

  ingress {
    description     = "Allow backend traffic from ALB"
    from_port       = 4001
    to_port         = 4001
    protocol        = "tcp"
    security_groups = [aws_security_group.shopscale_alb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "shopscale-ecs-sg"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_security_group" "shopscale_rds_sg" {
  name        = "shopscale-rds-sg"
  description = "Allow PostgreSQL traffic only from ECS"
  vpc_id      = aws_vpc.shopscale_vpc.id

  ingress {
    description     = "Allow PostgreSQL from ECS"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.shopscale_ecs_sg.id]
  }

  tags = {
    Name        = "shopscale-rds-sg"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

