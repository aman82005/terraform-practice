
variable "vpc_cidr_block" {
  description = "cidr block for the custom vpc"

}

variable "private_subnet_cidr" {
  description = "cidr range for private subnet "

}
variable "public_subnet_cidr" {
  description = "cidr range for public subnet"
}
variable "public_subnet2_cidr" {

}
variable "internet_cidr" {
  description = "cidr for internet traffic"
}
