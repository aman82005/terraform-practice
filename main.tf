

resource "aws_vpc" "practice_vpc" {
  cidr_block = var.vpc_cidr_block
}

resource "aws_internet_gateway_attachment" "practice_vpc_igw_attachement" {
  internet_gateway_id = aws_internet_gateway.igw.id
  vpc_id              = aws_vpc.practice_vpc.id
  depends_on = [
    aws_internet_gateway.igw
  ]
}

resource "aws_internet_gateway" "igw" {
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.practice_vpc.id
  route {
    cidr_block = var.internet_cidr
    gateway_id = aws_internet_gateway.igw.id

  }
  depends_on = [
    aws_internet_gateway_attachment.practice_vpc_igw_attachement
  ]
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public_rt.id
}
resource "aws_key_pair" "practice_key" {
  key_name   = var.key_name
  public_key = file(pathexpand(var.key_file_path))

}

resource "aws_subnet" "public" {
  vpc_id     = aws_vpc.practice_vpc.id
  cidr_block = var.public_subnet_cidr
  availability_zone = "ap-south-1a"
}

resource "aws_subnet" "private" {
  vpc_id     = aws_vpc.practice_vpc.id
  cidr_block = var.private_subnet_cidr
}
resource "aws_subnet" "public2"{
vpc_id = aws_vpc.practice_vpc.id
cidr_block = var.public_subnet2_cidr
availability_zone = "ap-south-1b"
}
resource "aws_security_group" "public_sg" {
  name   = "practice public ec2 sg"
  vpc_id = aws_vpc.practice_vpc.id
  ingress {
    description = "to allow ssh traffic"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "to allow http traffic "
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    security_groups= [aws_security_group.alb_sg.id]

  }
  egress {
	description = "allow outbond traffic from ec2"
        from_port = 0 
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
}

}

resource "aws_instance" "public-ec2" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  key_name                    = aws_key_pair.practice_key.key_name
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.public_sg.id]
  user_data = file("${path.module}/install.sh")
}
resource "aws_instance" "public2-ec2" {
ami = data.aws_ami.ubuntu.id
instance_type = var.instance_type
subnet_id = aws_subnet.public.id
key_name = aws_key_pair.practice_key.key_name
associate_public_ip_address = true 
vpc_security_group_ids = [aws_security_group.public_sg.id]
user_data = file("${path.module}/install.sh")
}

resource "aws_security_group" "alb_sg" {
name = "alb_sg"
description = "secuirty group for load balancer"
vpc_id =aws_vpc.practice_vpc.id
ingress {
description = "inbound rule from internet to port 80"
from_port = 80
to_port = 80 
protocol = "tcp"
cidr_blocks = ["0.0.0.0/0"]
}
egress {
	description = "outbond rule to public subnet"
	from_port = 80 
        to_port = 80
	protocol = "tcp"
	cidr_blocks = [var.vpc_cidr_block]
	}
}


resource "aws_lb" "practice_alb" {
    name = "practice-alb"
    internal = false
    load_balancer_type = "application"
    security_groups = [
	aws_security_group.alb_sg.id ]

    subnets = [
	aws_subnet.public.id,
        aws_subnet.public2.id
]

}
resource "aws_alb_target_group" "practice_tg" {
	name = "practice-tg"
        vpc_id = aws_vpc.practice_vpc.id
	protocol = "HTTP"
	port = 80
	target_type = "instance"
	health_check {
     enabled = true
     path = "/"
     protocol = "HTTP"
     matcher = "200"
     interval = 30
     healthy_threshold = 2
     unhealthy_threshold = 2
}
}
resource "aws_alb_target_group_attachment" "ec2_tg_attach" {
target_group_arn = aws_alb_target_group.practice_tg.arn
target_id = aws_instance.public-ec2.id 
port = 80 

}

resource "aws_alb_target_group_attachment" "ec2_tg_attach2" {
	target_group_arn = aws_alb_target_group.practice_tg.arn
        target_id = aws_instance.public2-ec2.id


}
resource "aws_lb_listener" "http" {
	load_balancer_arn = aws_lb.practice_alb.arn
	port = 80 
	protocol = "HTTP"
	default_action {
		type = "forward"
	target_group_arn =  aws_alb_target_group.practice_tg.arn
}
}
