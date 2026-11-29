# ==========================================
# IAM Access Key Rotation Monitoring
# ==========================================
# Read existing IAM access-key metadata from AWS.
# This data source is read-only: it does not create, deactivate, delete,
# or rotate access keys. It does not expose Secret Access Keys.
#
# Required permission for the Terraform execution identity:
# iam:ListAccessKeys for the IAM users listed below.
#
# Rotation target: 90 days (2160 hours) from each key's actual create_date.
# Review the output monthly and rotate keys before/when they reach the target.
# Never output access_key_id or any secret value in this report.

data "aws_iam_access_keys" "rotation" {
  for_each = toset([
    "linkticket-a",
    "linkticket-b",
    "linkticket-c",
    "linkticket-d",
    "linkticket-onprem-monitoring",
  ])

  user = each.value
}

locals {
  iam_access_key_rotation_status = {
    for username, key_data in data.aws_iam_access_keys.rotation :
    username => {
      key_count        = length(key_data.access_keys)
      active_key_count = length([for key in key_data.access_keys : key if key.status == "Active"])
      keys = [
        for key in key_data.access_keys : {
          create_date       = key.create_date
          rotation_due_date = timeadd(key.create_date, "2160h")
          status            = key.status
        }
      ]
    }
  }
}

output "iam_access_key_rotation_status" {
  description = "IAM access-key counts, creation dates, 90-day rotation deadlines, and statuses. Key IDs and secrets are not exposed."
  value       = local.iam_access_key_rotation_status
}
