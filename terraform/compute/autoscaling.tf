# LINKTICKET WEB Auto Scaling - additive resources only.
# This file does not change the existing EC2, ALB, Redis, or IAM resources.

locals {
  asg_web_user_data = replace(
    replace(
      file("${path.module}/asg-web-user-data.sh"),
      "__NGINX_MAIN_BASE64__",
      filebase64("${path.module}/web2-nginx-main.conf")
    ),
    "__NGINX_SITE_BASE64__",
    filebase64("${path.module}/asg-web-nginx.conf")
  )
}

resource "aws_launch_template" "web_asg" {
  name_prefix   = "linkticket-prd-web-asg-"
  description   = "Add Owner B tag for IAM access"
  image_id      = var.ami_id
  instance_type = var.instance_type
  user_data     = base64encode(local.asg_web_user_data)

  iam_instance_profile {
    name = "linkticket-web-instance-profile"
  }

  vpc_security_group_ids = [data.aws_security_group.web.id]

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      volume_size           = 20
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name        = "linkticket-prd-web-asg"
      Project     = var.project_name
      Environment = var.environment
      Role        = "WEB"
      ManagedBy   = "Terraform"
      Owner       = "B"
    }
  }

  tag_specifications {
    resource_type = "volume"
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"

    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_group" "web" {
  name                = "linkticket-prd-web-asg-recovery"
  min_size            = 2
  desired_capacity    = 2
  max_size            = 3
  vpc_zone_identifier = [data.aws_subnet.app_a.id, data.aws_subnet.app_c.id]

  # Keep the existing production WEB target group attached.
  # Existing WEB instances are protected from ordinary scale-in.
  target_group_arns         = [aws_lb_target_group.web.arn]
  protect_from_scale_in     = true
  health_check_type         = "EC2"
  health_check_grace_period = 0
  default_cooldown          = 300

  launch_template {
    id      = aws_launch_template.web_asg.id
    version = "2"
  }

  tag {
    key                 = "Project"
    value               = var.project_name
    propagate_at_launch = true
  }

  tag {
    key                 = "Owner"
    value               = "B"
    propagate_at_launch = true
  }

  lifecycle {
    create_before_destroy = true
  }
}
