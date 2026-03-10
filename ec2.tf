# data "aws_ami" "ubuntu" {
#   most_recent = true
#   owners      = ["099720109477"]

#   filter {
#     name   = "name"
#     values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
#   }
# }

resource "aws_instance" "wordpress_app" {
  ami           = var.ami
  instance_type = var.instance_type
  key_name      = aws_key_pair.cloud_wordpress_key.key_name

  network_interface {
    network_interface_id = aws_network_interface.app_public_eni.id
    device_index         = 0
  }

  network_interface {
    network_interface_id = aws_network_interface.app_private_eni.id
    device_index         = 1
  }

  user_data = templatefile("${path.module}/wordpress_setup.sh", {
    db_host       = aws_db_instance.wordpress_db.address
    db_name       = var.database_name
    db_user       = var.database_user
    db_pass       = var.database_pass
    admin_user    = var.admin_user
    admin_pass    = var.admin_pass
    s3_access_key = aws_iam_access_key.wordpress_s3_key.id
    s3_secret_key = aws_iam_access_key.wordpress_s3_key.secret
    s3_bucket     = aws_s3_bucket.wordpress_media.bucket
    s3_region     = var.region
    public_ip     = aws_eip.wordpress_eip.public_ip
  })

  user_data_replace_on_change = true
  
  tags = {
    Name = "WordPress Instance"
  }

  depends_on = [aws_db_instance.wordpress_db]
}
