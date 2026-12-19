
resource "aws_ecs_service" "shopscale_frontend" {
  name            = "shopscale-frontend-service"
  cluster         = aws_ecs_cluster.shopscale_cluster.id
  task_definition = aws_ecs_task_definition.shopscale_frontend.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets = [
      aws_subnet.shopscale_subnets["shopscale_private_1"].id,
      aws_subnet.shopscale_subnets["shopscale_private_2"].id
    ]

    security_groups  = [aws_security_group.shopscale_ecs_sg.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.shopscale_frontend_tg.arn
    container_name   = "frontend"
    container_port   = 80
  }


  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }


  depends_on = [
    aws_lb_listener.shopscale_http_listener
  ]

  tags = {
    Name        = "shopscale-frontend-service"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_ecs_service" "shopscale_backend" {
  name            = "shopscale-backend-service"
  cluster         = aws_ecs_cluster.shopscale_cluster.id
  task_definition = aws_ecs_task_definition.shopscale_backend.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets = [
      aws_subnet.shopscale_subnets["shopscale_private_1"].id,
      aws_subnet.shopscale_subnets["shopscale_private_2"].id
    ]

    security_groups  = [aws_security_group.shopscale_ecs_sg.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.shopscale_backend_tg.arn
    container_name   = "backend"
    container_port   = 4001
  }


  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }


  depends_on = [
    aws_lb_listener_rule.shopscale_backend_rule
  ]

  tags = {
    Name        = "shopscale-backend-service"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}
