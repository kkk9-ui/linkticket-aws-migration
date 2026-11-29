locals {
  cis_cloudtrail_log_group = "aws-cloudtrail-logs-034220092639-020ec8c0"
  cis_metric_namespace     = "Ticketing/Security"
}

# 1. Unauthorized API calls
resource "aws_cloudwatch_log_metric_filter" "cis_unauthorized_api" {
  name           = "Ticketing-Unauthorized-API-Calls"
  log_group_name = local.cis_cloudtrail_log_group
  pattern        = "{ ($.errorCode = \"*UnauthorizedOperation*\") || ($.errorCode = \"*AccessDenied*\") }"

  metric_transformation {
    name          = "UnauthorizedAPICallCount"
    namespace     = local.cis_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_cloudwatch_metric_alarm" "cis_unauthorized_api" {
  alarm_name          = "Ticketing-Unauthorized-API-Calls-Alarm"
  alarm_description   = "Unauthorized API 호출 감지"
  namespace           = local.cis_metric_namespace
  metric_name         = "UnauthorizedAPICallCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security_alerts.arn]
  ok_actions          = [aws_sns_topic.security_alerts.arn]
}

# 2. Console login failures
resource "aws_cloudwatch_log_metric_filter" "cis_console_login_failure" {
  name           = "Ticketing-Console-Login-Failures"
  log_group_name = local.cis_cloudtrail_log_group
  pattern        = "{ ($.eventSource = \"signin.amazonaws.com\") && ($.eventName = \"ConsoleLogin\") && ($.responseElements.ConsoleLogin = \"Failure\") }"

  metric_transformation {
    name          = "ConsoleLoginFailureCount"
    namespace     = local.cis_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_cloudwatch_metric_alarm" "cis_console_login_failure" {
  alarm_name          = "Ticketing-Console-Login-Failures-Alarm"
  alarm_description   = "AWS Console 로그인 실패 감지"
  namespace           = local.cis_metric_namespace
  metric_name         = "ConsoleLoginFailureCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security_alerts.arn]
  ok_actions          = [aws_sns_topic.security_alerts.arn]
}

# 3. Console login without MFA
resource "aws_cloudwatch_log_metric_filter" "cis_console_no_mfa" {
  name           = "Ticketing-Console-Login-Without-MFA"
  log_group_name = local.cis_cloudtrail_log_group
  pattern        = "{ ($.eventSource = \"signin.amazonaws.com\") && ($.eventName = \"ConsoleLogin\") && ($.additionalEventData.MFAUsed = \"No\") }"

  metric_transformation {
    name          = "ConsoleLoginWithoutMFACount"
    namespace     = local.cis_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_cloudwatch_metric_alarm" "cis_console_no_mfa" {
  alarm_name          = "Ticketing-Console-Login-Without-MFA-Alarm"
  alarm_description   = "MFA 없이 Console 로그인 감지"
  namespace           = local.cis_metric_namespace
  metric_name         = "ConsoleLoginWithoutMFACount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security_alerts.arn]
  ok_actions          = [aws_sns_topic.security_alerts.arn]
}

# 4. Root account usage
resource "aws_cloudwatch_log_metric_filter" "cis_root_usage" {
  name           = "Ticketing-Root-Account-Usage"
  log_group_name = local.cis_cloudtrail_log_group
  pattern        = "{ $.userIdentity.type = Root }"

  metric_transformation {
    name          = "RootAccountUsageCount"
    namespace     = local.cis_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_cloudwatch_metric_alarm" "cis_root_usage" {
  alarm_name          = "Ticketing-Root-Account-Usage-Alarm"
  alarm_description   = "Root 계정 API 사용 감지"
  namespace           = local.cis_metric_namespace
  metric_name         = "RootAccountUsageCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security_alerts.arn]
  ok_actions          = [aws_sns_topic.security_alerts.arn]
}

# 5. KMS key disable or scheduled deletion
resource "aws_cloudwatch_log_metric_filter" "cis_kms_key_changes" {
  name           = "Ticketing-KMS-Key-Changes"
  log_group_name = local.cis_cloudtrail_log_group
  pattern        = "{ ($.eventSource = kms.amazonaws.com) && (($.eventName = DisableKey) || ($.eventName = EnableKey) || ($.eventName = ScheduleKeyDeletion) || ($.eventName = CancelKeyDeletion) || ($.eventName = PutKeyPolicy) || ($.eventName = EnableKeyRotation) || ($.eventName = DisableKeyRotation)) }"

  metric_transformation {
    name          = "KMSKeyChangeCount"
    namespace     = local.cis_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_cloudwatch_metric_alarm" "cis_kms_key_changes" {
  alarm_name          = "Ticketing-KMS-Key-Changes-Alarm"
  alarm_description   = "KMS 키 비활성화 또는 삭제 예약 감지"
  namespace           = local.cis_metric_namespace
  metric_name         = "KMSKeyChangeCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security_alerts.arn]
  ok_actions          = [aws_sns_topic.security_alerts.arn]
}

# 6. S3 bucket policy changes
resource "aws_cloudwatch_log_metric_filter" "cis_s3_bucket_policy" {
  name           = "Ticketing-S3-Bucket-Policy-Changes"
  log_group_name = local.cis_cloudtrail_log_group
  pattern        = "{ ($.eventSource = s3.amazonaws.com) && (($.eventName = PutBucketPolicy) || ($.eventName = DeleteBucketPolicy) || ($.eventName = DeleteBucket)) }"

  metric_transformation {
    name          = "S3BucketPolicyChangeCount"
    namespace     = local.cis_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_cloudwatch_metric_alarm" "cis_s3_bucket_policy" {
  alarm_name          = "Ticketing-S3-Bucket-Policy-Changes-Alarm"
  alarm_description   = "S3 버킷 정책 변경 감지"
  namespace           = local.cis_metric_namespace
  metric_name         = "S3BucketPolicyChangeCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security_alerts.arn]
  ok_actions          = [aws_sns_topic.security_alerts.arn]
}

# 7. Network ACL changes
resource "aws_cloudwatch_log_metric_filter" "cis_network_acl_changes" {
  name           = "Ticketing-Network-ACL-Changes"
  log_group_name = local.cis_cloudtrail_log_group
  pattern        = "{ ($.eventSource = \"ec2.amazonaws.com\") && (($.eventName = \"CreateNetworkAcl\") || ($.eventName = \"DeleteNetworkAcl\") || ($.eventName = \"CreateNetworkAclEntry\") || ($.eventName = \"DeleteNetworkAclEntry\") || ($.eventName = \"ReplaceNetworkAclEntry\") || ($.eventName = \"ReplaceNetworkAclAssociation\")) }"

  metric_transformation {
    name          = "NetworkACLChangeCount"
    namespace     = local.cis_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_cloudwatch_metric_alarm" "cis_network_acl_changes" {
  alarm_name          = "Ticketing-Network-ACL-Changes-Alarm"
  alarm_description   = "Network ACL 변경 감지"
  namespace           = local.cis_metric_namespace
  metric_name         = "NetworkACLChangeCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security_alerts.arn]
  ok_actions          = [aws_sns_topic.security_alerts.arn]
}

# 8. Internet, NAT and VPN gateway changes
resource "aws_cloudwatch_log_metric_filter" "cis_gateway_changes" {
  name           = "Ticketing-Network-Gateway-Changes"
  log_group_name = local.cis_cloudtrail_log_group
  pattern        = "{ ($.eventSource = ec2.amazonaws.com) && (($.eventName = CreateInternetGateway) || ($.eventName = AttachInternetGateway) || ($.eventName = DetachInternetGateway) || ($.eventName = DeleteInternetGateway) || ($.eventName = CreateNatGateway) || ($.eventName = DeleteNatGateway) || ($.eventName = CreateVpnGateway) || ($.eventName = AttachVpnGateway) || ($.eventName = DetachVpnGateway) || ($.eventName = DeleteVpnGateway) || ($.eventName = CreateVpnConnection) || ($.eventName = DeleteVpnConnection) || ($.eventName = ModifyVpnConnection) || ($.eventName = CreateCustomerGateway) || ($.eventName = DeleteCustomerGateway) || ($.eventName = ModifyVpnConnectionOptions)) }"

  metric_transformation {
    name          = "NetworkGatewayChangeCount"
    namespace     = local.cis_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_cloudwatch_metric_alarm" "cis_gateway_changes" {
  alarm_name          = "Ticketing-Network-Gateway-Changes-Alarm"
  alarm_description   = "Internet/NAT/VPN Gateway 변경 감지"
  namespace           = local.cis_metric_namespace
  metric_name         = "NetworkGatewayChangeCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security_alerts.arn]
  ok_actions          = [aws_sns_topic.security_alerts.arn]
}

# 9. Route table changes
resource "aws_cloudwatch_log_metric_filter" "cis_route_table_changes" {
  name           = "Ticketing-Route-Table-Changes"
  log_group_name = local.cis_cloudtrail_log_group
  pattern        = "{ ($.eventSource = \"ec2.amazonaws.com\") && (($.eventName = \"CreateRoute\") || ($.eventName = \"DeleteRoute\") || ($.eventName = \"ReplaceRoute\") || ($.eventName = \"CreateRouteTable\") || ($.eventName = \"DeleteRouteTable\") || ($.eventName = \"AssociateRouteTable\") || ($.eventName = \"DisassociateRouteTable\") || ($.eventName = \"ReplaceRouteTableAssociation\")) }"

  metric_transformation {
    name          = "RouteTableChangeCount"
    namespace     = local.cis_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_cloudwatch_metric_alarm" "cis_route_table_changes" {
  alarm_name          = "Ticketing-Route-Table-Changes-Alarm"
  alarm_description   = "Route Table 변경 감지"
  namespace           = local.cis_metric_namespace
  metric_name         = "RouteTableChangeCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security_alerts.arn]
  ok_actions          = [aws_sns_topic.security_alerts.arn]
}

# 10. VPC changes
resource "aws_cloudwatch_log_metric_filter" "cis_vpc_changes" {
  name           = "Ticketing-VPC-Changes"
  log_group_name = local.cis_cloudtrail_log_group
  pattern        = "{ ($.eventSource = \"ec2.amazonaws.com\") && (($.eventName = \"CreateVpc\") || ($.eventName = \"DeleteVpc\") || ($.eventName = \"ModifyVpcAttribute\") || ($.eventName = \"CreateVpcPeeringConnection\") || ($.eventName = \"AcceptVpcPeeringConnection\") || ($.eventName = \"DeleteVpcPeeringConnection\")) }"

  metric_transformation {
    name          = "VPCChangeCount"
    namespace     = local.cis_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_cloudwatch_metric_alarm" "cis_vpc_changes" {
  alarm_name          = "Ticketing-VPC-Changes-Alarm"
  alarm_description   = "VPC 및 VPC Peering 변경 감지"
  namespace           = local.cis_metric_namespace
  metric_name         = "VPCChangeCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security_alerts.arn]
  ok_actions          = [aws_sns_topic.security_alerts.arn]
}

# 11. RDS stop/delete actions
resource "aws_cloudwatch_log_metric_filter" "cis_rds_destructive_actions" {
  name           = "Ticketing-RDS-Stop-Delete-Actions"
  log_group_name = local.cis_cloudtrail_log_group
  pattern        = "{ ($.eventSource = rds.amazonaws.com) && (($.eventName = StopDBInstance) || ($.eventName = DeleteDBInstance) || ($.eventName = StopDBCluster) || ($.eventName = DeleteDBCluster) || ($.eventName = DeleteDBSnapshot) || ($.eventName = DeleteDBClusterSnapshot)) }"

  metric_transformation {
    name          = "RDSDestructiveActionCount"
    namespace     = local.cis_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_cloudwatch_metric_alarm" "cis_rds_destructive_actions" {
  alarm_name          = "Ticketing-RDS-Stop-Delete-Actions-Alarm"
  alarm_description   = "RDS 중지 또는 삭제 요청 감지"
  namespace           = local.cis_metric_namespace
  metric_name         = "RDSDestructiveActionCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security_alerts.arn]
  ok_actions          = [aws_sns_topic.security_alerts.arn]
}

# 12. EFS destructive actions
resource "aws_cloudwatch_log_metric_filter" "cis_efs_destructive_actions" {
  name           = "Ticketing-EFS-Delete-Actions"
  log_group_name = local.cis_cloudtrail_log_group
  pattern        = "{ ($.eventSource = \"elasticfilesystem.amazonaws.com\") && (($.eventName = \"DeleteFileSystem\") || ($.eventName = \"DeleteMountTarget\") || ($.eventName = \"DeleteAccessPoint\")) }"

  metric_transformation {
    name          = "EFSDeleteActionCount"
    namespace     = local.cis_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_cloudwatch_metric_alarm" "cis_efs_destructive_actions" {
  alarm_name          = "Ticketing-EFS-Delete-Actions-Alarm"
  alarm_description   = "EFS 삭제 요청 감지"
  namespace           = local.cis_metric_namespace
  metric_name         = "EFSDeleteActionCount"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security_alerts.arn]
  ok_actions          = [aws_sns_topic.security_alerts.arn]
}
