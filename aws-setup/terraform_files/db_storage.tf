resource "random_id" "bucket_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "cloudfront_origin_bucket" {
  bucket = "cloudfront-origin-${random_id.bucket_suffix.hex}"

  tags = {
    name = "storage"
  }
}
resource "aws_s3_bucket_public_access_block" "cfn_origin_acl" {
  bucket = aws_s3_bucket.cloudfront_origin_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket" "api_trail_logs" {
  bucket = "api-logs-${random_id.bucket_suffix.hex}"

  tags = {
    name = "storage"
  }
}

resource "aws_s3_bucket_public_access_block" "api_trail_logs_acl" {
  bucket = aws_s3_bucket.api_trail_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket" "lb_logs" {
  bucket = "alb-logs-${random_id.bucket_suffix.hex}"

  tags = {
    name = "storage"
  }
}
resource "aws_s3_bucket_public_access_block" "lb_logs_acl" {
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

  db_name  = "mydb"
  username = "db-admin"
  password = aws_secretsmanager_secret_version.db_secret_password.secret_string
  #  manage_master_user_password = true # Ensure the password is managed by AWS Secrets Manager
  skip_final_snapshot    = true
  db_subnet_group_name   = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids = [aws_subnet.private_subnet.id]

  deletion_protection = false

  tags = {
    name = "database"
  }
}
