resource "aws_eip" "wordpress_eip" {
  domain = "vpc"
}

resource "aws_eip_association" "wordpress_eip_assoc" {
  allocation_id = aws_eip.wordpress_eip.id
  network_interface_id = aws_network_interface.app_public_eni.id
}
