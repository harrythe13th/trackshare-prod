output "public_ip" {
  value = aws_eip.this.public_ip
}

output "ssh_command" {
  value = "ssh -i infra/keys/${var.name}.pem ubuntu@${aws_eip.this.public_ip}"
}

output "app_url" {
  value = "http://${aws_eip.this.public_ip}"
}

output "extra_ssh_public_keys" {
  value = var.extra_ssh_public_keys
}
