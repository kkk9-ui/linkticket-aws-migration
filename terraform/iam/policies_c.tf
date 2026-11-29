# C 담당 정책: 데이터베이스, 스토리지, KMS 및 관련 접근
# 파일 분리는 가독성 목적이며, IAM 권한/정책 연결 자체를 변경하지 않습니다.

resource "aws_iam_policy" "linkticket_kms_additional_operations" {
  name        = "LinkTicket-KMS-AdditionalOperations"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CreateOnlyTaggedLinkTicketKeys"
        Effect = "Allow"
        Action = ["kms:CreateKey"]
        Resource = "*"
        Condition = {
          StringLike = {
            "aws:RequestTag/Name" = "linkticket-*"
          }
          StringEquals = {
            "aws:RequestTag/Project"   = "linkticket"
            "aws:RequestTag/ManagedBy" = "Terraform"
            "aws:RequestTag/Owner"     = "Compute"
          }
          "ForAllValues:StringEquals" = {
            "aws:TagKeys" = ["Name", "Project", "ManagedBy", "Owner"]
          }
        }
      },
      {
        Sid    = "DescribeAndInspectLinkTicketKeys"
        Effect = "Allow"
        Action = [
          "kms:DescribeKey",
          "kms:GetKeyRotationStatus",
          "kms:ListResourceTags"
        ]
        Resource = [
          "arn:aws:kms:ap-northeast-2:034220092639:key/0eadebf5-d5e5-42a8-a21b-3b033b17ef19",
          "arn:aws:kms:ap-northeast-2:034220092639:key/38314d4e-b4b4-49cc-ac99-1739dbdf2a13",
          "arn:aws:kms:ap-northeast-2:034220092639:key/4ba8b7d9-6923-40a5-ba6f-d86e2a92cca3",
          "arn:aws:kms:ap-northeast-2:034220092639:key/a2ab47ff-f9a8-4d51-b4b7-1add05c08732"
        ]
      },
      {
        Sid    = "ManageLinkTicketKeyConfiguration"
        Effect = "Allow"
        Action = [
          "kms:EnableKeyRotation",
          "kms:DisableKeyRotation",
          "kms:UpdateKeyDescription",
          "kms:TagResource",
          "kms:UntagResource"
        ]
        Resource = [
          "arn:aws:kms:ap-northeast-2:034220092639:key/0eadebf5-d5e5-42a8-a21b-3b033b17ef19",
          "arn:aws:kms:ap-northeast-2:034220092639:key/38314d4e-b4b4-49cc-ac99-1739dbdf2a13",
          "arn:aws:kms:ap-northeast-2:034220092639:key/4ba8b7d9-6923-40a5-ba6f-d86e2a92cca3",
          "arn:aws:kms:ap-northeast-2:034220092639:key/a2ab47ff-f9a8-4d51-b4b7-1add05c08732"
        ]
      },
      {
        Sid    = "ReadAndUpdatePoliciesForCustomerPolicyKeys"
        Effect = "Allow"
        Action = ["kms:GetKeyPolicy", "kms:PutKeyPolicy"]
        Resource = [
          "arn:aws:kms:ap-northeast-2:034220092639:key/0eadebf5-d5e5-42a8-a21b-3b033b17ef19",
          "arn:aws:kms:ap-northeast-2:034220092639:key/38314d4e-b4b4-49cc-ac99-1739dbdf2a13",
          "arn:aws:kms:ap-northeast-2:034220092639:key/4ba8b7d9-6923-40a5-ba6f-d86e2a92cca3",
          "arn:aws:kms:ap-northeast-2:034220092639:key/a2ab47ff-f9a8-4d51-b4b7-1add05c08732"
        ]
      },
      {
        Sid    = "ListKMSKeysAndAliases"
        Effect = "Allow"
        Action = ["kms:ListKeys", "kms:ListAliases"]
        Resource = "*"
      },
      {
        Sid    = "CreateAndManageLinkTicketAliases"
        Effect = "Allow"
        Action = ["kms:CreateAlias", "kms:UpdateAlias", "kms:DeleteAlias"]
        Resource = [
          "arn:aws:kms:ap-northeast-2:034220092639:key/0eadebf5-d5e5-42a8-a21b-3b033b17ef19",
          "arn:aws:kms:ap-northeast-2:034220092639:key/38314d4e-b4b4-49cc-ac99-1739dbdf2a13",
          "arn:aws:kms:ap-northeast-2:034220092639:key/4ba8b7d9-6923-40a5-ba6f-d86e2a92cca3",
          "arn:aws:kms:ap-northeast-2:034220092639:key/a2ab47ff-f9a8-4d51-b4b7-1add05c08732",
          "arn:aws:kms:ap-northeast-2:034220092639:alias/linkticket-*"
        ]
      },
      {
        Sid    = "CreateGrantsForLinkTicketRDSAndEFS"
        Effect = "Allow"
        Action = ["kms:CreateGrant"]
        Resource = [
          "arn:aws:kms:ap-northeast-2:034220092639:key/0eadebf5-d5e5-42a8-a21b-3b033b17ef19",
          "arn:aws:kms:ap-northeast-2:034220092639:key/38314d4e-b4b4-49cc-ac99-1739dbdf2a13"
        ]
        Condition = {
          Bool = { "kms:GrantIsForAWSResource" = "true" }
        }
      },
      {
        Sid      = "AllowEFSGenerateDataKeyWithoutPlaintext"
        Effect   = "Allow"
        Action   = ["kms:GenerateDataKeyWithoutPlaintext"]
        Resource = "arn:aws:kms:ap-northeast-2:034220092639:key/38314d4e-b4b4-49cc-ac99-1739dbdf2a13"
      }
    ]
  })
}

