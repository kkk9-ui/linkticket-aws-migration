# ==========================================================
# LINKTICKET Application Load Balancer
# ==========================================================

resource "aws_lb" "web" {
  name               = "${local.name_prefix}-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [
    data.aws_security_group.alb.id
  ]

  subnets = [
    data.aws_subnet.public_a.id,
    data.aws_subnet.public_c.id
  ]

  enable_deletion_protection = false

  tags = {
    Name        = "${local.name_prefix}-alb"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = "B"
  }
}

# ==========================================================
# WEB Target Group
# ==========================================================

resource "aws_lb_target_group" "web" {
  name        = "${local.name_prefix}-web-tg"
  port        = 80
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = data.aws_vpc.linkticket.id

  health_check {
    enabled             = true
    path                = "/health"
    protocol            = "HTTP"
    port                = "traffic-port"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    interval            = 30
    timeout             = 5
    matcher             = "200-399"
  }

  tags = {
    Name        = "${local.name_prefix}-web-tg"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = "B"
  }
}

# ==========================================================
# Register Existing WEB EC2
# ==========================================================


# ==========================================================
# HTTP Listener - Redirect to HTTPS
# ==========================================================

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.web.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }

  tags = {
    Owner       = "B"
    Project     = "LINKTICKET"
    Environment = "prd"
  }
}

# ==========================================================
# HTTPS Listener - ACM Certificate
# ==========================================================

resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.web.arn
  port              = 443
  protocol          = "HTTPS"

  certificate_arn = "arn:aws:acm:ap-northeast-2:034220092639:certificate/3baa309f-e284-4213-8ebd-be8693ee2d42"

  ssl_policy = "ELBSecurityPolicy-TLS13-1-2-2021-06"

  default_action {
    type = "forward"

    forward {
      target_group {
        arn    = aws_lb_target_group.web.arn
        weight = 1
      }

      stickiness {
        enabled  = false
        duration = 300
      }
    }
  }

  tags = {
    Owner       = "B"
    Project     = "LINKTICKET"
    Environment = "prd"
  }
}

# Register WEB-2 for ALB high availability
