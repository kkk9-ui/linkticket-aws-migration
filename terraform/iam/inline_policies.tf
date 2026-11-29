# Existing inline policies attached to IAM groups.
# B의 EICE Service Linked Role 생성 권한은 역할이 이미 생성되어 있어 운영 단계에서 제거합니다.
# Monitoring 그룹의 기존 EC2 조회 인라인 정책은 그대로 유지합니다.

resource "aws_iam_group_policy" "linkticket_ec2_read_only" {
  name  = "LinkTicket-EC2-ReadOnly"
  group = "LinkTicket-Monitoring"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeRegions"
        ]
        Resource = "*"
      }
    ]
  })
}
