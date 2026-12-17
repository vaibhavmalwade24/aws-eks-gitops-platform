
terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket       = "eks-gitops-tfstate-396608780390-us-east-1"
    key          = "eks-gitops/devops-server/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Project     = "aws-eks-gitops-platform"
      Environment = "devops-server"
      ManagedBy   = "Terraform"
    }
  }
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "http" "my_ip" {
  url = "https://checkip.amazonaws.com"
}

resource "aws_security_group" "devops_server" {
  name        = "devops-server-sg"
  description = "SSH access to DevOps EC2 server"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH from current public IP only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${chomp(data.http.my_ip.response_body)}/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "devops-server-sg"
  }
}

resource "aws_instance" "devops_server" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.large"
  key_name                    = "2026-project"
  subnet_id                   = data.aws_subnets.default.ids[0]
  vpc_security_group_ids      = [aws_security_group.devops_server.id]
  associate_public_ip_address = true
  user_data                   = <<-EOF
    #!/bin/bash
    set -e

    mkdir -p /opt/devops-server-bootstrap

    cat > /opt/devops-server-bootstrap/setup-server.sh <<'SETUP_SCRIPT'
    ${file("${path.module}/../../../bootstrap/devops-server/setup-server.sh")}
    SETUP_SCRIPT

    cat > /opt/devops-server-bootstrap/docker-compose.yaml <<'COMPOSE_FILE'
    ${file("${path.module}/../../../bootstrap/devops-server/docker-compose.yaml")}
    COMPOSE_FILE

    chmod +x /opt/devops-server-bootstrap/setup-server.sh

    bash /opt/devops-server-bootstrap/setup-server.sh
  EOF

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size           = 40
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = false
  }

  tags = {
    Name = "devops-server"
  }

  lifecycle {
    prevent_destroy = true
  }
}

output "instance_id" {
  value = aws_instance.devops_server.id
}

output "public_ip" {
  value = aws_instance.devops_server.public_ip
}

output "ssh_command" {
  value = "ssh -i YOUR_KEY.pem ubuntu@${aws_instance.devops_server.public_ip}"
}

# ECR Repository
module "ecr" {
  source = "../../modules/ecr"

  repository_name = "tic-tac-toe"
  scan_on_push    = true

  tags = {
    Environment = "dev"
    Application = "tic-tac-toe"
  }
}

output "ecr_repository_url" {
  description = "Docker image repository URL"
  value       = module.ecr.repository_url
}
