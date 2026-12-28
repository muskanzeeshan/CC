resource "aws_key_pair" "webserver_key" {
  key_name   = "${var.env_prefix}-${var.instance_name}-key"
  public_key = file(pathexpand(var.public_key))

  tags = merge(var.common_tags, {
    Name = "${var.env_prefix}-${var.instance_name}-key"
  })
}

resource "aws_instance" "webserver" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  availability_zone           = var.availability_zone
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [var.security_group_id]
  associate_public_ip_address = true
  key_name                    = aws_key_pair.webserver_key.key_name

  user_data = templatefile("${path.root}/${var.script_path}", {
    server_name = var.instance_name
    server_role = var.instance_name == "nginx" ? "Nginx Reverse Proxy" : "Apache Backend"
  })

  metadata_options {
    http_tokens = "required"
  }

  tags = merge(var.common_tags, {
    Name = "${var.env_prefix}-${var.instance_name}-${var.instance_suffix}"
  })
}
