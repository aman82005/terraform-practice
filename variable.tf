
variable "aws_region" {
  description = "region in which resources will be created"
  type        = string
}

variable "vpc_cidr_block" {
  description = "cidr block for the custom vpc"

}

variable "private_subnet_cidr" {
  description = "cidr range for private subnet "

}
variable "public_subnet_cidr" {
  description = "cidr range for public subnet"
}
variable "instance_type" {
  description = "instance type"
}
variable "key_name" {
  type        = string
  description = "name of key"
}
variable "key_file_path" {
  description = "path to keyfile"
  type        = string
}
variable "public_subnet2_cidr" {

}
variable "internet_cidr" {
  description = "cidr for internet traffic"
}
