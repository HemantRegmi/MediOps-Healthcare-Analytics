provider "aws" {
  region = "ap-south-1"
}

# Fetch latest Ubuntu 22.04 AMI
data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical
}

resource "aws_security_group" "hadoop_sg" {
  name        = "hadoop_security_group"
  description = "Allow SSH and Hadoop/Hive/PDI ports"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Hadoop UI
  ingress {
    from_port   = 9870
    to_port     = 9870
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # YARN UI
  ingress {
    from_port   = 8088
    to_port     = 8088
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Hive
  ingress {
    from_port   = 10000
    to_port     = 10000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  # Outbound internet access
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# --- Auto-Generate SSH Key ---
resource "tls_private_key" "generated" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "generated_key" {
  key_name   = "healthcare-key"
  public_key = tls_private_key.generated.public_key_openssh
}

resource "local_file" "private_key" {
  content  = tls_private_key.generated.private_key_pem
  filename = "${path.module}/healthcare-key.pem"
  file_permission = "0400"
}

resource "aws_instance" "hadoop_master" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "c7i-flex.large" 
  key_name      = aws_key_pair.generated_key.key_name
  security_groups = [aws_security_group.hadoop_sg.name]

  tags = {
    Name = "Hadoop-Hive-PDI-Master"
  }

  root_block_device {
    volume_size = 30 # GB
    volume_type = "gp3"
  }
}

output "instance_ip" {
  value = aws_instance.hadoop_master.public_ip
}

output "ssh_connect_command" {
  value = "ssh -i healthcare-key.pem ubuntu@${aws_instance.hadoop_master.public_ip}"
}
