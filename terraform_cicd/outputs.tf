
output "instance_id" {
  value = aws_instance.ec2.id
}

output "public_instance_id" {
  value = aws_instance.ec2.public_ip
}

