
resource "aws_ecs_cluster" "shopscale_cluster" {
  name = "shopscale-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  tags = {
    Name        = "shopscale-cluster"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_iam_role" "shopscale_ecs_execution_role" {
  name = "shopscale-ecs-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name        = "shopscale-ecs-execution-role"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_iam_role_policy_attachment" "shopscale_ecs_execution_policy" {
  role       = aws_iam_role.shopscale_ecs_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}


resource "aws_iam_role" "shopscale_ecs_task_role" {
  name = "shopscale-ecs-task-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name        = "shopscale-ecs-task-role"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_cloudwatch_log_group" "shopscale_logs" {
  name              = "/ecs/shopscale"
  retention_in_days = 30

  tags = {
    Name        = "shopscale-logs"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

