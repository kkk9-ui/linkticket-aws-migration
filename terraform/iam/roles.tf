# ==========================================
# IAM Roles
# ==========================================
#
# 기존 공용 EC2 역할(linkticket-ec2-role) 및 해당 역할 전용 정책 연결은
# WEB/WAS/Redis 전용 역할로 전환 완료되어 Terraform 구성에서 제거했습니다.
# CloudTrail 전용 역할과 WEB/WAS/Redis 전용 역할은 계속 관리합니다.

resource "aws_iam_role" "cloudtrail_cloudwatch_logs_role" {
  name = "CloudTrail_CloudWatchLogs_Role"

  assume_role_policy = <<-TRUST_POLICY
    {
      "Version": "2012-10-17",
      "Statement": [
        {
          "Effect": "Allow",
          "Principal": {
            "Service": "cloudtrail.amazonaws.com"
          },
          "Action": "sts:AssumeRole"
        }
      ]
    }
  TRUST_POLICY
}


resource "aws_iam_role_policy" "cloudtrail_cloudwatch_logs_write" {
  name = "CloudTrailCloudWatchLogsWritePolicy"
  role = aws_iam_role.cloudtrail_cloudwatch_logs_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:ap-northeast-2:034220092639:log-group:aws-cloudtrail-logs-034220092639-020ec8c0:log-stream:*"
      }
    ]
  })
}


# ==========================================
# Dedicated EC2 Roles - WEB / WAS / Redis
# ==========================================
#
# 신규 역할은 기존 공용 역할(linkticket-ec2-role)을 대체하기 위한 준비 단계입니다.
# 기존 EC2의 프로파일 연결이 모두 전환되고 동작 검증이 끝날 때까지
# 기존 공용 역할과 프로파일은 삭제하지 않습니다.
#
# WEB/WAS는 초기 운영에 필요한 CloudWatch Agent, SSM,
# CloudWatchListMetrics 권한을 유지합니다.
# WAS S3 백업 정책은 WAS 역할에만 연결합니다.
# Redis는 CloudWatch Agent와 SSM 관리 권한을 부여합니다.

locals {
  ec2_assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# WEB
resource "aws_iam_role" "linkticket_web_role" {
  name               = "linkticket-web-role"
  description        = "IAM role for LINKTICKET WEB EC2 instances"
  assume_role_policy = local.ec2_assume_role_policy
}

resource "aws_iam_role_policy_attachment" "web_cloudwatch_agent" {
  role       = aws_iam_role.linkticket_web_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_role_policy_attachment" "web_ssm" {
  role       = aws_iam_role.linkticket_web_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "web_cloudwatch_list_metrics" {
  name = "CloudWatchListMetrics"
  role = aws_iam_role.linkticket_web_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["cloudwatch:ListMetrics"]
        Resource = "*"
      }
    ]
  })
}

# WAS
resource "aws_iam_role" "linkticket_was_role" {
  name               = "linkticket-was-role"
  description        = "IAM role for LINKTICKET WAS EC2 instances"
  assume_role_policy = local.ec2_assume_role_policy
}

resource "aws_iam_role_policy_attachment" "was_cloudwatch_agent" {
  role       = aws_iam_role.linkticket_was_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_role_policy_attachment" "was_ssm" {
  role       = aws_iam_role.linkticket_was_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "was_cloudwatch_list_metrics" {
  name = "CloudWatchListMetrics"
  role = aws_iam_role.linkticket_was_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["cloudwatch:ListMetrics"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "was_s3_backup" {
  role       = aws_iam_role.linkticket_was_role.name
  policy_arn = aws_iam_policy.linkticket_was_s3_backup.arn
}

# Redis
resource "aws_iam_role" "linkticket_redis_role" {
  name               = "linkticket-redis-role"
  description        = "IAM role for LINKTICKET Redis EC2 instance"
  assume_role_policy = local.ec2_assume_role_policy
}

resource "aws_iam_role_policy_attachment" "redis_cloudwatch_agent" {
  role       = aws_iam_role.linkticket_redis_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_role_policy_attachment" "redis_ssm" {
  role       = aws_iam_role.linkticket_redis_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
