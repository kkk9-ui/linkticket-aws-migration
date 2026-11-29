# A 담당 정책 v5: 일상 네트워크/IAM 권한과 고위험 네트워크 변경 정책 분리
# 고위험 정책은 정의만 하며 일상 사용자/그룹에 연결하지 않습니다. 실제 통제는 별도 배포 역할/승인 절차가 필요합니다.

resource "aws_iam_policy" "linkticket_terraformstate_iam" {
  name        = "LinkTicket-TerraformState-IAM"
  description = "Allow A to access the IAM Terraform state and lock file"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "ListIAMStatePrefix"
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = "arn:aws:s3:::linkticket-terraform-state"

        Condition = {
          StringLike = {
            "s3:prefix" = [
              "linkticket/iam/*"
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
        Sid    = "ManageIAMState"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = "arn:aws:s3:::linkticket-terraform-state/linkticket/iam/terraform.tfstate"
      },
      {
        Sid    = "ManageIAMLock"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = "arn:aws:s3:::linkticket-terraform-state/linkticket/iam/terraform.tfstate.tflock"
      }
    ]
  })
}

resource "aws_iam_policy" "linkticket_terraformstate_network" {
  name        = "LinkTicket-TerraformState-Network"
  description = "Allow A to access the Network Terraform state and lock file"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "ListNetworkStatePrefix"
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = "arn:aws:s3:::linkticket-terraform-state"

        Condition = {
          StringLike = {
            "s3:prefix" = [
              "linkticket/network/*"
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
        Sid    = "ManageNetworkState"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = "arn:aws:s3:::linkticket-terraform-state/linkticket/network/terraform.tfstate"
      },
      {
        Sid    = "ManageNetworkLock"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = "arn:aws:s3:::linkticket-terraform-state/linkticket/network/terraform.tfstate.tflock"
      }
    ]
  })
}

