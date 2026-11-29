# ==========================================================
# LINKTICKET Redis EC2
# Shared Django session cache
# ==========================================================

data "aws_security_group" "redis" {
  vpc_id = data.aws_vpc.linkticket.id

  filter {
    name   = "group-name"
    values = ["linkticket-prd-redis-sg"]
  }
}

resource "aws_instance" "redis" {
  iam_instance_profile = "linkticket-redis-new-instance-profile"
  key_name             = "linkticket-redis-key"
  ami                  = var.ami_id
  instance_type        = var.instance_type

  subnet_id              = data.aws_subnet.app_a.id
  vpc_security_group_ids = [data.aws_security_group.redis.id]

  associate_public_ip_address = false

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags = {
    Name        = "${local.name_prefix}-redis-1"
    Project     = var.project_name
    Environment = var.environment
    Role        = "Redis"
    ManagedBy   = "Terraform"
  }
}




# ==========================================================
# Redis CloudWatch IAM Instance Profile
# ==========================================================


