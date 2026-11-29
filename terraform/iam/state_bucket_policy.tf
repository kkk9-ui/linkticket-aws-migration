
resource "aws_s3_bucket_policy" "terraform_state_https" {
  bucket = "linkticket-terraform-state"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"

        Resource = [
          "arn:aws:s3:::linkticket-terraform-state",
          "arn:aws:s3:::linkticket-terraform-state/*"
        ]

        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}
