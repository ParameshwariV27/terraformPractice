terraform {
  required_version = ">=1.11"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.16"
    }
  }

  backend "s3" {
    bucket       = "terraform-state-file-245370795186-ap-south-1-an"
    key          = "myapp/terraform.tfstate"
    region       = "ap-south-1"
    use_lockfile = true
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "aws_security_group" "sg1" {
  description = "defining security group"
  ingress {
    from_port   = 22
    to_port     = 22
    description = "allowing ssh"
    protocol    = "tcp"
    cidr_blocks = [var.cidr_blocks]
  }
  egress {
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
    description = "outbound call"
    protocol    = "-1"
  }
  tags = {
    Name = "sg1"
  }
}

resource "aws_instance" "ec2" {
  ami                    = var.ami
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.sg1.id]
  tags = {
    Name = "ec2"
  }
}