resource "aws_iam_policy" "linkticket_kms_key_lookup" {
  name = "LinkTicket-KMS-KeyLookup"

  # Optional: copy the existing description here if it has one.
  # description = "..."

  policy = <<-POLICY_JSON
  {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "AllowKMSKeyLookup",
            "Effect": "Allow",
            "Action": [
                "kms:DescribeKey",
                "kms:ListAliases",
                "kms:ListKeys"
            ],
            "Resource": "*"
        }
    ]
}
  POLICY_JSON
}

resource "aws_iam_policy" "linkticket_rds_describe_access" {
  name = "LinkTicket-RDS-DescribeAccess"

  # Optional: copy the existing description here if it has one.
  # description = "..."

  policy = <<-POLICY_JSON
  {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": "rds:DescribeDBInstances",
            "Resource": "*"
        }
    ]
}
  POLICY_JSON
}

resource "aws_iam_policy" "linkticket_terraformstate_database" {
  name        = "LinkTicket-TerraformState-database"
  description = "Allow C to access the database Terraform state and lock file"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ListDatabaseStatePrefix"
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = "arn:aws:s3:::linkticket-terraform-state"
        Condition = {
          StringLike = {
            "s3:prefix" = [
              "linkticket/database/",
              "linkticket/database/*"
            ]
          }
        }
      },
      {
        Sid      = "GetBucketLocation"
        Effect   = "Allow"
        Action   = "s3:GetBucketLocation"
        Resource = "arn:aws:s3:::linkticket-terraform-state"
      },
      {
        Sid      = "ManageDatabaseState"
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject"]
        Resource = "arn:aws:s3:::linkticket-terraform-state/linkticket/database/terraform.tfstate"
      },
      {
        Sid      = "ManageDatabaseLock"
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource = "arn:aws:s3:::linkticket-terraform-state/linkticket/database/terraform.tfstate.tflock"
      }
    ]
  })
}

