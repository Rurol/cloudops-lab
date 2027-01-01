terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  description = "部署區域（預設東京）"
  type        = string
  default     = "ap-northeast-1"
}

variable "my_ip_cidr" {
  description = "允許 SSH 連線的來源 IP，例如 1.2.3.4/32（不建議寫 0.0.0.0/0）"
  type        = string
  default     = "3.112.23.0/29"
}

# 自動產生隨機字尾，避免 S3 Bucket 名稱與全球其他帳號重複
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# 1. VPC 網路基礎架構
resource "aws_vpc" "lab_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name    = "cloudops-lab-vpc"
    Project = "lab"
  }
}

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.lab_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    Name    = "cloudops-lab-public-subnet"
    Project = "lab"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.lab_vpc.id

  tags = {
    Name    = "cloudops-lab-igw"
    Project = "lab"
  }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.lab_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name    = "cloudops-lab-public-rt"
    Project = "lab"
  }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# 2. Security Group（最小權限原則）
resource "aws_security_group" "ec2_sg" {
  name        = "cloudops-lab-ec2-sg"
  description = "Allow SSH from my IP only"
  vpc_id      = aws_vpc.lab_vpc.id

  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "cloudops-lab-ec2-sg"
    Project = "lab"
  }
}

# 3. 查詢最新 Amazon Linux 2023 AMI
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 4. EC2 主機（小規格練習用）
resource "aws_instance" "lab_ec2" {
  ami                    = data.aws_ami.al2023.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  tags = {
    Name    = "cloudops-lab-ec2"
    Project = "lab"
  }
}

# 5. S3 Bucket（私有 + 一鍵刪除友善）
resource "aws_s3_bucket" "lab_bucket" {
  bucket        = "cloudops-lab-${random_id.bucket_suffix.hex}"
  force_destroy = true

  tags = {
    Name    = "cloudops-lab-s3"
    Project = "lab"
  }
}

resource "aws_s3_bucket_public_access_block" "lab_bucket_block" {
  bucket                  = aws_s3_bucket.lab_bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 6. 輸出結果，方便驗證
output "vpc_id" {
  value = aws_vpc.lab_vpc.id
}

output "ec2_public_ip" {
  value = aws_instance.lab_ec2.public_ip
}

output "s3_bucket_name" {
  value = aws_s3_bucket.lab_bucket.id
}