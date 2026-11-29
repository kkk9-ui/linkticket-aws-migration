# ==========================================
# EC2 Instance Profiles
# ==========================================
#
# WEB/WAS/Redis 전용 Instance Profile 3개.
# 기존 공용 Instance Profile은 EC2 5대 전환 완료에 따라 Terraform 구성에서 제거했습니다.

resource "aws_iam_instance_profile" "linkticket_web" {
  name = "linkticket-web-instance-profile"
  role = aws_iam_role.linkticket_web_role.name

  tags = {
    ManagedBy = "Terraform"
    Owner     = "Network-IAM"
    Project   = "LINKTICKET"
  }
}

resource "aws_iam_instance_profile" "linkticket_was" {
  name = "linkticket-was-instance-profile"
  role = aws_iam_role.linkticket_was_role.name

  tags = {
    ManagedBy = "Terraform"
    Owner     = "Network-IAM"
    Project   = "LINKTICKET"
  }
}

resource "aws_iam_instance_profile" "linkticket_redis_new" {
  name = "linkticket-redis-new-instance-profile"
  role = aws_iam_role.linkticket_redis_role.name

  tags = {
    ManagedBy = "Terraform"
    Owner     = "Network-IAM"
    Project   = "LINKTICKET"
  }
}
