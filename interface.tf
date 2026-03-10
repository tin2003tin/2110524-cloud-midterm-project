resource "aws_network_interface" "app_public_eni" {
  subnet_id       = aws_subnet.app_inet_subnet.id
  security_groups = [aws_security_group.app_sg.id]
}

resource "aws_network_interface" "app_private_eni" {
  subnet_id       = aws_subnet.app_db_subnet_a.id
  security_groups = [aws_security_group.app_sg.id]
}
