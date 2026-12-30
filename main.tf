module "networking" {
  source              = "./modules/networking"
  vpc_cidr_block      = var.vpc_cidr_block
  public_subnet_cidr  = var.public_subnet_cidr
  public_subnet2_cidr = var.public_subnet2_cidr
  private_subnet_cidr = var.private_subnet_cidr
  internet_cidr       = var.internet_cidr
}
  

module "security" {
  source         = "./modules/security"
  vpc_id         = module.networking.vpc_id
  vpc_cidr_block = var.vpc_cidr_block
}


resource "aws_key_pair" "practice_key" {
  key_name   = var.key_name
  public_key = file(pathexpand(var.key_file_path))

}




resource "aws_instance" "public-ec2" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = module.networking.public_subnet_id
  key_name                    = aws_key_pair.practice_key.key_name
  associate_public_ip_address = true
  vpc_security_group_ids      = [module.security.public_sg_id]
  user_data                   = file("${path.module}/install.sh")
}
resource "aws_instance" "public2-ec2" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = module.networking.public2_subnet_id
  key_name                    = aws_key_pair.practice_key.key_name
  associate_public_ip_address = true
  vpc_security_group_ids      = [module.networking.public_subnet_id]
  user_data                   = file("${path.module}/install.sh")
}



resource "aws_lb" "practice_alb" {
  name               = "practice-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups = [
  module.security.alb_sg_id]

  subnets = [
    module.networking.public_subnet_id,
    module.networking.public2_subnet_id
  ]

}
resource "aws_alb_target_group" "practice_tg" {
  name        = "practice-tg"
  vpc_id      = module.networking.vpc_id
  protocol    = "HTTP"
  port        = 80
  target_type = "instance"
  health_check {
    enabled             = true
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}
resource "aws_alb_target_group_attachment" "ec2_tg_attach" {
  target_group_arn = aws_alb_target_group.practice_tg.arn
  target_id        = aws_instance.public-ec2.id
  port             = 80

}

resource "aws_alb_target_group_attachment" "ec2_tg_attach2" {
  target_group_arn = aws_alb_target_group.practice_tg.arn
  target_id        = aws_instance.public2-ec2.id


}
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.practice_alb.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_alb_target_group.practice_tg.arn
  }
}
