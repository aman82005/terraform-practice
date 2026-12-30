






resource "aws_security_group" "public_sg" {
  name   = "practice public ec2 sg"
  vpc_id = var.vpc_id
  ingress {
    description = "to allow ssh traffic"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description     = "to allow http traffic "
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]

  }
  egress {
    description = "allow outbond traffic from ec2"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

}

resource "aws_security_group" "alb_sg" {
  name        = "alb_sg"
  description = "secuirty group for load balancer"
  vpc_id      = var.vpc_id
  ingress {
    description = "inbound rule from internet to port 80"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    description = "outbond rule to public subnet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
cidr_blocks = [var.vpc_cidr_block]
  }
}
