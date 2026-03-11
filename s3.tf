resource "aws_s3_bucket" "wordpress_media" {
  bucket = var.bucket_name
  force_destroy = true
  
  tags = {
    Name = "S3 Bucket"
  }
}

resource "aws_s3_bucket_ownership_controls" "ownership" {
  bucket = aws_s3_bucket.wordpress_media.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_public_access_block" "wordpress_media_public_access" {
  bucket = aws_s3_bucket.wordpress_media.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}


resource "aws_s3_bucket_policy" "wordpress_public_policy" {
  bucket = aws_s3_bucket.wordpress_media.id

  depends_on = [
    aws_s3_bucket_public_access_block.wordpress_media_public_access
  ]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [

      {
        Sid = "PublicRead"
        Effect = "Allow"
        Principal = "*"
        Action = ["s3:GetObject"]
        Resource = "${aws_s3_bucket.wordpress_media.arn}/*"
      },

      {
        Sid = "WordPressS3Access"
        Effect = "Allow"
        Principal = {
          AWS = aws_iam_user.wordpress_s3_user.arn
        }
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          "${aws_s3_bucket.wordpress_media.arn}",
          "${aws_s3_bucket.wordpress_media.arn}/*"
        ]
      }

    ]
  })
}
