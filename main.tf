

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
}

resource "aws_subnet" "private" {
  vpc_id     = aws_vpc.practice_vpc.id
  cidr_block = var.private_subnet_cidr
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

}
