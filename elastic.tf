resource "aws_eip" "wordpress_eip" {
  domain = "vpc"
}

resource "aws_eip_association" "wordpress_eip_assoc" {
  allocation_id = aws_eip.wordpress_eip.id
  # instance_id   = aws_instance.wordpress_app.id
  network_interface_id = aws_network_interface.app_public_eni.id
}
