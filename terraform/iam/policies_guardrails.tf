# 공통 Guardrails: A·B·C·D 전체에 적용되는 리전·비용·인스턴스 제한 정책
# 담당자별 접속 허용 정책(EICE 등)은 이 파일에 포함하지 않습니다.

resource "aws_iam_policy" "deny_expensive_services" {
  name = "DenyExpensiveServices"

  policy = <<-POLICY_JSON
  {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "DenyHighCostServices",
            "Effect": "Deny",
            "Action": [
                "redshift:*",
                "sagemaker:*"
            ],
            "Resource": "*"
        }
    ]
}
  POLICY_JSON
}

resource "aws_iam_policy" "deny_outside_seoul" {
  name = "DenyOutsideSeoul"

  policy = <<-POLICY_JSON
  {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "DenyOutsideSeoul",
            "Effect": "Deny",
            "NotAction": [
                "iam:*",
                "cloudfront:*",
                "route53:*",
                "support:*",
                "organizations:*",
                "budgets:*",
                "ce:GetCostAndUsage",
                "s3:GetBucketRequestPayment"
            ],
            "Resource": "*",
            "Condition": {
                "StringNotEquals": {
                    "aws:RequestedRegion": "ap-northeast-2"
                }
            }
        }
    ]
}
  POLICY_JSON
}

resource "aws_iam_policy" "restrict_ec2_instance_types" {
  name = "RestrictEC2InstanceTypes"

  policy = <<-POLICY_JSON
  {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "DenyUnapprovedEC2InstanceTypes",
            "Effect": "Deny",
            "Action": "ec2:RunInstances",
            "Resource": "arn:aws:ec2:*:*:instance/*",
            "Condition": {
                "StringNotEquals": {
                    "ec2:InstanceType": [
                        "t3.micro",
                        "t3.small",
                        "t3.medium"
                    ]
                }
            }
        }
    ]
}
  POLICY_JSON
}
