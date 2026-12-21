resource "aws_lb" "mainlb" {
  name               = "website-lb"
  load_balancer_type = "application"
  security_groups    = [aws_security_group.lb_sg.id]
  subnets            = [aws_subnet.public_subnet.id]
  internal           = false

  access_logs {
    bucket  = aws_s3_bucket.lb_logs.id
    enabled = true
  }

  tags = {
    name = "compute"
  }
}

resource "aws_lb_target_group" "target_group" {
  name     = "web-tg"
  vpc_id   = aws_vpc.mainvpc.id
  protocol = "HTTP"
  port     = 80

  health_check {
    path                = "/"
    protocol            = "HTTP"
    unhealthy_threshold = 2
    healthy_threshold   = 2
  }

  tags = {
    name = "compute"
  }
}

resource "aws_lb_listener" "lb_listener" {
  protocol          = "HTTP"
  port              = 80
  load_balancer_arn = aws_lb.mainlb.arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.target_group.arn
  }

  tags = {
    name = "compute"
  }
}


resource "aws_cloudfront_origin_access_control" "s3" {
  name                              = "default-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "minimal_distribution" {
  origin {
    domain_name              = aws_s3_bucket.cloudfront_origin_bucket.bucket_regional_domain_name
    origin_id                = "s3"
    origin_access_control_id = aws_cloudfront_origin_access_control.s3.id
  }

  default_cache_behavior {
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = "s3"
    cache_policy_id        = data.aws_cloudfront_cache_policy.cache_policy.id
    viewer_protocol_policy = "redirect-to-https"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  enabled = true

  tags = {
    name = "network"
  }
}
