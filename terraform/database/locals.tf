locals {
  db_subnet_ids  = var.db_subnet_ids
  efs_subnet_ids = var.efs_subnet_ids
  rds_sg_id      = var.rds_security_group_id
  efs_sg_id      = var.efs_security_group_id
}