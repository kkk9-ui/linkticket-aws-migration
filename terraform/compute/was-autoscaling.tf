
# =========================================================
# LINKTICKET WAS Auto Scaling
#
# Existing WAS-1 / WAS-2 are attached to the ASG.
# Desired capacity: 2
# Maximum capacity: 3
# CPU target tracking: 60%
#
# IMPORTANT:
# - Existing WAS instances must be protected separately.
# - Launch Template application bootstrap is not completed.
# - Do not apply until the execution plan is reviewed.
# =========================================================

resource "aws_launch_template" "was_asg" {
  name_prefix   = "linkticket-prd-was-asg-"
  description   = "WAS ASG using existing WAS AMI"
  image_id      = "ami-0b16df67c71d7b1ba"
  instance_type = var.instance_type

  iam_instance_profile {
    name = "linkticket-was-instance-profile"
  }

  vpc_security_group_ids = [
    data.aws_security_group.was.id
  ]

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
      Name        = "linkticket-prd-was-asg"
      Project     = var.project_name
      Environment = var.environment
      Role        = "WAS"
      ManagedBy   = "Terraform"
      Owner       = "B"
    }
  }

  lifecycle {
    create_before_destroy = true

    # Preserve existing Launch Template description and User Data.
    # WAS ASG remains pinned to version 2.
    ignore_changes = [
      description,
      user_data
    ]
  }
}

resource "aws_autoscaling_group" "was" {
  name = "linkticket-prd-was-asg-recovery"

  # Existing WAS-1 / WAS-2
  min_size         = 2
  desired_capacity = 2

  # Allow one additional WAS instance
  max_size = 3

  vpc_zone_identifier = [
    data.aws_subnet.app_a.id,
    data.aws_subnet.app_c.id
  ]

  target_group_arns         = ["arn:aws:elasticloadbalancing:ap-northeast-2:034220092639:targetgroup/linkticket-was-asg-tg/a4c13950c493c675"]
  health_check_type         = "EC2"
  health_check_grace_period = 0
  default_cooldown          = 300

  # Protect newly attached/launched instances
  # from ordinary scale-in by default.
  protect_from_scale_in = true

  launch_template {
    id      = aws_launch_template.was_asg.id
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

    # Preserve desired capacity adjusted by Auto Scaling
    ignore_changes = [desired_capacity]
  }
}

resource "aws_autoscaling_policy" "was_cpu_target" {
  name                   = "linkticket-was-cpu-target-60"
  autoscaling_group_name = aws_autoscaling_group.was.name
  policy_type            = "TargetTrackingScaling"

  estimated_instance_warmup = 0

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value     = 60.0
    disable_scale_in = false
  }
}