resource "aws_iam_policy" "linkticket_c_s3_minimum_access" {
  name        = "LinkTicket-C-S3-MinimumAccess"
  description = "Least-privilege S3 access for LinkTicket C data migration and NFT assets"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ManageLinkTicketBucketConfiguration"
        Effect = "Allow"
        Action = [
          "s3:GetBucketLocation",
          "s3:GetAccelerateConfiguration",
          "s3:GetBucketRequestPayment",
          "s3:GetReplicationConfiguration",
          "s3:GetBucketObjectLockConfiguration",
          "s3:GetBucketCors",
          "s3:GetBucketWebsite",
          "s3:ListBucket",
          "s3:GetBucketAcl",
          "s3:GetBucketTagging",
          "s3:PutBucketTagging",
          "s3:DeleteBucketTagging",
          "s3:GetBucketOwnershipControls",
          "s3:PutBucketOwnershipControls",
          "s3:GetBucketPublicAccessBlock",
          "s3:PutBucketPublicAccessBlock",
          "s3:GetBucketVersioning",
          "s3:PutBucketVersioning",
          "s3:GetEncryptionConfiguration",
          "s3:PutEncryptionConfiguration",
          "s3:GetLifecycleConfiguration",
          "s3:PutLifecycleConfiguration",
          "s3:GetBucketPolicy",
          "s3:PutBucketPolicy",
          "s3:DeleteBucketPolicy",
          "s3:GetBucketLogging",
          "s3:PutBucketLogging"
        ]
        Resource = [
          "arn:aws:s3:::linkticket-db-backup",
          "arn:aws:s3:::linkticket-nft-assets",
          "arn:aws:s3:::linkticket-s3-access-logs"
        ]
      },
      {
        Sid      = "CreateDesignatedLinkTicketBuckets"
        Effect   = "Allow"
        Action   = ["s3:CreateBucket"]
        Resource = [
          "arn:aws:s3:::linkticket-db-backup",
          "arn:aws:s3:::linkticket-nft-assets",
          "arn:aws:s3:::linkticket-s3-access-logs"
        ]
      },
      {
        Sid    = "ListApprovedDatabaseAndNFTPrefixes"
        Effect = "Allow"
        Action = ["s3:ListBucket", "s3:ListBucketMultipartUploads"]
        Resource = [
          "arn:aws:s3:::linkticket-db-backup",
          "arn:aws:s3:::linkticket-nft-assets"
        ]
        Condition = {
          StringLike = {
            "s3:prefix" = [
              "backup/", "backup/*", "migration/", "migration/*",
              "test-fixtures/", "test-fixtures/*", "nft_images/", "nft_images/*"
            ]
          }
        }
      },
      {
        Sid    = "ReadWriteDatabaseMigrationAndBackupObjects"
        Effect = "Allow"
        Action = [
          "s3:GetObject", "s3:GetObjectVersion", "s3:PutObject",
          "s3:AbortMultipartUpload", "s3:ListMultipartUploadParts"
        ]
        Resource = [
          "arn:aws:s3:::linkticket-db-backup/backup/*",
          "arn:aws:s3:::linkticket-db-backup/migration/*",
          "arn:aws:s3:::linkticket-db-backup/test-fixtures/*"
        ]
      },
      {
        Sid    = "ReadWriteNFTImageObjects"
        Effect = "Allow"
        Action = [
          "s3:GetObject", "s3:GetObjectVersion", "s3:PutObject",
          "s3:AbortMultipartUpload", "s3:ListMultipartUploadParts"
        ]
        Resource = "arn:aws:s3:::linkticket-nft-assets/nft_images/*"
      },
      {
        Sid       = "UseBackupKMSKeyThroughS3"
        Effect    = "Allow"
        Action    = ["kms:GenerateDataKey", "kms:Decrypt"]
        Resource  = "arn:aws:kms:ap-northeast-2:034220092639:key/4ba8b7d9-6923-40a5-ba6f-d86e2a92cca3"
        Condition = { StringEquals = { "kms:ViaService" = "s3.ap-northeast-2.amazonaws.com" } }
      },
      {
        Sid       = "UseNFTKMSKeyThroughS3"
        Effect    = "Allow"
        Action    = ["kms:GenerateDataKey", "kms:Decrypt"]
        Resource  = "arn:aws:kms:ap-northeast-2:034220092639:key/a2ab47ff-f9a8-4d51-b4b7-1add05c08732"
        Condition = { StringEquals = { "kms:ViaService" = "s3.ap-northeast-2.amazonaws.com" } }
      }
    ]
  })
}

# ==========================================
# C - RDS Minimum Access
# ==========================================

