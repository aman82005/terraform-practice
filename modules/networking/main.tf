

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



resource "aws_subnet" "public" {
  vpc_id            = aws_vpc.practice_vpc.id
  cidr_block        = var.public_subnet_cidr
  availability_zone = "ap-south-1a"
}

resource "aws_subnet" "private" {
  vpc_id     = aws_vpc.practice_vpc.id
  cidr_block = var.private_subnet_cidr
}
resource "aws_subnet" "public2" {
  vpc_id            = aws_vpc.practice_vpc.id
  cidr_block        = var.public_subnet2_cidr
  availability_zone = "ap-south-1b"
}





resource "aws_route_table_association" "public_assoc2" {
  subnet_id      = aws_subnet.public2.id
  route_table_id = aws_route_table.public_rt.id
}