resource "aws_iam_policy" "linkticket_a_network_management" {
  name        = "LinkTicket-A-Network-Management"
  description = "Allow A to manage LinkTicket network infrastructure in Seoul"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "DescribeNetworkResources"
        Effect = "Allow"
        Action = [
          "ec2:DescribeVpcs",
          "ec2:DescribeSubnets",
          "ec2:DescribeRouteTables",
          "ec2:DescribeInternetGateways",
          "ec2:DescribeNatGateways",
          "ec2:DescribeVpcEndpoints",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeSecurityGroupRules",
          "ec2:DescribeNetworkAcls",
          "ec2:DescribeAvailabilityZones",
          "ec2:DescribeInstances",
          "ec2:DescribeInstanceConnectEndpoints",
          "ec2:DescribeTags",
          "ec2:DescribeVpcAttribute",
          "ec2:DescribeFlowLogs",
          "ec2:DescribePrefixLists"
        ]
        Resource = "*"
      },

      # VPC 자체 생성/속성 변경은 서울 리전의 VPC 리소스 범위로 제한
      {
        Sid      = "CreateAndModifyVpc"
        Effect   = "Allow"
        Action   = ["ec2:CreateVpc", "ec2:ModifyVpcAttribute"]
        Resource = "arn:aws:ec2:ap-northeast-2:034220092639:vpc/*"
      },

      # 서브넷 생성은 새 서브넷과 대상 VPC 모두에 대한 권한이 필요
      {
        Sid    = "CreateSubnets"
        Effect = "Allow"
        Action = "ec2:CreateSubnet"
        Resource = [
          "arn:aws:ec2:ap-northeast-2:034220092639:subnet/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:vpc/*"
        ]
      },
      {
        Sid      = "ModifySubnets"
        Effect   = "Allow"
        Action   = "ec2:ModifySubnetAttribute"
        Resource = "arn:aws:ec2:ap-northeast-2:034220092639:subnet/*"
      },

      # 라우팅 테이블 생성과 경로 변경은 라우팅 테이블 리소스 범위로 제한
      {
        Sid    = "CreateAndModifyRoutes"
        Effect = "Allow"
        Action = [
          "ec2:CreateRoute",
          "ec2:DeleteRoute",
          "ec2:ReplaceRoute"
        ]
        Resource = "arn:aws:ec2:ap-northeast-2:034220092639:route-table/*"
      },
      {
        Sid    = "CreateRouteTables"
        Effect = "Allow"
        Action = "ec2:CreateRouteTable"
        Resource = [
          "arn:aws:ec2:ap-northeast-2:034220092639:route-table/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:vpc/*"
        ]
      },

      # 라우팅 테이블 연결 작업은 관련 서브넷과 라우팅 테이블로 제한
      {
        Sid    = "ManageRouteTableAssociations"
        Effect = "Allow"
        Action = [
          "ec2:AssociateRouteTable",
          "ec2:DisassociateRouteTable",
          "ec2:ReplaceRouteTableAssociation"
        ]
        Resource = [
          "arn:aws:ec2:ap-northeast-2:034220092639:route-table/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:subnet/*"
        ]
      },

      # IGW 생성은 IGW ARN으로, VPC 연결/해제는 양쪽 리소스로 제한
      {
        Sid      = "CreateInternetGateways"
        Effect   = "Allow"
        Action   = "ec2:CreateInternetGateway"
        Resource = "arn:aws:ec2:ap-northeast-2:034220092639:internet-gateway/*"
      },
      {
        Sid    = "AttachInternetGateways"
        Effect = "Allow"
        Action = ["ec2:AttachInternetGateway", "ec2:DetachInternetGateway"]
        Resource = [
          "arn:aws:ec2:ap-northeast-2:034220092639:internet-gateway/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:vpc/*"
        ]
      },

      # 보안 그룹 생성 시 SG와 VPC 리소스를 지정
      {
        Sid    = "CreateSecurityGroups"
        Effect = "Allow"
        Action = "ec2:CreateSecurityGroup"
        Resource = [
          "arn:aws:ec2:ap-northeast-2:034220092639:security-group/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:vpc/*"
        ]
      },

      # 기존 보안 그룹의 규칙 변경은 보안 그룹 ARN으로 제한
      {
        Sid    = "ModifySecurityGroupRules"
        Effect = "Allow"
        Action = [
          "ec2:AuthorizeSecurityGroupIngress",
          "ec2:AuthorizeSecurityGroupEgress",
          "ec2:RevokeSecurityGroupIngress",
          "ec2:RevokeSecurityGroupEgress",
          "ec2:ModifySecurityGroupRules"
        ]
        Resource = "arn:aws:ec2:ap-northeast-2:034220092639:security-group/*"
      },

      # 태그 권한은 네트워크 리소스 ARN 범위로 제한
      {
        Sid    = "ManageNetworkResourceTags"
        Effect = "Allow"
        Action = [
          "ec2:CreateTags",
          "ec2:DeleteTags"
        ]
        Resource = [
          "arn:aws:ec2:ap-northeast-2:034220092639:vpc/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:subnet/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:route-table/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:internet-gateway/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:security-group/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:vpc-endpoint/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:instance-connect-endpoint/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:natgateway/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:elastic-ip/*"
        ]
      },

      # VPC Endpoint 생성 시에는 연결할 서브넷/보안 그룹/라우팅 테이블 등
      # 관련 리소스 권한이 필요하므로 생성만 별도 유지. 서울 리전으로 제한.
      {
        Sid    = "CreateVpcEndpointsInSeoul"
        Effect = "Allow"
        Action = "ec2:CreateVpcEndpoint"
        Resource = [
          "arn:aws:ec2:ap-northeast-2:034220092639:route-table/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:security-group/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:subnet/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:vpc/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:vpc-endpoint/*"
        ]
        Condition = {
          StringEquals = {
            "ec2:Region" = "ap-northeast-2"
          }
        }
      },
      {
        Sid      = "ModifyVpcEndpointsInSeoul"
        Effect   = "Allow"
        Action   = "ec2:ModifyVpcEndpoint"
        Resource = "arn:aws:ec2:ap-northeast-2:034220092639:vpc-endpoint/*"
      },

      # EICE 생성에 필요한 엔드포인트 및 필수 서브넷 리소스 범위를 지정하고,
      # 보안 그룹 리소스도 요청 시 검증될 수 있도록 함께 제한한다.
      {
        Sid    = "CreateEiceEndpointsInSeoul"
        Effect = "Allow"
        Action = "ec2:CreateInstanceConnectEndpoint"
        Resource = [
          "arn:aws:ec2:ap-northeast-2:034220092639:instance-connect-endpoint/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:subnet/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:security-group/*"
        ]
        Condition = {
          StringEquals = {
            "ec2:Region" = "ap-northeast-2"
          }
        }
      }
    ]
  })
}

