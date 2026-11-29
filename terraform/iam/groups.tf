# ==========================================
# IAM Groups and Group Memberships
# ==========================================
# Existing groups and memberships observed in the AWS Console.
# This file contains group resources and user-to-group memberships only.
# Group policy attachments should be handled separately in attachments.tf.
#
# IMPORTANT:
# - These groups already exist in AWS. Import them into the intended
#   Terraform state before applying any changes.
# - Import existing memberships as well, or carefully review the plan
#   so Terraform does not remove memberships that are not declared here.
# - Confirm the current AWS Console membership list before applying.

# Import examples (after configuring the correct Terraform state):
# terraform import aws_iam_group.linkticket_data "LinkTicket-Data"
# terraform import aws_iam_group.linkticket_guardrails "LinkTicket-Guardrails"
# terraform import aws_iam_group.linkticket_monitoring "LinkTicket-Monitoring"
# terraform import aws_iam_group.linkticket_web "LinkTicket-Web"

# Group membership resources below define the complete membership set
# for each listed group. Add any other existing members before applying.

resource "aws_iam_group" "linkticket_data" {
  name = "LinkTicket-Data"
}

resource "aws_iam_group" "linkticket_guardrails" {
  name = "LinkTicket-Guardrails"
}

resource "aws_iam_group" "linkticket_monitoring" {
  name = "LinkTicket-Monitoring"
}

resource "aws_iam_group" "linkticket_web" {
  name = "LinkTicket-Web"
}

# A 담당자: Network & IAM 관리 그룹
resource "aws_iam_group" "linkticket_network_iam" {
  name = "LinkTicket-Network-IAM"
}

resource "aws_iam_user_group_membership" "linkticket_a" {
  user = "linkticket-a"
  groups = [
    "LinkTicket-Guardrails",
    "LinkTicket-Network-IAM"
  ]
}

resource "aws_iam_user_group_membership" "linkticket_b" {
  user = "linkticket-b"
  groups = [
    "LinkTicket-Guardrails",
    "LinkTicket-Web"
  ]
}

resource "aws_iam_user_group_membership" "linkticket_c" {
  user = "linkticket-c"
  groups = [
    "LinkTicket-Data",
    "LinkTicket-Guardrails"
  ]
}

resource "aws_iam_user_group_membership" "linkticket_d" {
  user = "linkticket-d"
  groups = [
    "LinkTicket-Guardrails",
    "LinkTicket-Monitoring"
  ]
}
# IMPORTANT: Do not run terraform apply yet.
# Import the existing groups and reconcile existing memberships first.
# Run terraform plan and review any proposed additions/removals before applying.
