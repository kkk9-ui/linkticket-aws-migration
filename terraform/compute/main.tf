
locals {
  name_prefix = "${lower(var.project_name)}-${var.environment}"
}

# ==========================================================
# WEB EC2
# Initial: Private APP AZ-a
# Scale-out: AZ-a / AZ-c
# ==========================================================

resource "aws_instance" "web" {
  count = var.web_instance_count

  ami           = var.ami_id
  instance_type = var.instance_type

  subnet_id = [
    data.aws_subnet.app_a.id,
    data.aws_subnet.app_c.id
  ][count.index]

  vpc_security_group_ids = [data.aws_security_group.web.id]
  iam_instance_profile   = "linkticket-web-instance-profile"

  user_data = count.index == 1 ? local.web2_user_data : null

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
    Name        = "${local.name_prefix}-web-${count.index + 1}"
    Project     = var.project_name
    Environment = var.environment
    Role        = "WEB"
    ManagedBy   = "Terraform"
    Owner       = "B"
  }
}

# ==========================================================
# WAS EC2
# Initial: Private APP AZ-c
# Scale-out: AZ-c / AZ-a
# ==========================================================

resource "aws_instance" "was" {
  count = var.was_instance_count

  ami           = var.was_ami_id
  instance_type = var.instance_type

  subnet_id = [
    data.aws_subnet.app_c.id,
    data.aws_subnet.app_a.id
  ][count.index]

  vpc_security_group_ids = [data.aws_security_group.was.id]
  iam_instance_profile   = "linkticket-was-instance-profile"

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
    Name        = "${local.name_prefix}-was-${count.index + 1}"
    Project     = var.project_name
    Environment = var.environment
    Role        = "WAS"
    ManagedBy   = "Terraform"
    Owner       = "B"
  }
}