# 고위험 네트워크 변경 정책(v5)
# 중요: 이 정책은 정의만 하며 LinkTicket-Network-IAM 그룹이나 linkticket-a에 연결하지 않는다.
# 운영 리소스 삭제 및 NAT/EIP 수명주기 변경은 승인된 별도 배포 절차에서만 사용한다.
# 실제 분리를 완성하려면 별도 배포 역할/승인 워크플로에 이 정책과 필요한 기본 배포·state 권한을 연결해야 한다.
resource "aws_iam_policy" "linkticket_a_network_privileged_change" {
  name        = "LinkTicket-A-Network-Privileged-Change"
  description = "Controlled high-risk network lifecycle changes in Seoul; do not attach to daily A user/group"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "DeleteNetworkResourcesInSeoul"
        Effect = "Allow"
        Action = [
          "ec2:DeleteVpc",
          "ec2:DeleteSubnet",
          "ec2:DeleteRouteTable",
          "ec2:DeleteInternetGateway",
          "ec2:DeleteSecurityGroup",
          "ec2:DeleteVpcEndpoints",
          "ec2:DeleteInstanceConnectEndpoint"
        ]
        Resource = [
          "arn:aws:ec2:ap-northeast-2:034220092639:vpc/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:subnet/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:route-table/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:internet-gateway/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:security-group/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:vpc-endpoint/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:instance-connect-endpoint/*"
        ]
        Condition = {
          StringEquals = {
            "ec2:Region" = "ap-northeast-2"
          }
        }
      },
      {
        Sid    = "ManageNatGatewayLifecycleInSeoul"
        Effect = "Allow"
        Action = [
          "ec2:CreateNatGateway",
          "ec2:DeleteNatGateway"
        ]
        Resource = [
          "arn:aws:ec2:ap-northeast-2:034220092639:natgateway/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:subnet/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:vpc/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:elastic-ip/*"
        ]
        Condition = {
          StringEquals = {
            "ec2:Region" = "ap-northeast-2"
          }
        }
      },
      {
        Sid    = "ManageElasticIpLifecycleInSeoul"
        Effect = "Allow"
        Action = [
          "ec2:AllocateAddress",
          "ec2:ReleaseAddress",
          "ec2:AssociateAddress",
          "ec2:DisassociateAddress"
        ]
        Resource = [
          "arn:aws:ec2:ap-northeast-2:034220092639:elastic-ip/*",
          "arn:aws:ec2:ap-northeast-2:034220092639:network-interface/*"
        ]
        Condition = {
          StringEquals = {
            "ec2:Region" = "ap-northeast-2"
          }
        }
      }
    ]
  })
}

