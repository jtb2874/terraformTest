# vm public ip

output "public_ip_vm" {
  value = aws_instance.jtb-vm1.public_ip
}

# storing public to  a text file
resource "local_file" "public_ipstore" {
  content  = "this aws dynamic var aws_instance.jtb-vm1.public_ip gives ${aws_instance.jtb-vm1.public_ip}"
  filename = "${path.module}/ashu_vm_ip.txt"
}


# Vm current state

output "vm_state_info" {
  value = aws_instance.jtb-vm1.instance_state

}

# name of vm
output "vm_name" {
  value = aws_instance.jtb-vm1.tags

}



# # vm public IP

# output "public_ip_vm" {
#   value = aws_instance.jtb-jtb-vm1.public_ip
# }

# # vm current state

# output "vm_state_info" {
#   value = aws_instance.jtb-jtb-vm1.instance_state
# }


# output "name" {
#   value = aws_instance.jtb-jtb-vm1.public_dns
# }

