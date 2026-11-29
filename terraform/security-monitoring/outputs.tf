
output "cloudtrail_name" {
  description = "CloudTrail 이름"
  value       = aws_cloudtrail.security.name
}

output "sns_topic_arn" {
  description = "보안 알림 SNS 주제 ARN"
  value       = aws_sns_topic.security_alerts.arn
}

output "cloudwatch_log_group_names" {
  description = "CloudWatch 로그 그룹 이름"
  value = [
    aws_cloudwatch_log_group.django.name,
    aws_cloudwatch_log_group.ssh.name,
    aws_cloudwatch_log_group.system.name,
    aws_cloudwatch_log_group.nginx_access.name,
    aws_cloudwatch_log_group.nginx_error.name
  ]
}
