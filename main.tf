terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "aws_security_group" "cicd_sg" {
  name = "cicd-security-group"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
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

resource "aws_instance" "jenkins" {
  ami                    = "ami-0717b6e82876e98bf"
  instance_type           = "m7i-flex.large"
  key_name                = "lin"
  vpc_security_group_ids = [aws_security_group.cicd_sg.id]

  tags = {
    Name = "Jenkins-Server"
  }
}

resource "aws_instance" "app" {
  ami                    = "ami-0717b6e82876e98bf"
  instance_type           = "m7i-flex.large"
  key_name                = "lin"
  vpc_security_group_ids = [aws_security_group.cicd_sg.id]

  tags = {
    Name = "Application-Server"
  }
}