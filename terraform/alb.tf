
resource "aws_lb" "shopscale_alb" {
  name               = "shopscale-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [
    aws_security_group.shopscale_alb_sg.id
  ]

  subnets = [
    aws_subnet.shopscale_subnets["shopscale_public_1"].id,
    aws_subnet.shopscale_subnets["shopscale_public_2"].id
  ]

  enable_deletion_protection = false

  tags = {
    Name        = "shopscale-alb"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_lb_target_group" "shopscale_backend_tg" {
  name        = "shopscale-backend-tg"
  port        = 4001
  protocol    = "HTTP"
  vpc_id      = aws_vpc.shopscale_vpc.id
  target_type = "ip"

  health_check {
    enabled             = true
    path                = "/health/db"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name        = "shopscale-backend-tg"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_lb_target_group" "shopscale_frontend_tg" {
  name        = "shopscale-frontend-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = aws_vpc.shopscale_vpc.id
  target_type = "ip"

  health_check {
    enabled             = true
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name        = "shopscale-frontend-tg"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_lb_listener" "shopscale_http_listener" {
  load_balancer_arn = aws_lb.shopscale_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.shopscale_frontend_tg.arn
  }
}

# Backend API routes - Rule 1
resource "aws_lb_listener_rule" "shopscale_backend_rule" {
  listener_arn = aws_lb_listener.shopscale_http_listener.arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.shopscale_backend_tg.arn
  }

  condition {
    path_pattern {
      values = [
        "/auth*",
        "/oauth*",
        "/products*"
      ]
    }
  }
}

# Backend API routes - Rule 2
resource "aws_lb_listener_rule" "shopscale_backend_rule_2" {
  listener_arn = aws_lb_listener.shopscale_http_listener.arn
  priority     = 101

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.shopscale_backend_tg.arn
  }

  condition {
    path_pattern {
      values = [
        "/users*",
        "/cart*",
        "/orders*"
      ]
    }
  }
}

# Backend API routes - Rule 3
resource "aws_lb_listener_rule" "shopscale_backend_rule_3" {
  listener_arn = aws_lb_listener.shopscale_http_listener.arn
  priority     = 102

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.shopscale_backend_tg.arn
  }

  condition {
    path_pattern {
      values = [
        "/payments*"
      ]
    }
  }
}
