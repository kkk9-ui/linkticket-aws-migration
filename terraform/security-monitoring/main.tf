terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }

    grafana = {
      source  = "grafana/grafana"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
}



resource "aws_cloudwatch_log_group" "django" {
  name              = "/ticketing/was/django"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "ssh" {
  name              = "/ticketing/was/ssh"
  retention_in_days = 7
}

resource "aws_cloudtrail" "security" {
  name                          = "Subin-Security-Trail"
  s3_bucket_name                = "aws-cloudtrail-logs-034220092639-7779365b"
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_log_file_validation    = true
  enable_logging                = true

  cloud_watch_logs_group_arn = "arn:aws:logs:ap-northeast-2:034220092639:log-group:aws-cloudtrail-logs-034220092639-020ec8c0:*"
  cloud_watch_logs_role_arn  = "arn:aws:iam::034220092639:role/CloudTrail_CloudWatchLogs_Role"
  kms_key_id                 = "arn:aws:kms:ap-northeast-2:034220092639:key/06247988-3d14-4892-a0cd-f85edf291f62"

  tags = {
    Project = "Ticketing"
  }

  advanced_event_selector {
    name = "ManagementEvents"

    field_selector {
      field  = "eventCategory"
      equals = ["Management"]
    }
  }

  advanced_event_selector {
    name = "DBBackupObjectEvents"

    field_selector {
      field  = "resources.type"
      equals = ["AWS::S3::Object"]
    }

    field_selector {
      field  = "eventCategory"
      equals = ["Data"]
    }

    field_selector {
      field       = "resources.ARN"
      starts_with = ["arn:aws:s3:::linkticket-db-backup/"]
    }
  }

  advanced_event_selector {
    name = "NFTAssetObjectEvents"

    field_selector {
      field  = "resources.type"
      equals = ["AWS::S3::Object"]
    }

    field_selector {
      field  = "eventCategory"
      equals = ["Data"]
    }

    field_selector {
      field       = "resources.ARN"
      starts_with = ["arn:aws:s3:::linkticket-nft-assets/"]
    }
  }
}

resource "aws_sns_topic" "security_alerts" {
  name              = "Subin-Security-Alerts"
  kms_master_key_id = "arn:aws:kms:ap-northeast-2:034220092639:key/e5266eb2-b658-4a8c-ad5b-35f6018f3bd9"

  tags = {
    Project = "Ticketing"
  }
}

resource "aws_sns_topic_subscription" "security_email" {
  topic_arn = aws_sns_topic.security_alerts.arn
  protocol  = "email"
  endpoint  = "subinseol0808@gmail.com"
}

resource "aws_cloudwatch_log_metric_filter" "django_errors" {
  name           = "Ticketing-Django-Errors"
  log_group_name = aws_cloudwatch_log_group.django.name
  pattern        = "ERROR"

  metric_transformation {
    name          = "DjangoErrorCount"
    namespace     = "Ticketing/Security"
    value         = "1"
    default_value = "0"
  }
}

resource "aws_cloudwatch_metric_alarm" "django_errors" {
  alarm_name          = "Ticketing-Django-Errors-Alarm"
  alarm_description   = "Django ERROR 로그 감지"
  namespace           = "Ticketing/Security"
  metric_name         = "DjangoErrorCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  alarm_actions = [aws_sns_topic.security_alerts.arn]
  ok_actions    = [aws_sns_topic.security_alerts.arn]
}

resource "aws_cloudwatch_log_metric_filter" "ssh_failures" {
  name           = "Ticketing-SSH-Failures"
  log_group_name = aws_cloudwatch_log_group.ssh.name
  pattern        = "Failed password"

  metric_transformation {
    name          = "SSHLoginFailureCount"
    namespace     = "Ticketing/Security"
    value         = "1"
    default_value = "0"
  }
}

resource "aws_cloudwatch_metric_alarm" "ssh_failures" {
  alarm_name          = "Ticketing-SSH-Login-Failures-Alarm"
  alarm_description   = "SSH 로그인 실패 감지"
  namespace           = "Ticketing/Security"
  metric_name         = "SSHLoginFailureCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  alarm_actions = [aws_sns_topic.security_alerts.arn]
  ok_actions    = [aws_sns_topic.security_alerts.arn]
}

resource "aws_cloudwatch_log_group" "web_ssh" {
  name              = "/ticketing/web/ssh"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "web_nginx_access" {
  name              = "/ticketing/web/nginx-access"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "web_nginx_error" {
  name              = "/ticketing/web/nginx-error"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "system" {
  name              = "/ticketing/was/system"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "nginx_access" {
  name              = "/ticketing/was/nginx-access"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "nginx_error" {
  name              = "/ticketing/was/nginx-error"
  retention_in_days = 7
}

# Existing RDS monitoring alarms

resource "aws_cloudwatch_metric_alarm" "rds_cpu_high" {
  alarm_name        = "linkticket-prd-mariadb-CPU-High"
  alarm_description = "MariaDB CPU utilization exceeds 80% for 10 minutes"

  namespace           = "AWS/RDS"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 80
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    DBInstanceIdentifier = "linkticket-prd-mariadb"
  }

  alarm_actions = [aws_sns_topic.security_alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "rds_connections_high" {
  alarm_name        = "linkticket-prd-mariadb-Connections-High"
  alarm_description = "MariaDB database connections exceed 24"

  namespace           = "AWS/RDS"
  metric_name         = "DatabaseConnections"
  statistic           = "Maximum"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 24
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    DBInstanceIdentifier = "linkticket-prd-mariadb"
  }

  alarm_actions = [aws_sns_topic.security_alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "rds_storage_low" {
  alarm_name        = "linkticket-prd-mariadb-Storage-Low"
  alarm_description = "MariaDB free storage space below 2 GiB"

  namespace           = "AWS/RDS"
  metric_name         = "FreeStorageSpace"
  statistic           = "Minimum"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 2147483648
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    DBInstanceIdentifier = "linkticket-prd-mariadb"
  }

  alarm_actions = [aws_sns_topic.security_alerts.arn]
}

resource "aws_cloudwatch_log_metric_filter" "iam_policy_changes" {
  name           = "Ticketing-IAM-Policy-Changes"
  log_group_name = "aws-cloudtrail-logs-034220092639-020ec8c0"

  pattern = "{ ($.eventSource = iam.amazonaws.com) && (($.eventName = PutUserPolicy) || ($.eventName = PutRolePolicy) || ($.eventName = PutGroupPolicy) || ($.eventName = DeleteUserPolicy) || ($.eventName = DeleteRolePolicy) || ($.eventName = DeleteGroupPolicy) || ($.eventName = AttachUserPolicy) || ($.eventName = AttachRolePolicy) || ($.eventName = AttachGroupPolicy) || ($.eventName = DetachUserPolicy) || ($.eventName = DetachRolePolicy) || ($.eventName = DetachGroupPolicy) || ($.eventName = CreatePolicy) || ($.eventName = DeletePolicy) || ($.eventName = CreatePolicyVersion) || ($.eventName = DeletePolicyVersion) || ($.eventName = SetDefaultPolicyVersion)) }"

  metric_transformation {
    name          = "IAMPolicyChangeCount"
    namespace     = "Ticketing/Security"
    value         = "1"
    default_value = "0"
  }
}

resource "aws_cloudwatch_metric_alarm" "iam_policy_changes" {
  alarm_name          = "Ticketing-IAM-Policy-Changes-Alarm"
  alarm_description   = "IAM 정책 변경 감지"
  namespace           = "Ticketing/Security"
  metric_name         = "IAMPolicyChangeCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  alarm_actions = [aws_sns_topic.security_alerts.arn]
  ok_actions    = [aws_sns_topic.security_alerts.arn]
}

resource "aws_cloudwatch_log_metric_filter" "security_group_changes" {
  name           = "Ticketing-Security-Group-Changes"
  log_group_name = "aws-cloudtrail-logs-034220092639-020ec8c0"

  pattern = "{ ($.eventSource = ec2.amazonaws.com) && (($.eventName = AuthorizeSecurityGroupIngress) || ($.eventName = RevokeSecurityGroupIngress) || ($.eventName = AuthorizeSecurityGroupEgress) || ($.eventName = RevokeSecurityGroupEgress)) }"

  metric_transformation {
    name          = "SecurityGroupChangeCount"
    namespace     = "Ticketing/Security"
    value         = "1"
    default_value = "0"
  }
}

resource "aws_cloudwatch_metric_alarm" "security_group_changes" {
  alarm_name          = "Ticketing-Security-Group-Changes-Alarm"
  alarm_description   = "보안 그룹 인바운드 및 아웃바운드 규칙 변경 감지"
  namespace           = "Ticketing/Security"
  metric_name         = "SecurityGroupChangeCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  alarm_actions = [aws_sns_topic.security_alerts.arn]
  ok_actions    = [aws_sns_topic.security_alerts.arn]
}

resource "aws_cloudwatch_log_metric_filter" "cloudtrail_config_changes" {
  name           = "Ticketing-CloudTrail-Config-Changes"
  log_group_name = "aws-cloudtrail-logs-034220092639-020ec8c0"

  pattern = "{ ($.eventSource = \"cloudtrail.amazonaws.com\") && (($.eventName = \"StopLogging\") || ($.eventName = \"DeleteTrail\") || ($.eventName = \"UpdateTrail\") || ($.eventName = \"PutEventSelectors\") || ($.eventName = \"PutInsightSelectors\")) }"

  metric_transformation {
    name          = "CloudTrailConfigChangeCount"
    namespace     = "Ticketing/Security"
    value         = "1"
    default_value = "0"
    unit          = "None"
  }
}

resource "aws_cloudwatch_metric_alarm" "cloudtrail_config_changes" {
  alarm_name          = "Ticketing-CloudTrail-Config-Changes-Alarm"
  alarm_description   = "CloudTrail 로깅 및 설정 변경 감지"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "CloudTrailConfigChangeCount"
  namespace           = "Ticketing/Security"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  treat_missing_data  = "notBreaching"

  alarm_actions = [
    aws_sns_topic.security_alerts.arn
  ]

  ok_actions = [
    aws_sns_topic.security_alerts.arn
  ]
}

resource "aws_cloudwatch_dashboard" "security" {
  dashboard_name = "Ticketing-Security-Monitoring"
  dashboard_body = file("${path.module}/dashboard-body.json")
}