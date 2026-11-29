resource "aws_s3_bucket" "cloudfront_origin_bucket" {
  bucket = "cloudfront-origin-bucket"
}

resource "aws_s3_bucket" "api_trail_logs" {
  bucket = "api-logs-bucket"
}

resource "aws_s3_bucket" "lb_logs" {
  bucket = "alb-logs-storage"
}


resource "aws_db_instance" "db_instance" {
  identifier            = "atlas-db"
  allocated_storage     = 5
  max_allocated_storage = 15
  engine                = "mysql"
  engine_version        = "8.0"
  instance_class        = "db.t3.micro"
  parameter_group_name  = "default.mysql.0"

  db_name  = "mydb"
  username = "db-admin"
  password = aws_secretsmanager_secret_version.db_secret_password.secret_string
  # username and password not to be hardcoded.

  skip_final_snapshot      = true
  final_snapshot_identfier = "prod-db-final-snapshot"

  subnet_group_id        = aws_db_subnet_group.db_subnet_group.id
  vpc_security_group_ids = [aws_subnet.private_subnet.id]

  deletion_protection = false
}
