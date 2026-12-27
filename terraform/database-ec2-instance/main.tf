## DB EC2 Instances
resource "aws_instance" "instances" {
  for_each               = var.components
  ami                    = var.ami
  instance_type          = var.instance_type
  vpc_security_group_ids = var.vpc_security_group_id

  tags = {
    Name = each.key
  }
}

## Route53 DNS Records
resource "aws_route53_record" "a-records" {
  for_each        = var.components
  zone_id         = var.zone_id
  name            = "${each.key}-dev"
  type            = "A"
  ttl             = 30
  allow_overwrite = true
  records         = [aws_instance.instances[each.key].private_ip]
}

## Ansible Configuration
resource "null_resource" "ansible" {

  for_each = var.components

  depends_on = [
    aws_instance.instances,
    aws_route53_record.a-records
  ]

  triggers = {
    instance_id = aws_instance.instances[each.key].id
  }

  provisioner "remote-exec" {
    connection {
      type     = "ssh"
      user     = "ec2-user"
      password = "DevOps321"
      host     = aws_instance.instances[each.key].private_ip
      timeout  = "5m"
    }

    inline = [
      "set -e",

      "sudo dnf install python3.13-pip -y",

      "sudo pip3.11 install ansible",

      "ansible-pull -i localhost, -U https://github.com/raghudevopsb87/roboshop-ansible-templates.git main.yml -e component=${each.key} -e env=dev",

      # RabbitMQ - Start and Enable
      "if [ '${each.key}' = 'rabbitmq' ]; then sudo systemctl enable --now rabbitmq-server; fi",

      # RabbitMQ - Verify Service Status
      "if [ '${each.key}' = 'rabbitmq' ]; then sudo systemctl is-active rabbitmq-server; fi",

      # RabbitMQ - Verify Automatic Startup
      "if [ '${each.key}' = 'rabbitmq' ]; then sudo systemctl is-enabled rabbitmq-server; fi",

      # RabbitMQ - Wait for Startup
      "if [ '${each.key}' = 'rabbitmq' ]; then sudo rabbitmqctl await_startup; fi",

      # RabbitMQ - Validate Port Connectivity
      "if [ '${each.key}' = 'rabbitmq' ]; then sudo rabbitmq-diagnostics -q check_port_connectivity; fi",

      "echo '${each.key} provisioning completed successfully'"
    ]
  }
}