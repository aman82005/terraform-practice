output "account_id" {
  value = data.aws_caller_identity.current_aws_user.account_id
}
output "vpc_id" {
  value = aws_vpc.practice_vpc.id
}


output "public_subnet_id" {
  value = aws_subnet.public.id
}
output "private_subnet_id" {
  value = aws_subnet.private.id
}

output "ami_id" {
  value = data.aws_ami.ubuntu.id

}

output "public_ip" {
  value = aws_instance.public-ec2.public_ip
}
output "public_subnet2_id" {
value = aws_subnet.public2.id 
}

output "alb_dns_name" {
  description = "Application Load Balancer DNS"
  value       = aws_lb.practice_alb.dns_name
}
