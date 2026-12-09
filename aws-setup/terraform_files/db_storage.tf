resource "aws_s3_bucket" "cloudfront_origin_bucket" {
  bucket = "cloudfront-origin-bucket"
}

resource "aws_s3_bucket_public_access_block" "example" {
  bucket = aws_s3_bucket.cloudfront_origin_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket" "api_trail_logs" {
  bucket = "api-logs-bucket"
}

resource "aws_s3_bucket_public_access_block" "example" {
  bucket = aws_s3_bucket.api_trail_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket" "lb_logs" {
  bucket = "alb-logs-storage"
}
resource "aws_s3_bucket_public_access_block" "example" {
  bucket = aws_s3_bucket.lb_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


resource "aws_db_instance" "db_instance" {
  identifier            = "atlas-db"
  allocated_storage     = 5
  max_allocated_storage = 15
  engine                = "mysql"
  engine_version        = "8.0"
  instance_class        = "db.t3.micro"
  parameter_group_name  = "default.mysql.0"

  enabled_cloudwatch_logs_exports = ["audit", "error", "general", "slowquery"]

  db_name                     = "mydb"
  username                    = "db-admin"
  password                    = aws_secretsmanager_secret_version.db_secret_password.secret_string
  manage_master_user_password = true # Ensure the password is managed by AWS Secrets Manager
  skip_final_snapshot         = true
  db_subnet_group_name        = aws_db_subnet_group.db_subnet_group.id
  vpc_security_group_ids      = [aws_subnet.private_subnet.id]

  deletion_protection = false
}
