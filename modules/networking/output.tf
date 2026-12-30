output "vpc_id" {
  value = aws_vpc.practice_vpc.id
}


output "public_subnet_id" {
  value = aws_subnet.public.id
}
output "private_subnet_id" {
  value = aws_subnet.private.id
}


output "public2_subnet_id" {
  value = aws_subnet.public2.id
}
