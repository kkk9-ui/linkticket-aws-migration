# ============================================================
# IAM Policy Attachments
# ============================================================
# Reconstructed from the AWS Console screenshots provided.
# AWS-managed policies are referenced by ARN.
# Customer-managed policies reference resources declared in the relevant policy .tf files (including policies_d.tf).
#
# IMPORTANT:
# - The user Permissions tab can show policies inherited through groups.
#   Only policies that appear to be directly attached to a user are listed
#   under aws_iam_user_policy_attachment below; group-derived policies are
#   attached to the groups below to avoid duplicating those assignments.
# - These identities and policies already exist in AWS. Import existing
#   attachments into the intended Terraform state before applying.
# - Verify the plan carefully. Do not run apply until imports and policy JSON
#   placeholders in policies.tf are complete.
# - Inline policies are NOT managed-policy attachments; see TODO section at
#   the bottom of this file.

# ------------------------------
# Direct user policy attachments
# ------------------------------

resource "aws_iam_user_policy_attachment" "linkticket_a_iam_change_password" {
  user       = "linkticket-a"
  policy_arn = "arn:aws:iam::aws:policy/IAMUserChangePassword"
}

resource "aws_iam_user_policy_attachment" "linkticket_b_iam_change_password" {
  user       = "linkticket-b"
  policy_arn = "arn:aws:iam::aws:policy/IAMUserChangePassword"
}

resource "aws_iam_user_policy_attachment" "linkticket_c_iam_change_password" {
  user       = "linkticket-c"
  policy_arn = "arn:aws:iam::aws:policy/IAMUserChangePassword"
}

resource "aws_iam_user_policy_attachment" "linkticket_d_iam_change_password" {
  user       = "linkticket-d"
  policy_arn = "arn:aws:iam::aws:policy/IAMUserChangePassword"
}

resource "aws_iam_user_policy_attachment" "onprem_deny_outside_seoul" {
  user       = "linkticket-onprem-monitoring"
  policy_arn = aws_iam_policy.deny_outside_seoul.arn
}

resource "aws_iam_user_policy_attachment" "onprem_cloudwatch_readonly" {
  user       = "linkticket-onprem-monitoring"
  policy_arn = aws_iam_policy.linkticket_onprem_monitoring_cloudwatch_readonly.arn
}









# ------------------------------
# Group policy attachments
# ------------------------------

resource "aws_iam_group_policy_attachment" "linkticket_data_efs_full_access" {
  group      = aws_iam_group.linkticket_data.name
  policy_arn = aws_iam_policy.linkticket_c_efs_minimum_access.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_data_rds_minimum_access" {
  group      = aws_iam_group.linkticket_data.name
  policy_arn = aws_iam_policy.linkticket_c_rds_minimum_access.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_data_s3_minimum_access" {
  group      = aws_iam_group.linkticket_data.name
  policy_arn = aws_iam_policy.linkticket_c_s3_minimum_access.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_data_backup_full_access" {
  group      = aws_iam_group.linkticket_data.name
  policy_arn = aws_iam_policy.linkticket_c_backup_readonly.arn
}



resource "aws_iam_group_policy_attachment" "linkticket_data_kms_additional_operations" {
  group      = aws_iam_group.linkticket_data.name
  policy_arn = aws_iam_policy.linkticket_kms_additional_operations.arn
}



resource "aws_iam_group_policy_attachment" "linkticket_data_secrets_manager_read_write" {
  group      = aws_iam_group.linkticket_data.name
  policy_arn = aws_iam_policy.linkticket_c_secrets_manager_read.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_guardrails_deny_expensive_services" {
  group      = aws_iam_group.linkticket_guardrails.name
  policy_arn = aws_iam_policy.deny_expensive_services.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_guardrails_deny_outside_seoul" {
  group      = aws_iam_group.linkticket_guardrails.name
  policy_arn = aws_iam_policy.deny_outside_seoul.arn
}

# 기존 Guardrails 연결 주소를 B 전용 Web 그룹 연결 주소로 이전합니다.
# moved 블록으로 Terraform 상태 주소를 보존하면서 실제 그룹 연결을 변경합니다.
moved {
  from = aws_iam_group_policy_attachment.linkticket_guardrails_eice_ssh_access
  to   = aws_iam_group_policy_attachment.linkticket_web_eice_ssh_access
}

resource "aws_iam_group_policy_attachment" "linkticket_web_eice_ssh_access" {
  group      = aws_iam_group.linkticket_web.name
  policy_arn = aws_iam_policy.linkticket_eice_ssh_access.arn

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_iam_group_policy_attachment" "linkticket_guardrails_restrict_ec2_instance_types" {
  group      = aws_iam_group.linkticket_guardrails.name
  policy_arn = aws_iam_policy.restrict_ec2_instance_types.arn
}

# D 전용 최소권한 정책 연결
# 기존 Terraform 리소스 주소를 moved 블록으로 새 이름에 이전합니다.
# 실제 AWS 정책 연결은 변경하지 않고 Terraform 상태 주소만 정리합니다.

moved {
  from = aws_iam_group_policy_attachment.linkticket_monitoring_sns_full_access
  to   = aws_iam_group_policy_attachment.linkticket_monitoring_sns_minimum
}

moved {
  from = aws_iam_group_policy_attachment.linkticket_monitoring_cloudtrail_full_access
  to   = aws_iam_group_policy_attachment.linkticket_monitoring_cloudtrail_minimum
}

moved {
  from = aws_iam_group_policy_attachment.linkticket_monitoring_cloudwatch_full_access
  to   = aws_iam_group_policy_attachment.linkticket_monitoring_cloudwatch_minimum
}

