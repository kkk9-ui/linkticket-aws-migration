# B 담당 정책: WEB/WAS·ALB·ASG 운영 최소권한
# 구축 완료 후 운영 기준: 담당 EC2의 상태 관리, 애플리케이션 접속,
# ALB 라우팅/헬스체크 유지보수, ASG 스케일링 운영을 허용합니다.
# 리소스 생성·삭제, 네트워크 변경, IAM 변경은 기본적으로 허용하지 않습니다.

resource "aws_iam_policy" "linkticket_b_pass_role" {
  name = "linkticket-B-PassRole"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "PassOnlyLinkTicketWebWasRedisRoles"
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
    }]
  })
}

# B 담당 WEB/WAS EC2만 시작·중지·재부팅할 수 있습니다.
# ASG 교체로 인스턴스 ID가 바뀌어도 유지되도록 Project/Owner 태그로 범위를 제한합니다.
# B 담당 EC2에는 Project=LINKTICKET, Owner=B 태그가 반드시 있어야 합니다.
resource "aws_iam_policy" "linkticket_b_ec2_maintenance" {
  name        = "LinkTicket-B-EC2-Maintenance"
  description = "Allow B to operate only the designated WEB/WAS EC2 instances"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadEC2Inventory"
        Effect = "Allow"
        Action = [
          "ec2:Describe*"
        ]
        Resource = "*"
      },

      {
        Sid    = "OperateDesignatedRedisInstance"
        Effect = "Allow"
        Action = [
          "ec2:StartInstances",
          "ec2:StopInstances",
          "ec2:RebootInstances"
        ]
        Resource = "arn:aws:ec2:ap-northeast-2:034220092639:instance/i-083cb16edfa006691"

        Condition = {
          StringEquals = {
            "aws:ResourceTag/Project" = "LINKTICKET"
            "aws:ResourceTag/Owner"   = "Compute"
          }
        }
      },

      {
        Sid    = "OperateOnlyWebWasInstances"
        Effect = "Allow"
        Action = [
          "ec2:StartInstances",
          "ec2:StopInstances",
          "ec2:RebootInstances"
        ]
        Resource = "arn:aws:ec2:ap-northeast-2:034220092639:instance/*"
        Condition = {
          StringEquals = {
            "aws:ResourceTag/Project" = "LINKTICKET"
            "aws:ResourceTag/Owner"   = "B"
          }
        }
      }
    ]
  })
}

# ALB/Target Group/Listener/Listener Rule은 Project=LINKTICKET, Owner=B 태그가 붙은 리소스만 수정합니다.
# Listener 및 Listener Rule에도 해당 태그가 지정되어 있어야 수정 권한이 적용됩니다.
# Describe 계열은 Terraform Plan 및 전체 인프라 상태 확인을 위해 읽기 전용으로 허용합니다.
# 생성·삭제, 보안 그룹 교체, 서브넷 변경은 포함하지 않습니다.
resource "aws_iam_policy" "linkticket_b_elb_maintenance" {
  name        = "LinkTicket-B-ELB-Maintenance"
  description = "Allow B to maintain tagged LINKTICKET load balancers, listeners and target groups"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadLoadBalancingConfiguration"
        Effect = "Allow"
        Action = [
          "elasticloadbalancing:Describe*"
        ]
        Resource = "*"
      },
      {
        Sid    = "MaintainOwnedApplicationLoadBalancers"
        Effect = "Allow"
        Action = [
          "elasticloadbalancing:ModifyLoadBalancerAttributes",
          "elasticloadbalancing:ModifyListener",
          "elasticloadbalancing:ModifyListenerAttributes",
          "elasticloadbalancing:ModifyRule",
          "elasticloadbalancing:SetRulePriorities",
          "elasticloadbalancing:ModifyTargetGroup",
          "elasticloadbalancing:ModifyTargetGroupAttributes",
          "elasticloadbalancing:RegisterTargets",
          "elasticloadbalancing:DeregisterTargets"
        ]
        Resource = [
          "arn:aws:elasticloadbalancing:ap-northeast-2:034220092639:loadbalancer/app/*/*",
          "arn:aws:elasticloadbalancing:ap-northeast-2:034220092639:targetgroup/*/*",
          "arn:aws:elasticloadbalancing:ap-northeast-2:034220092639:listener/app/*/*/*",
          "arn:aws:elasticloadbalancing:ap-northeast-2:034220092639:listener-rule/app/*/*/*/*"
        ]
        Condition = {
          StringEquals = {
            "aws:ResourceTag/Project" = "LINKTICKET"
            "aws:ResourceTag/Owner"   = "B"
          }
        }
      }
    ]
  })
}

