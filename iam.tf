resource "aws_iam_user" "wordpress_s3_user" {
  name = "wordpress-s3-user"
}

resource "aws_iam_access_key" "wordpress_s3_key" {
  user = aws_iam_user.wordpress_s3_user.name
}

resource "aws_key_pair" "cloud_wordpress_key" {
  key_name   = var.ssh_public_key_name
  public_key = var.ssh_public_key
}