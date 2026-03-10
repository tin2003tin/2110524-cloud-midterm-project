
resource "aws_route" "public_internet_route" {
  route_table_id         = aws_route_table.public_route_table.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.wordpress_igw.id
}

resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.wordpress_vpc.id
}

resource "aws_route_table" "private_route_table" {
  vpc_id = aws_vpc.wordpress_vpc.id
}

# Public subnet association
resource "aws_route_table_association" "app_inet_rta" {
  subnet_id      = aws_subnet.app_inet_subnet.id
  route_table_id = aws_route_table.public_route_table.id
}

# Private subnet A association
resource "aws_route_table_association" "app_db_a_rta" {
  subnet_id      = aws_subnet.app_db_subnet_a.id
  route_table_id = aws_route_table.private_route_table.id
}

# Private subnet B association
resource "aws_route_table_association" "app_db_b_rta" {
  subnet_id      = aws_subnet.app_db_subnet_b.id
  route_table_id = aws_route_table.private_route_table.id
}