# ASG는 태그가 일치하는 그룹의 desired capacity와 scaling policy만 운영합니다.
# 그룹 생성·삭제, Launch Template/서브넷/최소·최대 용량 변경은 허용하지 않습니다.
resource "aws_iam_policy" "linkticket_b_autoscaling_maintenance" {
  name        = "LinkTicket-B-AutoScaling-Maintenance"
  description = "Allow B to operate scaling controls on B-owned LinkTicket Auto Scaling groups"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadAutoScalingConfiguration"
        Effect = "Allow"
        Action = [
          "autoscaling:Describe*"
        ]
        Resource = "*"
      },
      {
        Sid    = "OperateOwnedAutoScalingGroups"
        Effect = "Allow"
        Action = [
          "autoscaling:SetDesiredCapacity",
          "autoscaling:PutScalingPolicy",
          "autoscaling:DeletePolicy",
          "autoscaling:ExecutePolicy",
          "autoscaling:PutScheduledUpdateGroupAction",
          "autoscaling:DeleteScheduledAction",
          "autoscaling:SuspendProcesses",
          "autoscaling:ResumeProcesses",
          "autoscaling:SetInstanceHealth",
          "autoscaling:SetInstanceProtection",
          "autoscaling:EnterStandby",
          "autoscaling:ExitStandby"
        ]
        Resource = "arn:aws:autoscaling:ap-northeast-2:034220092639:autoScalingGroup:*:autoScalingGroupName/*"
        Condition = {
          StringEquals = {
            "aws:ResourceTag/Project" = "LINKTICKET"
            "aws:ResourceTag/Owner"   = "B"
          }
        }
      }
    ]
  })
}

# Guardrails 그룹의 공통 EICE 허용 정책은 팀원 전체에게 연결되어 있습니다.
# B 전용 정책에서 B 태그가 있는 인스턴스만 SSH 키 전송을 허용하고,
# 태그가 다르거나 없는 다른 인스턴스에 대한 공통 허용을 명시적으로 거부합니다.
# EC2 인스턴스와 ASG 시작 인스턴스에 Project=LINKTICKET, Owner=B 태그가 필요합니다.
resource "aws_iam_policy" "linkticket_b_eice_ssh_scope" {
  name        = "LinkTicket-B-EICE-SSH-Scope"
  description = "Allow EICE SSH to B-owned LinkTicket instances and designated Redis instance"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowSSHKeyToBManagedInstances"
        Effect   = "Allow"
        Action   = "ec2-instance-connect:SendSSHPublicKey"
        Resource = "arn:aws:ec2:ap-northeast-2:034220092639:instance/*"
        Condition = {
          StringEquals = {
            "aws:ResourceTag/Project" = "LINKTICKET"
            "aws:ResourceTag/Owner"   = "B"
            "ec2:osuser"              = "ec2-user"
          }
        }
      },
      {
        Sid      = "AllowSSHKeyToRedisInstance"
        Effect   = "Allow"
        Action   = "ec2-instance-connect:SendSSHPublicKey"
        Resource = "arn:aws:ec2:ap-northeast-2:034220092639:instance/i-083cb16edfa006691"
        Condition = {
          StringEquals = {
            "aws:ResourceTag/Project" = "LINKTICKET"
            "aws:ResourceTag/Owner"   = "Compute"
            "ec2:osuser"              = "ec2-user"
          }
        }
      },
      {
        Sid      = "DenySSHToNonLinkTicketInstances"
        Effect   = "Deny"
        Action   = "ec2-instance-connect:SendSSHPublicKey"
        Resource = "arn:aws:ec2:ap-northeast-2:034220092639:instance/*"
        Condition = {
          StringNotEquals = {
            "aws:ResourceTag/Project" = "LINKTICKET"
          }
        }
      },
      {
        Sid         = "DenySSHToNonBInstances"
        Effect      = "Deny"
        Action      = "ec2-instance-connect:SendSSHPublicKey"
        NotResource = "arn:aws:ec2:ap-northeast-2:034220092639:instance/i-083cb16edfa006691"
        Condition = {
          StringNotEquals = {
            "aws:ResourceTag/Owner" = "B"
          }
        }
      }
    ]
  })
}

