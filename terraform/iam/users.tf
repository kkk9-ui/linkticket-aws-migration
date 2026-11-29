# ==========================================
# IAM Users
# ==========================================
# Existing IAM users observed in the AWS Console:
# - linkticket-a
# - linkticket-b
# - linkticket-c
# - linkticket-d
# - linkticket-onprem-monitoring
#
# This file defines user resources only.
# User-to-group memberships belong in groups.tf; policy attachments should
# be managed separately to avoid duplicating existing permissions.
#
# IMPORTANT:
# - These IAM users are already imported into the existing Terraform state.
# - Do not put passwords, access keys, or MFA secrets in this file.
# - Keep any existing AWS path and tags aligned with the live users.
# - Run terraform plan and confirm there are no user changes before applying.

resource "aws_iam_user" "linkticket_a" {
  name = "linkticket-a"

  # Default IAM path is "/". Add tags here only after confirming the
  # exact existing AWS tags, so Terraform does not unintentionally change them.
}

resource "aws_iam_user" "linkticket_b" {
  name = "linkticket-b"

  # Default IAM path is "/". Add tags here only after confirming the
  # exact existing AWS tags, so Terraform does not unintentionally change them.
}

resource "aws_iam_user" "linkticket_c" {
  name = "linkticket-c"

  # Default IAM path is "/". Add tags here only after confirming the
  # exact existing AWS tags, so Terraform does not unintentionally change them.
}

resource "aws_iam_user" "linkticket_d" {
  name = "linkticket-d"

  # Default IAM path is "/". Add tags here only after confirming the
  # exact existing AWS tags, so Terraform does not unintentionally change them.
}

resource "aws_iam_user" "linkticket_onprem_monitoring" {
  name = "linkticket-onprem-monitoring"

  # Default IAM path is "/". Add tags here only after confirming the
  # exact existing AWS tags, so Terraform does not unintentionally change them.
}
