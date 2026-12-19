
resource "aws_ecs_task_definition" "shopscale_frontend" {
  family                   = "shopscale-frontend"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512

  execution_role_arn = aws_iam_role.shopscale_ecs_execution_role.arn
  task_role_arn      = aws_iam_role.shopscale_ecs_task_role.arn

  container_definitions = jsonencode([
    {
      name      = "frontend"
      image     = "${aws_ecr_repository.shopscale_frontend.repository_url}:${var.image_tag}"
      essential = true

      portMappings = [
        {
          containerPort = 80
          hostPort      = 80
          protocol      = "tcp"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.shopscale_logs.name
          "awslogs-region"        = "ap-southeast-2"
          "awslogs-stream-prefix" = "frontend"
        }
      }
    }
  ])

  tags = {
    Name        = "shopscale-frontend-task"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_ecs_task_definition" "shopscale_backend" {
  family                   = "shopscale-backend"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 512
  memory                   = 1024

  execution_role_arn = aws_iam_role.shopscale_ecs_execution_role.arn
  task_role_arn      = aws_iam_role.shopscale_ecs_task_role.arn


  container_definitions = jsonencode([
    {
      name      = "backend"
      image     = "${aws_ecr_repository.shopscale_backend.repository_url}:${var.image_tag}"
      essential = true

      portMappings = [
        {
          containerPort = 4001
          hostPort      = 4001
          protocol      = "tcp"
        }
      ]


      secrets = [
        {
          name      = "DATABASE_URL"
          valueFrom = "${aws_secretsmanager_secret.shopscale_backend_secret.arn}:DATABASE_URL::"
        },
        {
          name      = "JWT_SECRET"
          valueFrom = "${aws_secretsmanager_secret.shopscale_backend_secret.arn}:JWT_SECRET::"
        }
      ]


      environment = [
        {
          name  = "NODE_ENV"
          value = "production"
        },
        {
          name  = "PORT"
          value = "4001"
        },
        {
          name  = "STRIPE_CURRENCY"
          value = "usd"
        }
      ]



      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.shopscale_logs.name
          "awslogs-region"        = "ap-southeast-2"
          "awslogs-stream-prefix" = "backend"
        }
      }
    }
  ])

  tags = {
    Name        = "shopscale-backend-task"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}