# 공통 EICE 정책은 터널 연결(OpenTunnel)과 조회 권한만 제공합니다.
# SSH 키 전송(SendSSHPublicKey)은 담당자별 전용 정책에서 태그/리소스 범위로 제한합니다.
resource "aws_iam_policy" "linkticket_eice_ssh_access" {
  name = "LinkTicket-EICE-SSH-Access"

  policy = <<-POLICY_JSON
  {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "AllowTunnelThroughSpecificEICE",
            "Effect": "Allow",
            "Action": "ec2-instance-connect:OpenTunnel",
            "Resource": "arn:aws:ec2:ap-northeast-2:034220092639:instance-connect-endpoint/eice-00dac24206c0a58f2",
            "Condition": {
                "NumericEquals": {
                    "ec2-instance-connect:remotePort": "22"
                }
            }
        },
        {
            "Sid": "AllowConnectionDiscovery",
            "Effect": "Allow",
            "Action": [
                "ec2:DescribeInstances",
                "ec2:DescribeInstanceConnectEndpoints"
            ],
            "Resource": "*"
        }
    ]
}
  POLICY_JSON
}

resource "aws_iam_policy" "linkticket_ssm_session_access" {
  name = "LinkTicket-SSM-SessionAccess"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "DescribeManagedInstances"
        Effect   = "Allow"
        Action   = ["ssm:DescribeInstanceInformation"]
        Resource = "*"
      },
      {
        Sid      = "StartSessionOnBManagedInstances"
        Effect   = "Allow"
        Action   = ["ssm:StartSession"]
        Resource = "arn:aws:ec2:ap-northeast-2:034220092639:instance/*"
        Condition = {
          StringEquals = {
            "ssm:resourceTag/Project" = "LINKTICKET"
            "ssm:resourceTag/Owner"   = "B"
          }
        }
      },
      {
        Sid      = "UseSessionManagerShellDocument"
        Effect   = "Allow"
        Action   = ["ssm:StartSession"]
        Resource = "arn:aws:ssm:ap-northeast-2:034220092639:document/SSM-SessionManagerRunShell"
      },
      {
        Sid    = "ManageOwnSessions"
        Effect = "Allow"
        Action = [
          "ssm:TerminateSession",
          "ssm:ResumeSession"
        ]
        Resource = "arn:aws:ssm:ap-northeast-2:034220092639:session/$${aws:username}-*"
      },
      {
        Sid      = "OpenOwnSessionDataChannel"
        Effect   = "Allow"
        Action   = ["ssmmessages:OpenDataChannel"]
        Resource = "arn:aws:ssm:ap-northeast-2:034220092639:session/$${aws:userid}-*"
      },
      {
        Sid    = "SessionManagerConsoleReadAccess"
        Effect = "Allow"
        Action = [
          "ssm:DescribeSessions",
          "ssm:GetConnectionStatus",
          "ssm:DescribeInstanceProperties",
          "ec2:DescribeInstances"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_policy" "linkticket_terraformstate_compute" {
  name = "LinkTicket-TerraformState-Compute"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ListComputeStatePrefix"
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = "arn:aws:s3:::linkticket-terraform-state"
        Condition = {
          StringLike = {
            "s3:prefix" = ["linkticket/compute/*"]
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
        Sid    = "ManageComputeState"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = "arn:aws:s3:::linkticket-terraform-state/linkticket/compute/terraform.tfstate"
      },
      {
        Sid    = "ManageComputeLock"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = "arn:aws:s3:::linkticket-terraform-state/linkticket/compute/terraform.tfstate.tflock"
      }
    ]
  })
}

resource "aws_iam_policy" "linkticket_b_efs_mount_target_readonly" {
  name        = "LinkTicket-B-EFS-MountTarget-ReadOnly"
  description = "Allow linkticket-b to describe mount targets for the specified EFS only"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "elasticfilesystem:DescribeFileSystems",
          "elasticfilesystem:DescribeMountTargets",
          "elasticfilesystem:DescribeMountTargetSecurityGroups"
        ]
        Resource = "arn:aws:elasticfilesystem:ap-northeast-2:034220092639:file-system/fs-0de5074069e0c7a8c"
      },
      {
        Effect   = "Allow"
        Action   = ["ec2:DescribeNetworkInterfaceAttribute"]
        Resource = "*"
      }
    ]
  })
}
