# ============================================================
# Dedicated Terraform deployment role for the centralized IAM stack
# Bootstrap this resource with an existing administrator identity.
# Daily user linkticket-a remains on its normal least-privilege policies.
# ============================================================

locals {
  iam_deployment_role_name = "LinkTicket-IAM-Deployment-Role"
  iam_deployment_role_arn  = "arn:aws:iam::034220092639:role/${local.iam_deployment_role_name}"
  iam_deployment_user_arn  = "arn:aws:iam::034220092639:user/linkticket-a"
}

# The role can be assumed only by linkticket-a.
# The caller also receives a separate sts:AssumeRole allow below.
resource "aws_iam_role" "linkticket_iam_deployment" {
  name                 = local.iam_deployment_role_name
  description          = "Dedicated execution role for Terraform-managed centralized LINKTICKET IAM resources"
  max_session_duration = 3600

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "AllowOnlyLinkTicketA"
      Effect = "Allow"
      Principal = {
        AWS = "arn:aws:iam::034220092639:root"
      }
      Action = "sts:AssumeRole"
      Condition = {
        ArnEquals = {
          "aws:PrincipalArn" = local.iam_deployment_user_arn
        }
      }
    }]
  })
}

# This policy is intentionally attached only to the dedicated deployment role.
# It is broader than a daily user policy because this role reconciles the full
# centralized IAM Terraform directory. Resource scopes exclude this role itself.
resource "aws_iam_policy" "linkticket_iam_deployment" {
  name        = "LinkTicket-IAM-Deployment-Execution"
  description = "Scoped execution permissions for the centralized LINKTICKET IAM Terraform stack"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "IAMReadAndInventory"
        Effect = "Allow"
        Action = [
          "iam:GetAccountSummary",
          "iam:GetAccountPasswordPolicy",
          "iam:GenerateCredentialReport",
          "iam:GetCredentialReport",
          "iam:ListUsers",
          "iam:ListGroups",
          "iam:ListPolicies",
          "iam:ListRoles",
          "iam:ListInstanceProfiles",
          "iam:ListAccessKeys",
          "iam:GetAccessKeyLastUsed",
          "iam:ListMFADevices",
          "iam:ListPolicyVersions",
          "iam:ListEntitiesForPolicy",
          "iam:ListAttachedUserPolicies",
          "iam:ListUserPolicies",
          "iam:ListAttachedGroupPolicies",
          "iam:ListGroupPolicies",
          "iam:ListAttachedRolePolicies",
          "iam:ListRolePolicies",
          "iam:ListGroupsForUser"
        ]
        Resource = "*"
      },
      {
        Sid    = "ManageProjectUsersAndGroups"
        Effect = "Allow"
        Action = [
          "iam:GetUser", "iam:CreateUser", "iam:UpdateUser", "iam:DeleteUser",
          "iam:TagUser", "iam:UntagUser", "iam:CreateAccessKey", "iam:DeleteAccessKey",
          "iam:UpdateAccessKey", "iam:CreateLoginProfile", "iam:UpdateLoginProfile",
          "iam:DeleteLoginProfile", "iam:GetLoginProfile",
          "iam:GetGroup", "iam:CreateGroup", "iam:DeleteGroup",
          "iam:AddUserToGroup", "iam:RemoveUserFromGroup",
          "iam:GetGroupPolicy", "iam:PutGroupPolicy", "iam:DeleteGroupPolicy",
          "iam:AttachGroupPolicy", "iam:DetachGroupPolicy"
        ]
        Resource = [
          "arn:aws:iam::034220092639:user/linkticket-*",
          "arn:aws:iam::034220092639:group/LinkTicket-*"
        ]
      },
      {
        Sid    = "ManageProjectPolicies"
        Effect = "Allow"
        Action = [
          "iam:GetPolicy", "iam:GetPolicyVersion", "iam:CreatePolicy",
          "iam:CreatePolicyVersion", "iam:SetDefaultPolicyVersion",
          "iam:DeletePolicyVersion", "iam:DeletePolicy",
          "iam:TagPolicy", "iam:UntagPolicy"
        ]
        Resource = [
          "arn:aws:iam::034220092639:policy/LinkTicket-*",
          "arn:aws:iam::034220092639:policy/DenyExpensiveServices",
          "arn:aws:iam::034220092639:policy/DenyOutsideSeoul",
          "arn:aws:iam::034220092639:policy/RestrictEC2InstanceTypes",
          "arn:aws:iam::034220092639:policy/linkticket-B-PassRole"
        ]
      },
      {
        Sid    = "ManageProjectRolesAndProfiles"
        Effect = "Allow"
        Action = [
          "iam:GetRole", "iam:CreateRole", "iam:UpdateRole", "iam:UpdateAssumeRolePolicy",
          "iam:DeleteRole", "iam:TagRole", "iam:UntagRole",
          "iam:AttachRolePolicy", "iam:DetachRolePolicy",
          "iam:PutRolePolicy", "iam:GetRolePolicy", "iam:DeleteRolePolicy",
          "iam:GetInstanceProfile", "iam:CreateInstanceProfile",
          "iam:DeleteInstanceProfile", "iam:AddRoleToInstanceProfile",
          "iam:RemoveRoleFromInstanceProfile", "iam:TagInstanceProfile",
          "iam:UntagInstanceProfile"
        ]
        Resource = [
          "arn:aws:iam::034220092639:role/linkticket-*",
          "arn:aws:iam::034220092639:role/CloudTrail_CloudWatchLogs_Role",
          "arn:aws:iam::034220092639:instance-profile/linkticket-*"
        ]
      },
      {
        Sid    = "ReadPolicyAndRoleDetails"
        Effect = "Allow"
        Action = [
          "iam:GetPolicy", "iam:GetPolicyVersion", "iam:GetRole",
          "iam:GetRolePolicy", "iam:GetInstanceProfile",
          "iam:ListInstanceProfilesForRole"
        ]
        Resource = [
          "arn:aws:iam::034220092639:policy/LinkTicket-*",
          "arn:aws:iam::034220092639:policy/DenyExpensiveServices",
          "arn:aws:iam::034220092639:policy/DenyOutsideSeoul",
          "arn:aws:iam::034220092639:policy/RestrictEC2InstanceTypes",
          "arn:aws:iam::034220092639:policy/linkticket-B-PassRole",
          "arn:aws:iam::034220092639:role/linkticket-*",
          "arn:aws:iam::034220092639:role/CloudTrail_CloudWatchLogs_Role",
          "arn:aws:iam::034220092639:role/LinkTicket-IAM-Deployment-Role",
          "arn:aws:iam::034220092639:instance-profile/linkticket-*"
        ]
      },
      # Prevent the deployment role from editing the policies that grant
      # A access to this role or grant this role its own execution permissions.
      # These exclusions prevent self-escalation through policy version changes.
      {
        Sid    = "DenySelfPrivilegePolicyChanges"
        Effect = "Deny"
        Action = [
          "iam:CreatePolicyVersion",
          "iam:SetDefaultPolicyVersion",
          "iam:DeletePolicyVersion",
          "iam:DeletePolicy",
          "iam:TagPolicy",
          "iam:UntagPolicy"
        ]
        Resource = [
          "arn:aws:iam::034220092639:policy/LinkTicket-IAM-Deployment-Execution",
          "arn:aws:iam::034220092639:policy/LinkTicket-A-Assume-IAM-Deployment-Role"
        ]
      },
      # Prevent this deployment role from changing or deleting its own role,
      # trust relationship, attached policies, inline policies, or boundary.
      {
        Sid    = "DenySelfRolePrivilegeChanges"
        Effect = "Deny"
        Action = [
          "iam:UpdateRole",
          "iam:UpdateAssumeRolePolicy",
          "iam:DeleteRole",
          "iam:AttachRolePolicy",
          "iam:DetachRolePolicy",
          "iam:PutRolePolicy",
          "iam:DeleteRolePolicy",
          "iam:PutRolePermissionsBoundary",
          "iam:DeleteRolePermissionsBoundary",
          "iam:TagRole",
          "iam:UntagRole"
        ]
        Resource = local.iam_deployment_role_arn
      },
      {
        Sid    = "ManageTerraformStateBucketPolicy"
        Effect = "Allow"
        Action = [
          "s3:GetBucketPolicy", "s3:PutBucketPolicy", "s3:DeleteBucketPolicy",
          "s3:GetBucketLocation", "s3:ListBucket"
        ]
        Resource = "arn:aws:s3:::linkticket-terraform-state"
      },
      {
        Sid    = "ManageOnlyIAMTerraformStateObjects"
        Effect = "Allow"
        Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource = [
          "arn:aws:s3:::linkticket-terraform-state/linkticket/iam/terraform.tfstate",
          "arn:aws:s3:::linkticket-terraform-state/linkticket/iam/terraform.tfstate.tflock"
        ]
      },
      {
        Sid    = "PassOnlyProjectEC2RolesToEC2"
        Effect = "Allow"
        Action = "iam:PassRole"
        Resource = [
          "arn:aws:iam::034220092639:role/linkticket-web-role",
          "arn:aws:iam::034220092639:role/linkticket-was-role",
          "arn:aws:iam::034220092639:role/linkticket-redis-role"
        ]
        Condition = {
          StringEquals = {
            "iam:PassedToService" = "ec2.amazonaws.com"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "linkticket_iam_deployment" {
  role       = aws_iam_role.linkticket_iam_deployment.name
  policy_arn = aws_iam_policy.linkticket_iam_deployment.arn
}

# Allow the daily A identity to assume only the dedicated IAM deployment role.
resource "aws_iam_policy" "linkticket_a_assume_iam_deployment" {
  name        = "LinkTicket-A-Assume-IAM-Deployment-Role"
  description = "Allows linkticket-a to assume the dedicated IAM Terraform deployment role"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "sts:AssumeRole"
      Resource = local.iam_deployment_role_arn
    }]
  })
}

resource "aws_iam_group_policy_attachment" "linkticket_a_assume_iam_deployment" {
  group      = "LinkTicket-Network-IAM"
  policy_arn = aws_iam_policy.linkticket_a_assume_iam_deployment.arn
}
