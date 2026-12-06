data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_vpc" "a" {
  cidr_block           = "10.10.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = { Name = "ewb-vpc-a", Project = "EWB-VPC-Peering" }
}

resource "aws_vpc" "b" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = { Name = "ewb-vpc-b", Project = "EWB-VPC-Peering" }
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_subnet" "a_public" {
  vpc_id                  = aws_vpc.a.id
  cidr_block              = "10.10.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false
  tags = { Name = "ewb-a-public", Project = "EWB-VPC-Peering" }
}

resource "aws_subnet" "a_private" {
  vpc_id            = aws_vpc.a.id
  cidr_block        = "10.10.2.0/24"
  availability_zone = data.aws_availability_zones.available.names[0]
  tags = { Name = "ewb-a-private", Project = "EWB-VPC-Peering" }
}

resource "aws_subnet" "b_private" {
  vpc_id            = aws_vpc.b.id
  cidr_block        = "10.20.1.0/24"
  availability_zone = data.aws_availability_zones.available.names[0]
  tags = { Name = "ewb-b-private", Project = "EWB-VPC-Peering" }
}

resource "aws_internet_gateway" "a" {
  vpc_id = aws_vpc.a.id
  tags   = { Name = "ewb-igw-a", Project = "EWB-VPC-Peering" }
}

resource "aws_route_table" "a_public" {
  vpc_id = aws_vpc.a.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.a.id
  }
  tags = { Name = "ewb-rt-a-public", Project = "EWB-VPC-Peering" }
}

resource "aws_route_table" "a_private" {
  vpc_id = aws_vpc.a.id
  tags   = { Name = "ewb-rt-a-private", Project = "EWB-VPC-Peering" }
}

resource "aws_route_table" "b_private" {
  vpc_id = aws_vpc.b.id
  tags   = { Name = "ewb-rt-b-private", Project = "EWB-VPC-Peering" }
}

resource "aws_route_table_association" "a_public" {
  subnet_id      = aws_subnet.a_public.id
  route_table_id = aws_route_table.a_public.id
}
resource "aws_route_table_association" "a_private" {
  subnet_id      = aws_subnet.a_private.id
  route_table_id = aws_route_table.a_private.id
}
resource "aws_route_table_association" "b_private" {
  subnet_id      = aws_subnet.b_private.id
  route_table_id = aws_route_table.b_private.id
}

resource "aws_vpc_peering_connection" "a_b" {
  vpc_id      = aws_vpc.a.id
  peer_vpc_id = aws_vpc.b.id
  auto_accept = true
  tags        = { Name = "ewb-a-b-peer", Project = "EWB-VPC-Peering" }
}

resource "aws_route" "a_private_to_b" {
  route_table_id            = aws_route_table.a_private.id
  destination_cidr_block    = "10.20.0.0/16"
  vpc_peering_connection_id = aws_vpc_peering_connection.a_b.id
}
resource "aws_route" "b_private_to_a" {
  route_table_id            = aws_route_table.b_private.id
  destination_cidr_block    = "10.10.0.0/16"
  vpc_peering_connection_id = aws_vpc_peering_connection.a_b.id
}
resource "aws_route" "a_public_to_b" {
  route_table_id            = aws_route_table.a_public.id
  destination_cidr_block    = "10.20.0.0/16"
  vpc_peering_connection_id = aws_vpc_peering_connection.a_b.id
}

resource "aws_security_group" "bastion" {
  name   = "ewb-sg-bastion"
  vpc_id = aws_vpc.a.id
  ingress {
    description = "SSH only from administrator current public IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }
  egress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Project = "EWB-VPC-Peering" }
}

resource "aws_security_group" "app_a" {
  name   = "ewb-sg-app-a"
  vpc_id = aws_vpc.a.id
  ingress {
    description = "SSH from bastion"
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["10.10.1.10/32"]
  }
  ingress {
    description = "ICMP Echo Request from App-B"
    from_port = 8
    to_port = 0
    protocol = "icmp"
    cidr_blocks = ["10.20.1.10/32"]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Project = "EWB-VPC-Peering" }
}

resource "aws_security_group" "app_b" {
  name   = "ewb-sg-app-b"
  vpc_id = aws_vpc.b.id
  ingress {
    description = "SSH from bastion private IP"
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["10.10.1.10/32"]
  }
  ingress {
    description = "ICMP Echo Request from App-A"
    from_port = 8
    to_port = 0
    protocol = "icmp"
    cidr_blocks = ["10.10.2.10/32"]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Project = "EWB-VPC-Peering" }
}

resource "aws_instance" "bastion" {
  ami                         = data.aws_ssm_parameter.al2023.value
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = aws_subnet.a_public.id
  private_ip                  = "10.10.1.10"
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  tags = { Name = "ewb-bastion", Project = "EWB-VPC-Peering" }
}

resource "aws_instance" "app_a" {
  ami                         = data.aws_ssm_parameter.al2023.value
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = aws_subnet.a_private.id
  private_ip                  = "10.10.2.10"
  associate_public_ip_address = false
  vpc_security_group_ids      = [aws_security_group.app_a.id]
  tags = { Name = "ewb-app-a", Project = "EWB-VPC-Peering" }
}

resource "aws_instance" "app_b" {
  ami                         = data.aws_ssm_parameter.al2023.value
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = aws_subnet.b_private.id
  private_ip                  = "10.20.1.10"
  associate_public_ip_address = false
  vpc_security_group_ids      = [aws_security_group.app_b.id]
  tags = { Name = "ewb-app-b", Project = "EWB-VPC-Peering" }
}
