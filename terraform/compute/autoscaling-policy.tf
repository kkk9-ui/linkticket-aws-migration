# LINKTICKET WEB ASG - CPU Target Tracking Policy

resource "aws_autoscaling_policy" "web_cpu_target" {
  name                   = "linkticket-web-cpu-target-60"
  autoscaling_group_name = aws_autoscaling_group.web.name
  policy_type            = "TargetTrackingScaling"

  estimated_instance_warmup = 0

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 60.0

    disable_scale_in = false
  }
}
