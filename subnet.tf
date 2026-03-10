resource "aws_subnet" "app_inet_subnet" {
  vpc_id                  = aws_vpc.wordpress_vpc.id
  cidr_block              = "172.16.0.0/24"
  map_public_ip_on_launch = true
  availability_zone       = var.availability_zone_a

  tags = {
    Name = "Public subnet App-Inet"
  }
}

resource "aws_subnet" "app_db_subnet_a" {
  vpc_id            = aws_vpc.wordpress_vpc.id
  cidr_block        = "172.16.1.0/24"
  availability_zone = var.availability_zone_a

  tags = {
    Name = "Private subnet App-DB A"
  }
}

resource "aws_subnet" "app_db_subnet_b" {
  vpc_id            = aws_vpc.wordpress_vpc.id
  cidr_block        = "172.16.2.0/24"
  availability_zone = var.availability_zone_b

  tags = {
    Name = "Private subnet App-DB B"
  }
}

resource "aws_db_subnet_group" "wordpress_db_subnet" {
  name = "wordpress-db-subnet"

  subnet_ids = [
    aws_subnet.app_db_subnet_a.id,
    aws_subnet.app_db_subnet_b.id
  ]

   tags = {
    Name = "Private subnet App-DB B"
  }
}