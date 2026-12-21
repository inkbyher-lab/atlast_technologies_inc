resource "aws_network_acl" "acl" {
  subnet_ids = [aws_subnet.public_subnet.id]
  vpc_id     = aws_vpc.mainvpc.id

  egress {
    rule_no    = 100
    from_port  = 1024
    to_port    = 65535
    cidr_block = "0.0.0.0/0"
    action     = "Allow"
    protocol   = "tcp"
  }

  ingress {
    rule_no    = 100
    from_port  = 80
    to_port    = 80
    protocol   = -1
    action     = "Allow"
    cidr_block = "0.0.0.0/0"
  }

  tags = {
    name = "security"
  }
}

resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.mainvpc.id
  # no rules defined, to block all default traffic

  tags = {
    name = "security"
  }
}

resource "aws_security_group" "web_sg" {
  name        = "WEB-SG"
  description = "web security group, allowing HTTP and HTTPS"
  vpc_id      = aws_vpc.mainvpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    name = "security"
  }
}

resource "aws_security_group" "lb_sg" {
  name        = "ALB-SG"
  description = "load balancer security group, allowing HTTP and HTTPS "
  vpc_id      = aws_vpc.mainvpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    name = "security"
  }
}

resource "aws_security_group" "db_sg" {
  name        = "DB-SG"
  description = "database security group, only allowing access by the website"
  vpc_id      = aws_vpc.mainvpc.id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id]
  }

  egress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id]
  }

  tags = {
    name = "security"
  }
}


resource "aws_wafv2_web_acl" "web_acl" {
  name        = "web-acl-rate-limiting-rule"
  description = "CloudFront rate limiting statement."
  scope       = "CLOUDFRONT"

  default_action {
    allow {}
  }

  rule {
    name     = "rule-1"
    priority = 1

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = 1000
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "web-acl-rule-metric-name"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true # for visibility
    metric_name                = "web-acl-metric-name"
    sampled_requests_enabled   = true # helpful for debugging
  }

  tags = {
    name = "security"
  }
}

resource "aws_cloudtrail" "api_trail" {
  name                          = "api-trail"
  s3_bucket_name                = aws_s3_bucket.api_trail_logs.bucket
  enable_logging                = true
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_log_file_validation    = true

  tags = {
    name = "security"
  }
}

resource "random_password" "db_password" {
  special = true
  length  = 30
}

resource "aws_secretsmanager_secret" "db_secret" {
  name                    = "dev/credentials/database-password"
  kms_key_id              = aws_kms_key.production_key.id
  recovery_window_in_days = 0

  tags = {
    name = "security"
  }
}

resource "aws_secretsmanager_secret_version" "db_secret_password" {
  secret_id = aws_secretsmanager_secret.db_secret.id

  secret_string = jsonencode({
    username = "admin"
    password = random_password.db_password.result
  })
}

resource "aws_kms_key" "production_key" {
  deletion_window_in_days = 7
  description             = "1 CMK (customer managed key) is enough for all encryption I need for this project"

  tags = {
    name = "security"
  }
}
