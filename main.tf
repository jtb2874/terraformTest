
# RSA key of size 4096 bits
resource "tls_private_key" "rsa-4096-example" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# create aws key pair and reg Public key to aws portal
resource "aws_key_pair" "deployer" {
  key_name   = var.login_key_name
  public_key = tls_private_key.rsa-4096-example.public_key_openssh
  depends_on = [tls_private_key.rsa-4096-example]
}

# store private key
resource "local_file" "jtb_keyfile" {
  content    = tls_private_key.rsa-4096-example.private_key_pem
  filename   = "${path.module}/${var.login_key_name}.pem"
  depends_on = [aws_key_pair.deployer]
}

# creating ec2 vm 
resource "aws_instance" "jtb-vm1" {
  ami           = var.aws_ami_id
  instance_type = var.vm_size
  key_name      = var.login_key_name
  depends_on    = [aws_key_pair.deployer]

  # using security group
  vpc_security_group_ids = [aws_security_group.allow_tls.id]

  # giving vm a name 
  tags = {
    Name = var.vm_name
  }
  # provisioner to install httpd software
  provisioner "remote-exec" {
    inline = [
      "sudo dnf install httpd -y",
      "sudo systemctl enable --now httpd"
    ]
  }
  # define connection
  connection {
    type        = "ssh"
    user        = "ec2-user"
    host        = self.public_ip
    timeout     = "3m"
    private_key = file("${path.module}/${var.login_key_name}.pem")
  }
}

# calling exisintg vpc
data "aws_vpc" "existing_vpc" {
  id = var.vpc_existing_id
}

# creating security group only / no new roles
resource "aws_security_group" "allow_tls" {
  name        = "allow_tls-${var.vm_name}"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = data.aws_vpc.existing_vpc.id

  tags = {
    Name = "security-${var.vm_name}"
  }
}

# Add ingress rule to security group "allow_tls" created above
resource "aws_vpc_security_group_ingress_rule" "allow_tls_ipv4" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0" # allow from everywhere
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

# Add port 22 rule to security group "allow_tls" created above
resource "aws_vpc_security_group_ingress_rule" "allow_22port_ipv4" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0" # allow from everywhere
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

# ipv4 egress
resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

# ipv6 egress
resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv6" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv6         = "::/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

locals {
  all_values = {
    # variables from variables.tf
    aws_region_name = var.aws_region_name
    aws_ami_id      = var.aws_ami_id
    vm_size         = var.vm_size
    login_key_name  = var.login_key_name
    vm_name         = var.vm_name

    # resource attributes
    value_pub_ip = aws_instance.jtb-vm1.public_ip
  }
}

resource "local_file" "outputs" {
  filename = "${path.module}/outputs.json"
  content  = jsonencode(local.all_values)
}

