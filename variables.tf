# region variable
variable "aws_region_name" {}
# ami id which is os image id
variable "aws_ami_id" {}
# size of vm
variable "vm_size" {}
# key name to login into vm we gonna be lanching
variable "login_key_name" {}
# vm name
variable "vm_name" {}
# vpc variable
variable "vpc_existing_id" {}

