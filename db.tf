

resource "aws_db_parameter_group" "wordpress_mariadb_params" {
  name   = "wordpress-mariadb-params"
  family = "mariadb11.8"

  parameter {
    name  = "require_secure_transport"
    value = "0"
  }
}


resource "aws_db_instance" "wordpress_db" {
  identifier = "wordpress-db"

  engine         = "mariadb"
  engine_version = "11.8.5"

  instance_class    = "db.t3.micro"
  allocated_storage = 20

  db_name  = var.database_name
  username = var.database_user
  password = var.database_pass

  db_subnet_group_name   = aws_db_subnet_group.wordpress_db_subnet.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]

  parameter_group_name = aws_db_parameter_group.wordpress_mariadb_params.name

  publicly_accessible = false
  skip_final_snapshot = true

  tags = {
    Name = "Database Instance"
  }
}

