locals {
  name_prefix = "${var.name_prefix}-compute"
}

resource "aws_key_pair" "deployer_key" {
  key_name   = "${local.name_prefix}-deployer-key"
  public_key = file(var.ssh_key_file)

  tags = merge(var.common_tags, {
    Name = "${local.name_prefix}-deployer-key"
  })
}

resource "aws_security_group" "default_sg" {
  name        = "${local.name_prefix}-default-sg"
  description = "Default security group"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ingress_allow_cidr]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.egress_allow_cidr] #tfsec:ignore:aws-ec2-no-public-egress-sgr
  }

  tags = merge(var.common_tags, {
    Name = "${local.name_prefix}-default-sg"
  })
}

resource "aws_instance" "web_server" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.deployer_key.key_name
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.default_sg.id]

  root_block_device {
    encrypted   = true
    volume_size = 20
    volume_type = "gp3"
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # Forcer l'utilisation de tokens
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  tags = merge(var.common_tags, {
    Name = "${local.name_prefix}-web-server"
  })
}