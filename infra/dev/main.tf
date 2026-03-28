terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-northeast-2"
}

# VPC
resource "aws_vpc" "dev" {
  cidr_block           = "10.1.0.0/16"
  enable_dns_hostnames = true
  tags                 = { Name = "Gourmet-Map-VPC-Dev" }
}

# Subnet
resource "aws_subnet" "dev_public" {
  vpc_id                  = aws_vpc.dev.id
  cidr_block              = "10.1.1.0/24"
  availability_zone       = "ap-northeast-2a"
  map_public_ip_on_launch = true
  tags                    = { Name = "Gourmet-Map-Subnet-Dev" }
}

# Internet Gateway
resource "aws_internet_gateway" "dev_igw" {
  vpc_id = aws_vpc.dev.id
  tags   = { Name = "Gourmet-Map-IGW-Dev" }
}

# Route Table
resource "aws_route_table" "dev_public" {
  vpc_id = aws_vpc.dev.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.dev_igw.id
  }
}

resource "aws_route_table_association" "dev_public" {
  subnet_id      = aws_subnet.dev_public.id
  route_table_id = aws_route_table.dev_public.id
}

# Security Group (Dev - 비용 절감을 위해 하나로 관리)
resource "aws_security_group" "dev_sg" {
  name   = "gourmet-map-dev-sg"
  vpc_id = aws_vpc.dev.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 Instance (Dev - t3.nano 사용 권장하나 일관성을 위해 t3.micro)
resource "aws_instance" "dev_server" {
  ami           = "ami-056a29f2eddc40520"
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.dev_public.id
  vpc_security_group_ids = [aws_security_group.dev_sg.id]
  key_name      = "my-ec2-keypair"

  tags = { Name = "Gourmet-Map-Dev-Server" }
}

# S3 (Dev)
resource "aws_s3_bucket" "dev_images" {
  bucket = "gourmet-map-images-dev"
  force_destroy = true # 개발용은 삭제 용이하게 설정
}