resource "aws_iam_policy" "linkticket_c_rds_minimum_access" {
  name        = "LinkTicket-C-RDS-MinimumAccess"
  description = "Minimum RDS read permissions for C's database migration work"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DescribeRDSAndNetworkResources"
        Effect = "Allow"
        Action = [
          "rds:DescribeDBInstances", "rds:DescribeDBSubnetGroups",
          "rds:DescribeDBParameterGroups", "rds:DescribeDBParameters",
          "rds:DescribeDBSnapshots", "rds:DescribeDBSnapshotAttributes",
          "rds:DescribeDBEngineVersions", "rds:DescribeOrderableDBInstanceOptions",
          "rds:DescribeEvents", "rds:DescribePendingMaintenanceActions",
          "rds:DescribeOptionGroups", "rds:DescribeCertificates",
          "rds:DescribeDBLogFiles", "rds:DownloadDBLogFilePortion",
          "rds:ListTagsForResource", "rds:DescribeAccountAttributes",
          "ec2:DescribeSecurityGroups", "ec2:DescribeSubnets", "ec2:DescribeVpcs"
        ]
        Resource = "*"
      },
      {
        Sid    = "OperateLinkTicketDBInstances"
        Effect = "Allow"
        Action = [
          "rds:CreateDBInstance", "rds:ModifyDBInstance", "rds:DeleteDBInstance",
          "rds:StartDBInstance", "rds:StopDBInstance", "rds:RebootDBInstance",
          "rds:AddTagsToResource", "rds:RemoveTagsFromResource"
        ]
        Resource = "arn:aws:rds:ap-northeast-2:034220092639:db:linkticket-*"
      },
      {
        Sid      = "OperateLinkTicketDBSubnetGroup"
        Effect   = "Allow"
        Action   = ["rds:CreateDBSubnetGroup", "rds:ModifyDBSubnetGroup", "rds:DeleteDBSubnetGroup"]
        Resource = "arn:aws:rds:ap-northeast-2:034220092639:subgrp:linkticket-*"
      },
      {
        Sid    = "OperateLinkTicketDBParameterGroups"
        Effect = "Allow"
        Action = [
          "rds:CreateDBParameterGroup", "rds:ModifyDBParameterGroup",
          "rds:DeleteDBParameterGroup", "rds:ResetDBParameterGroup",
          "rds:AddTagsToResource", "rds:RemoveTagsFromResource"
        ]
        Resource = "arn:aws:rds:ap-northeast-2:034220092639:pg:linkticket-*"
      },
      {
        Sid    = "CreateAndDeleteLinkTicketDBSnapshots"
        Effect = "Allow"
        Action = ["rds:CreateDBSnapshot", "rds:DeleteDBSnapshot"]
        Resource = [
          "arn:aws:rds:ap-northeast-2:034220092639:db:linkticket-*",
          "arn:aws:rds:ap-northeast-2:034220092639:snapshot:linkticket-*"
        ]
      },
      {
        Sid    = "TagLinkTicketSubnetGroupsAndSnapshots"
        Effect = "Allow"
        Action = ["rds:AddTagsToResource", "rds:RemoveTagsFromResource"]
        Resource = [
          "arn:aws:rds:ap-northeast-2:034220092639:subgrp:linkticket-*",
          "arn:aws:rds:ap-northeast-2:034220092639:snapshot:linkticket-*"
        ]
      }
    ]
  })
}




# C 전용: LinkTicket 데이터 버킷과 제한된 Terraform 상태 접근을 위한 S3 최소권한



# C의 KMS 정책은 LinkTicket 태그가 붙은 키 생성과 지정된 4개 키의 설정·Alias 관리를 허용합니다.
# ScheduleKeyDeletion/CancelKeyDeletion은 의도적으로 제외합니다.

# C 전용 EFS 관리 권한.
# C는 기존 LinkTicket EFS 한 개만 관리할 수 있음.
# 신규 EFS 생성, 다른 EFS 관리, Mount Target 및 Security Group 변경 권한은 제외.
resource "aws_iam_policy" "linkticket_c_efs_minimum_access" {
  name        = "LinkTicket-C-EFS-MinimumAccess"
  description = "C manages the designated existing LinkTicket EFS without permission to delete it"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DescribeEFSResources"
        Effect = "Allow"
        Action = [
          "elasticfilesystem:DescribeFileSystems",
          "elasticfilesystem:DescribeAccessPoints",
          "elasticfilesystem:DescribeMountTargets",
          "elasticfilesystem:DescribeMountTargetSecurityGroups",
          "elasticfilesystem:DescribeBackupPolicy",
          "elasticfilesystem:DescribeLifecycleConfiguration",
          "elasticfilesystem:DescribeFileSystemPolicy",
          "elasticfilesystem:ListTagsForResource"
        ]
        Resource = "*"
      },
      {
        Sid    = "ManageExistingLinkTicketEFS"
        Effect = "Allow"
        Action = [
          "elasticfilesystem:UpdateFileSystem",
          "elasticfilesystem:PutLifecycleConfiguration",
          "elasticfilesystem:PutBackupPolicy",
          "elasticfilesystem:DeleteFileSystemPolicy",
          "elasticfilesystem:PutFileSystemPolicy",
          "elasticfilesystem:TagResource",
          "elasticfilesystem:UntagResource"
        ]
        Resource = "arn:aws:elasticfilesystem:ap-northeast-2:034220092639:file-system/fs-0de5074069e0c7a8c"
      },
    ]
  })
}

