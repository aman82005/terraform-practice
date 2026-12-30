output "account_id" {
  value = data.aws_caller_identity.current_aws_user.account_id
}
output "vpc_id" {
  value = module.networking.vpc_id
}


output "public_subnet_id" {
  value = module.networking.public_subnet_id
}
output "private_subnet_id" {
  value = module.networking.private_subnet_id
}

output "ami_id" {
  value = data.aws_ami.ubuntu.id

}

output "public_ip" {
  value = aws_instance.public-ec2.public_ip
}
output "public_subnet2_id" {
  value = module.networking.public2_subnet_id
}

output "alb_dns_name" {
  description = "Application Load Balancer DNS"
  value       = aws_lb.practice_alb.dns_name
}
output "target_group_arn" {
  description = "ARN of the application load balancer target group"
  value       = aws_alb_target_group.practice_tg.arn
}