# A의 일상 IAM 운영 정책.
# 정책 생성/버전 변경/연결, 그룹 멤버십 변경, 역할 변경 및 계정 권한 상승은
# 이 사용자에게 상시 부여하지 않는다. 별도 관리자 자격 증명/통제된 배포 절차로 수행한다.
resource "aws_iam_policy" "linkticket_a_iam_management" {
  name        = "LinkTicket-A-IAM-Management"
  description = "Allow A to manage LinkTicket team IAM users, groups, and policies"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ReadSecurityAuditEvidence"
        Effect = "Allow"
        Action = [
          "iam:GetAccountSummary",
          "iam:GetAccountPasswordPolicy",
          "iam:GenerateCredentialReport",
          "iam:GetCredentialReport",
          "access-analyzer:ListAnalyzers"
        ]
        Resource = "*"
      },

      # AWS CLI 로그인 및 IAM 설정 조회
      {
        Sid    = "AllowAWSCLILogin"
        Effect = "Allow"
        Action = [
          "signin:AuthorizeOAuth2Access",
          "signin:CreateOAuth2Token"
        ]
        Resource = "*"
      },

      {
        Sid    = "ListIamConfiguration"
        Effect = "Allow"
        Action = [
          "iam:ListUsers",
          "iam:ListGroups",
          "iam:ListPolicies",
          "iam:ListRoles"
        ]
        Resource = "*"
      },

      {
        Sid    = "ReadTeamUserAndGroupDetails"
        Effect = "Allow"
        Action = [
          "iam:GetUser",
          "iam:GetGroup",
          "iam:ListGroupsForUser",
          "iam:ListAttachedUserPolicies",
          "iam:ListUserPolicies",
          "iam:ListAttachedGroupPolicies",
          "iam:ListGroupPolicies",
          "iam:GetGroupPolicy",
          "iam:ListAccessKeys",
          "iam:GetAccessKeyLastUsed",
          "iam:ListMFADevices"
        ]
        Resource = [
          "arn:aws:iam::034220092639:user/linkticket-*",
          "arn:aws:iam::034220092639:group/LinkTicket-*"
        ]
      },

      {
        Sid    = "ReadLinkTicketPolicyDetails"
        Effect = "Allow"
        Action = [
          "iam:GetPolicy",
          "iam:GetPolicyVersion",
          "iam:ListPolicyVersions",
          "iam:ListEntitiesForPolicy"
        ]
        Resource = "arn:aws:iam::034220092639:policy/LinkTicket-*"
      },

      {
        Sid    = "ReadRelevantRoleDetails"
        Effect = "Allow"
        Action = [
          "iam:GetRole",
          "iam:ListAttachedRolePolicies",
          "iam:ListRolePolicies",
          "iam:GetRolePolicy"
        ]
        Resource = [
          "arn:aws:iam::034220092639:role/linkticket-web-role",
          "arn:aws:iam::034220092639:role/linkticket-was-role",
          "arn:aws:iam::034220092639:role/linkticket-redis-role",
          "arn:aws:iam::034220092639:role/CloudTrail_CloudWatchLogs_Role"
        ]
      },

      # 팀원 계정 생성/기본 정보 관리
      {
        Sid      = "CreateTeamUsers"
        Effect   = "Allow"
        Action   = "iam:CreateUser"
        Resource = "arn:aws:iam::034220092639:user/linkticket-*"
      },

      {
        Sid    = "ManageTeamUserProfilesAndKeys"
        Effect = "Allow"
        Action = [
          "iam:UpdateUser",
          "iam:TagUser",
          "iam:UntagUser",
          "iam:CreateAccessKey",
          "iam:DeleteAccessKey",
          "iam:UpdateAccessKey",
          "iam:ListAccessKeys",
          "iam:CreateLoginProfile",
          "iam:UpdateLoginProfile",
          "iam:GetLoginProfile"
        ]
        Resource = "arn:aws:iam::034220092639:user/linkticket-*"
      },

      # A는 팀원 계정은 관리하되, 자기 계정의 자격 증명/프로필은 직접 변경하지 않는다.
      {
        Sid    = "ProtectAOwnCredentials"
        Effect = "Deny"
        Action = [
          "iam:UpdateUser",
          "iam:TagUser",
          "iam:UntagUser",
          "iam:CreateAccessKey",
          "iam:DeleteAccessKey",
          "iam:UpdateAccessKey",
          "iam:CreateLoginProfile",
          "iam:UpdateLoginProfile"
        ]
        Resource = "arn:aws:iam::034220092639:user/linkticket-a"
      },

      # 다른 정책에서 실수로 허용되더라도 A가 일상 계정으로 새 관리형 정책을 만들지 못하게 한다.
      {
        Sid      = "DenyPolicyCreationFromDailyA"
        Effect   = "Deny"
        Action   = "iam:CreatePolicy"
        Resource = "*"
      },

      # A의 IAM 정책 자체가 A 권한으로 변경되는 것을 방지한다.
      # IAM 정책 생성/버전 변경/삭제/태깅 및 정책 연결은 별도 관리자 절차에서 수행한다.
      {
        Sid    = "ProtectAAdminPolicyDefinitions"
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
          "arn:aws:iam::034220092639:policy/LinkTicket-A-IAM-Management",
          "arn:aws:iam::034220092639:policy/LinkTicket-A-Network-Management"
        ]
      },

      # A는 자신의 관리 그룹에 정책을 직접 연결/해제할 수 없다.
      {
        Sid    = "ProtectNetworkIamGroupAttachments"
        Effect = "Deny"
        Action = [
          "iam:AttachGroupPolicy",
          "iam:DetachGroupPolicy",
          "iam:PutGroupPolicy",
          "iam:DeleteGroupPolicy"
        ]
        Resource = "arn:aws:iam::034220092639:group/LinkTicket-Network-IAM"
      }
    ]
  })
}