# AWS Backup은 EFS 자동 백업이 서비스 역할로 실행되므로 C에는 조회 권한만 부여.
resource "aws_iam_policy" "linkticket_c_backup_readonly" {
  name        = "LinkTicket-C-Backup-ReadOnly"
  description = "Read-only visibility into the existing automatic EFS backup plan and recovery points"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ListBackupInventory"
        Effect = "Allow"
        Action = [
          "backup:ListBackupPlans", "backup:ListProtectedResources",
          "backup:ListBackupJobs", "backup:ListRecoveryPointsByBackupVault"
        ]
        Resource = "*"
      },
      {
        Sid    = "ReadLinkTicketAutomaticEFSBackup"
        Effect = "Allow"
        Action = [
          "backup:GetBackupPlan", "backup:DescribeBackupVault",
          "backup:DescribeRecoveryPoint", "backup:DescribeBackupJob",
          "backup:DescribeProtectedResource"
        ]
        Resource = [
          "arn:aws:backup:ap-northeast-2:034220092639:backup-plan:aws/efs/73d922fb-9312-3a70-99c3-e69367f9fdad",
          "arn:aws:backup:ap-northeast-2:034220092639:backup-vault:aws/efs/automatic-backup-vault",
          "arn:aws:backup:ap-northeast-2:034220092639:recovery-point:*"
        ]
      }
    ]
  })
}

# RDS가 관리하는 Secret의 읽기 전용 접근.
resource "aws_iam_policy" "linkticket_c_secrets_manager_read" {
  name        = "LinkTicket-C-SecretsManager-Read"
  description = "Read only the RDS-managed secret used by LinkTicket database operations"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ReadLinkTicketRDSSecret"
        Effect   = "Allow"
        Action   = ["secretsmanager:DescribeSecret", "secretsmanager:GetSecretValue"]
        Resource = "arn:aws:secretsmanager:ap-northeast-2:034220092639:secret:rds!db-bcbc4733-1ca2-49d7-b329-2a2d0783e11f-XWIX8F"
      },
      {
        Sid       = "DecryptRDSSecretThroughSecretsManager"
        Effect    = "Allow"
        Action    = ["kms:Decrypt"]
        Resource  = "arn:aws:kms:ap-northeast-2:034220092639:key/0eadebf5-d5e5-42a8-a21b-3b033b17ef19"
        Condition = { StringEquals = { "kms:ViaService" = "secretsmanager.ap-northeast-2.amazonaws.com" } }
      }
    ]
  })
}

resource "aws_iam_policy" "linkticket_was_s3_backup" {
  name = "LinkTicket-WAS-S3-Backup"

  # Optional: copy the existing description here if it has one.
  # description = "..."

  policy = <<-POLICY_JSON
  {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "ListMigrationPrefix",
            "Effect": "Allow",
            "Action": "s3:ListBucket",
            "Resource": "arn:aws:s3:::linkticket-db-backup",
            "Condition": {
                "StringLike": {
                    "s3:prefix": [
                        "migration/*"
                    ]
                }
            }
        },
        {
            "Sid": "ReadMigrationObjects",
            "Effect": "Allow",
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::linkticket-db-backup/migration/*"
        },
        {
            "Sid": "WriteBackupObjects",
            "Effect": "Allow",
            "Action": [
                "s3:PutObject",
                "s3:AbortMultipartUpload",
                "s3:ListMultipartUploadParts"
            ],
            "Resource": "arn:aws:s3:::linkticket-db-backup/backup/*"
        },
        {
            "Sid": "UseBackupKMSKeyThroughS3",
            "Effect": "Allow",
            "Action": [
                "kms:Decrypt",
                "kms:GenerateDataKey"
            ],
            "Resource": "arn:aws:kms:ap-northeast-2:034220092639:key/4ba8b7d9-6923-40a5-ba6f-d86e2a92cca3",
            "Condition": {
                "StringEquals": {
                    "kms:ViaService": "s3.ap-northeast-2.amazonaws.com"
                }
            }
        }
    ]
}

  POLICY_JSON
}

# TODO: The first policy visible in the console screenshot is truncated:
# AWSLambdaBasicExecutionRole-b2a27959-83b0-4d35-9110...
# Confirm whether this is a customer-managed policy and its exact full name
# before adding a corresponding aws_iam_policy resource.

# IMPORTANT: Do not run terraform apply while placeholders remain.
# After importing, run terraform plan and review all proposed changes.

# EFS Mount Target 조회 전용 정책
