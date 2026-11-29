# D 담당 최소권한 정책
# 전제:
# - AWS 계정: 034220092639
# - 리전: ap-northeast-2
# - D 전용 Terraform state: s3://linkticket-terraform-state/linkticket/security-monitoring/terraform.tfstate
# - 실제 WEB/WAS CloudWatch Log Group 경로: /ticketing/web/*, /ticketing/was/*
# - 실제 WEB/WAS EC2 태그: Project=LINKTICKET, Role=WEB 또는 WAS
# - CloudWatch Alarm / Dashboard, D 소유 CloudTrail Trail, SNS Topic은 linkticket-monitoring- 접두사 사용
#
# 주의:
# IAM은 Terraform state의 리소스 소유권을 판별하지 않습니다.
# D의 SSM 셸 접속은 WEB/WAS 인스턴스의 OS 설정을 변경할 수 있는 권한입니다.
# EC2 시작/중지/재부팅 API 권한은 B의 인프라 운영 범위이므로 D에게 부여하지 않습니다.

locals {
  d_account_id = "034220092639"
  d_region     = "ap-northeast-2"

  d_web_was_log_group_arns = [
    "arn:aws:logs:${local.d_region}:${local.d_account_id}:log-group:/ticketing/web/*:*",
    "arn:aws:logs:${local.d_region}:${local.d_account_id}:log-group:/ticketing/was/*:*"
  ]
  d_monitoring_alarm_arn     = "arn:aws:cloudwatch:${local.d_region}:${local.d_account_id}:alarm:linkticket-monitoring-*"
  d_monitoring_dashboard_arn = "arn:aws:cloudwatch::${local.d_account_id}:dashboard/linkticket-monitoring-*"
  d_monitoring_trail_arn     = "arn:aws:cloudtrail:${local.d_region}:${local.d_account_id}:trail/linkticket-monitoring-*"
  d_monitoring_topic_arn           = "arn:aws:sns:${local.d_region}:${local.d_account_id}:linkticket-monitoring-*"
  d_subin_security_alerts_topic_arn = "arn:aws:sns:${local.d_region}:${local.d_account_id}:Subin-Security-Alerts"
  d_web_was_instance_arn     = "arn:aws:ec2:${local.d_region}:${local.d_account_id}:instance/*"
}

# 1. CloudWatch: Metrics 조회, Alarm 관리, Dashboard 관리
resource "aws_iam_policy" "linkticket_d_cloudwatch" {
  name        = "LinkTicket-D-CloudWatch-Minimum"
  description = "D: monitoring metrics, alarms, and dashboards"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadMetricsAndAlarms"
        Effect = "Allow"
        Action = [
          "cloudwatch:ListMetrics",
          "cloudwatch:GetMetricData",
          "cloudwatch:GetMetricStatistics",
          "cloudwatch:DescribeAlarms",
          "cloudwatch:DescribeAlarmHistory",
          "cloudwatch:DescribeAlarmsForMetric"
        ]
        Resource = "*"
      },

      {
  Sid    = "AllowListTagsForKMSAlarm"
  Effect = "Allow"

  Action = [
    "cloudwatch:ListTagsForResource"
  ]

  Resource = "arn:aws:cloudwatch:ap-northeast-2:034220092639:alarm:Ticketing-KMS-Key-Changes-Alarm"
},

      {
  Sid    = "AllowListCloudWatchAlarmTags"
  Effect = "Allow"

  Action = [
    "cloudwatch:ListTagsForResource"
  ]

  Resource = [
    "arn:aws:cloudwatch:ap-northeast-2:034220092639:alarm:Ticketing-*",
    "arn:aws:cloudwatch:ap-northeast-2:034220092639:alarm:linkticket-prd-*"
  ]
},

      {
        Sid    = "ManageMonitoringAlarms"
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricAlarm",
          "cloudwatch:EnableAlarmActions",
          "cloudwatch:DisableAlarmActions",
          "cloudwatch:SetAlarmState",
          "cloudwatch:DeleteAlarms"
        ]
        Resource = local.d_monitoring_alarm_arn
      },
      {
        Sid      = "ManageMonitoringDashboards"
        Effect   = "Allow"
        Action   = ["cloudwatch:PutDashboard"]
        Resource = local.d_monitoring_dashboard_arn
      },
      {
        Sid      = "ReadMonitoringDashboards"
        Effect   = "Allow"
        Action   = ["cloudwatch:GetDashboard", "cloudwatch:ListDashboards"]
        Resource = "*"
      }
    ]
  })
}

