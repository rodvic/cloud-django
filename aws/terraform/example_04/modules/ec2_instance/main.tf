resource "aws_instance" "this" {
  ami                         = var.ami
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = var.subnet_id
  associate_public_ip_address = var.associate_public_ip_address
  vpc_security_group_ids      = var.security_group_ids
  tags                        = var.tags
  count                       = var.instance_count
  user_data                   = var.user_data

  # T3 instances default to "unlimited" CPU credits, which can be charged. Use "standard" like T2.
  credit_specification {
    cpu_credits = "standard"
  }

  # A new Ubuntu AMI must not replace a running instance (new IP, lost disk)
  lifecycle {
    ignore_changes = [ami]
  }
}
