resource "aws_iam_user" "wordpress_s3_user" {
  name = "wordpress-s3-user"
}

resource "aws_iam_user_policy_attachment" "wordpress_s3_full_access" {
  user       = aws_iam_user.wordpress_s3_user.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}
resource "aws_iam_access_key" "wordpress_s3_key" {
  user = aws_iam_user.wordpress_s3_user.name
}

resource "aws_key_pair" "cloud_wordpress_key" {
  key_name   = "Cloud Public Key"
  public_key = var.ssh_public_key_1
}