# 2. CloudWatch Logs: 모니터링 로그 그룹 조회/생성/태그/보존기간 설정
# 로그 그룹/로그 스트림 삭제 및 로그 이벤트 직접 쓰기는 허용하지 않습니다.
resource "aws_iam_policy" "linkticket_d_cloudwatch_logs" {
  name        = "LinkTicket-D-CloudWatch-Logs-Minimum"
  description = "D: manage monitoring log groups and retention; read log events"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DescribeLogs"
        Effect = "Allow"
        Action = [
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams",
          "logs:DescribeMetricFilters",
          "logs:DescribeQueries",
          "logs:DescribeQueryDefinitions",
          "logs:ListTagsForResource"
        ]
        Resource = "*"
      },
      {
        Sid    = "ManageMonitoringLogGroups"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:PutRetentionPolicy",
          "logs:TagResource",
          "logs:UntagResource"
        ]
        Resource = local.d_web_was_log_group_arns
      },
      {
        Sid    = "ReadMonitoringLogEvents"
        Effect = "Allow"
        Action = [
          "logs:GetLogEvents",
          "logs:FilterLogEvents",
          "logs:StartQuery",
          "logs:GetQueryResults",
          "logs:StopQuery"
        ]
        Resource = local.d_web_was_log_group_arns
      }
    ]
  })
}

# 3. CloudTrail: 담당 Trail 설정/상태 관리
# Trail 삭제 및 CloudTrail 로그 버킷의 암호화 설정 변경은 허용하지 않습니다.
resource "aws_iam_policy" "linkticket_d_cloudtrail" {
  name        = "LinkTicket-D-CloudTrail-Minimum"
  description = "D: manage only monitoring CloudTrail trails; no trail deletion"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DescribeTrails"
        Effect = "Allow"
        Action = [
          "cloudtrail:DescribeTrails",
          "cloudtrail:GetTrail",
          "cloudtrail:GetTrailStatus",
          "cloudtrail:GetEventSelectors",
          "cloudtrail:ListTags"
        ]
        Resource = "*"
      },
      {
        Sid    = "ManageMonitoringTrails"
        Effect = "Allow"
        Action = [
          "cloudtrail:CreateTrail",
          "cloudtrail:UpdateTrail",
          "cloudtrail:StartLogging",
          "cloudtrail:PutEventSelectors",
          "cloudtrail:AddTags",
          "cloudtrail:RemoveTags"
        ]
        Resource = local.d_monitoring_trail_arn
      }
    ]
  })
}

# 4. SNS: 보안 알림 및 모니터링 Topic 전체 운영
# - 기존 Subin-Security-Alerts Topic 전체 관리
# - linkticket-monitoring-* Topic 전체 관리
# - 신규 모니터링 Topic은 지정된 프로젝트/용도 태그 조건으로 생성
# - 그 외 업무용 Topic은 관리하지 않음
resource "aws_iam_policy" "linkticket_d_sns" {
  name        = "LinkTicket-D-SNS-Minimum"
  # description은 기존 값을 유지해 IAM 정책 자체의 불필요한 교체를 방지합니다.
  description = "D: manage monitoring notification topics"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "FullManagementOfSecurityAndMonitoringTopics"
        Effect   = "Allow"
        NotAction = [
          "sns:CreateTopic",
          "sns:ListTopics"
        ]
        Resource = [
          local.d_monitoring_topic_arn,
          local.d_subin_security_alerts_topic_arn
        ]
      },
      {
        Sid      = "CreateMonitoringTopicsWithRequiredTags"
        Effect   = "Allow"
        Action   = ["sns:CreateTopic"]
        Resource = local.d_monitoring_topic_arn
        Condition = {
          StringEquals = {
            "aws:RequestTag/Project" = "LINKTICKET"
            "aws:RequestTag/Purpose" = "Monitoring"
          }
        }
      },
      {
        Sid      = "ListTopics"
        Effect   = "Allow"
        Action   = ["sns:ListTopics"]
        Resource = "*"
      }
    ]
  })
}

# 5. EC2: EC2 인벤토리 조회 (인스턴스 수명주기 제어는 B 담당)
resource "aws_iam_policy" "linkticket_d_ec2" {
  name        = "LinkTicket-D-EC2-Operations-Minimum"
  description = "D: read EC2 inventory; host maintenance is restricted through SSM"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DescribeEC2"
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeInstanceStatus",
          "ec2:DescribeTags",
          "ec2:DescribeVolumes",
          "ec2:DescribeNetworkInterfaces",
          "ec2:DescribeRegions"
        ]
        Resource = "*"
      }
    ]
  })
}

