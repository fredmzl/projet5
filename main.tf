
locals {

  name_prefix = "${var.project}-${var.environment}"

  common_tags = {
    Project     = var.project
    Environment = var.environment
    Owner       = var.owner
    ManagedBy   = "Terraform"
  }
}

module "network" {
  source      = "./tf-modules/network"
  name_prefix = local.name_prefix
  vpc_cidr    = "10.0.0.0/16"
  common_tags = local.common_tags
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical (Editeur officiel Ubuntu)

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

module "compute" {
  source             = "./tf-modules/compute"
  name_prefix        = local.name_prefix
  ssh_key_file       = "${path.module}/.ssh/default.key.pub"
  ami_id             = data.aws_ami.ubuntu.id
  instance_type      = "t3.micro"
  vpc_id             = module.network.vpc_id
  subnet_id          = module.network.public_subnet_id_1
  ingress_allow_cidr = var.my_public_ip
  egress_allow_cidr  = "0.0.0.0/0"
  common_tags        = local.common_tags
}