resource "aws_iam_group_policy_attachment" "linkticket_monitoring_sns_minimum" {
  group      = aws_iam_group.linkticket_monitoring.name
  policy_arn = aws_iam_policy.linkticket_d_sns.arn

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_iam_group_policy_attachment" "linkticket_monitoring_cloudtrail_minimum" {
  group      = aws_iam_group.linkticket_monitoring.name
  policy_arn = aws_iam_policy.linkticket_d_cloudtrail.arn

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_iam_group_policy_attachment" "linkticket_monitoring_cloudwatch_minimum" {
  group      = aws_iam_group.linkticket_monitoring.name
  policy_arn = aws_iam_policy.linkticket_d_cloudwatch.arn

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_iam_group_policy_attachment" "linkticket_monitoring_cloudwatch_logs_minimum" {
  group      = aws_iam_group.linkticket_monitoring.name
  policy_arn = aws_iam_policy.linkticket_d_cloudwatch_logs.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_monitoring_ec2_minimum" {
  group      = aws_iam_group.linkticket_monitoring.name
  policy_arn = aws_iam_policy.linkticket_d_ec2.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_monitoring_ssm_minimum" {
  group      = aws_iam_group.linkticket_monitoring.name
  policy_arn = aws_iam_policy.linkticket_d_ssm.arn
}

# 기존 D 전용 Terraform State 및 KMS 조회 권한은 유지합니다.
resource "aws_iam_group_policy_attachment" "linkticket_monitoring_terraformstate_monitoring" {
  group      = aws_iam_group.linkticket_monitoring.name
  policy_arn = aws_iam_policy.linkticket_terraformstate_monitoring.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_monitoring_kms_key_lookup" {
  group      = aws_iam_group.linkticket_monitoring.name
  policy_arn = aws_iam_policy.linkticket_kms_key_lookup.arn
}

# B 담당 정책 연결 리소스 주소 정리
# 기존 Terraform state 주소를 새 이름으로 이전하며 AWS 정책 연결은 변경하지 않습니다.
moved {
  from = aws_iam_group_policy_attachment.linkticket_web_ec2_full_access
  to   = aws_iam_group_policy_attachment.linkticket_web_ec2_maintenance
}

moved {
  from = aws_iam_group_policy_attachment.linkticket_web_autoscaling_full_access
  to   = aws_iam_group_policy_attachment.linkticket_web_autoscaling_maintenance
}

moved {
  from = aws_iam_group_policy_attachment.linkticket_web_elb_full_access
  to   = aws_iam_group_policy_attachment.linkticket_web_elb_maintenance
}

resource "aws_iam_group_policy_attachment" "linkticket_web_ec2_maintenance" {
  group      = aws_iam_group.linkticket_web.name
  policy_arn = aws_iam_policy.linkticket_b_ec2_maintenance.arn

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_iam_group_policy_attachment" "linkticket_web_autoscaling_maintenance" {
  group      = aws_iam_group.linkticket_web.name
  policy_arn = aws_iam_policy.linkticket_b_autoscaling_maintenance.arn

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_iam_group_policy_attachment" "linkticket_web_elb_maintenance" {
  group      = aws_iam_group.linkticket_web.name
  policy_arn = aws_iam_policy.linkticket_b_elb_maintenance.arn

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_iam_group_policy_attachment" "linkticket_web_b_pass_role" {
  group      = aws_iam_group.linkticket_web.name
  policy_arn = aws_iam_policy.linkticket_b_pass_role.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_web_eice_instance_scope_deny" {
  group      = aws_iam_group.linkticket_web.name
  policy_arn = aws_iam_policy.linkticket_b_eice_ssh_scope.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_web_rds_describe_access" {
  group      = aws_iam_group.linkticket_web.name
  policy_arn = aws_iam_policy.linkticket_rds_describe_access.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_web_ssm_session_access" {
  group      = aws_iam_group.linkticket_web.name
  policy_arn = aws_iam_policy.linkticket_ssm_session_access.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_web_terraformstate_compute" {
  group      = aws_iam_group.linkticket_web.name
  policy_arn = aws_iam_policy.linkticket_terraformstate_compute.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_web_efs_mount_target_readonly" {
  group      = aws_iam_group.linkticket_web.name
  policy_arn = aws_iam_policy.linkticket_b_efs_mount_target_readonly.arn
}

# A 전용 네트워크 관리 정책 연결
resource "aws_iam_group_policy_attachment" "linkticket_network_iam_network_management" {
  group      = aws_iam_group.linkticket_network_iam.name
  policy_arn = aws_iam_policy.linkticket_a_network_management.arn
}

# A 전용 IAM 관리 정책 연결
resource "aws_iam_group_policy_attachment" "linkticket_network_iam_iam_management" {
  group      = aws_iam_group.linkticket_network_iam.name
  policy_arn = aws_iam_policy.linkticket_a_iam_management.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_a_terraformstate_iam" {
  group      = aws_iam_group.linkticket_network_iam.name
  policy_arn = aws_iam_policy.linkticket_terraformstate_iam.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_a_terraformstate_network" {
  group      = aws_iam_group.linkticket_network_iam.name
  policy_arn = aws_iam_policy.linkticket_terraformstate_network.arn
}

resource "aws_iam_group_policy_attachment" "linkticket_c_terraformstate_database" {
  group      = aws_iam_group.linkticket_data.name
  policy_arn = aws_iam_policy.linkticket_terraformstate_database.arn
}