# 6. SSM: 실제 EC2 태그(Project=LINKTICKET, Role=WEB/WAS)를 기준으로 Session Manager 사용
resource "aws_iam_policy" "linkticket_d_ssm" {
  name        = "LinkTicket-D-SSM-Session-Manager-Minimum"
  description = "D: Session Manager shell access to WEB/WAS instances for monitoring maintenance"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "StartSessionOnWebWasInstances"
        Effect   = "Allow"
        Action   = ["ssm:StartSession"]
        Resource = local.d_web_was_instance_arn
        Condition = {
          StringEquals = {
            "ssm:resourceTag/Project" = "LINKTICKET"
            "ssm:resourceTag/Role"    = ["WEB", "WAS"]
          }
        }
      },
      {
        Sid      = "UseSessionManagerShellDocument"
        Effect   = "Allow"
        Action   = ["ssm:StartSession"]
        Resource = "arn:aws:ssm:${local.d_region}::document/SSM-SessionManagerRunShell"
      },
      {
        Sid    = "ManageOwnSessions"
        Effect = "Allow"
        Action = [
          "ssm:ResumeSession",
          "ssm:TerminateSession"
        ]
        Resource = "arn:aws:ssm:${local.d_region}:${local.d_account_id}:session/$${aws:username}-*"
      },
      {
        Sid      = "OpenOwnSessionDataChannel"
        Effect   = "Allow"
        Action   = ["ssmmessages:OpenDataChannel"]
        Resource = "arn:aws:ssm:${local.d_region}:${local.d_account_id}:session/$${aws:username}-*"
      },
      {
        Sid    = "ReadSessionAndManagedNodeStatus"
        Effect = "Allow"
        Action = [
          "ssm:DescribeSessions",
          "ssm:GetConnectionStatus",
          "ssm:DescribeInstanceInformation",
          "ssm:DescribeInstanceProperties"
        ]
        Resource = "*"
      }
    ]
  })
}

# 기존 온프레미스 모니터링 사용자 정책: 기존 리소스 주소/정책 본문 유지
resource "aws_iam_policy" "linkticket_onprem_monitoring_cloudwatch_readonly" {
  name = "LinkTicket-OnPrem-Monitoring-CloudWatch-ReadOnly"

  # Optional: copy the existing description here if it has one.
  # description = "..."

  policy = <<-POLICY_JSON
  {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "ReadCloudWatchMetrics",
            "Effect": "Allow",
            "Action": [
                "cloudwatch:ListMetrics",
                "cloudwatch:GetMetricData",
                "cloudwatch:GetMetricStatistics",
                "tag:GetResources"
            ],
            "Resource": "*"
        }
    ]
}
  POLICY_JSON
}

# 기존 D 전용 Terraform State 정책: 불필요한 교체를 피하기 위해 기존 선언 유지
resource "aws_iam_policy" "linkticket_terraformstate_monitoring" {
  name = "LinkTicket-TerraformState-Monitoring"

  # Optional: copy the existing description here if it has one.
  # description = "..."

  policy = <<-POLICY_JSON
  {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "ListMonitoringStatePrefix",
            "Effect": "Allow",
            "Action": "s3:ListBucket",
            "Resource": "arn:aws:s3:::linkticket-terraform-state",
            "Condition": {
                "StringLike": {
                    "s3:prefix": [
                        "linkticket/security-monitoring/*"
                    ]
                }
            }
        },
        {
            "Sid": "GetBucketLocation",
            "Effect": "Allow",
            "Action": "s3:GetBucketLocation",
            "Resource": "arn:aws:s3:::linkticket-terraform-state"
        },
        {
            "Sid": "ManageMonitoringState",
            "Effect": "Allow",
            "Action": [
                "s3:GetObject",
                "s3:PutObject"
            ],
            "Resource": "arn:aws:s3:::linkticket-terraform-state/linkticket/security-monitoring/terraform.tfstate"
        },
        {
            "Sid": "ManageMonitoringLock",
            "Effect": "Allow",
            "Action": [
                "s3:GetObject",
                "s3:PutObject",
                "s3:DeleteObject"
            ],
            "Resource": "arn:aws:s3:::linkticket-terraform-state/linkticket/security-monitoring/terraform.tfstate.tflock"
        }
    ]
}
  POLICY_JSON
}
