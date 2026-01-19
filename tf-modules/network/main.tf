locals {
  name_prefix = "${var.name_prefix}-network"
}

resource "aws_vpc" "main_vpc" { #tfsec:ignore:aws-ec2-require-vpc-flow-logs-for-all-vpcs

  cidr_block = var.vpc_cidr

  # Utilisation de merge() pour combiner les tags
  tags = merge(var.common_tags, {
    Name = "${local.name_prefix}-vpc"
  })
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_subnet" "public" {
  count = 2

  vpc_id     = aws_vpc.main_vpc.id
  cidr_block = cidrsubnet(var.vpc_cidr, 8, count.index + 1)

  # Pour l'exercice : IP publique automatique
  # En production : utiliser map_public_ip_on_launch = false + Elastic IP
  map_public_ip_on_launch = true #tfsec:ignore:aws-ec2-no-public-ip-subnet

  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = merge(var.common_tags, {
    # Résultat : "globalshop-dev-subnet-public"
    Name = "${local.name_prefix}-subnet-public-${count.index + 1}"
    Type = "Public"
  })
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main_vpc.id

  tags = merge(var.common_tags, {
    Name = "${local.name_prefix}-igw"
  })
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = merge(var.common_tags, {
    Name = "${local.name_prefix}-public-rt"
  })
}

resource "aws_route_table_association" "public_rt_assoc" {
  count = 2

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public_rt.id
}
