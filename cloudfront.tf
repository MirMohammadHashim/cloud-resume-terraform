# Creates OAC to securely connect CloudFront with private S3.
resource "aws_cloudfront_origin_access_control" "site" {
  name                              = "${var.project}-${var.environment}-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# Creates CloudFront distribution to deliver website content.
resource "aws_cloudfront_distribution" "site" {
  enabled             = true
  default_root_object = "index.html"

  # Defines S3 as the origin (source of website files).
  origin {
    domain_name              = aws_s3_bucket.site.bucket_regional_domain_name
    origin_id                = "s3-site"
    origin_access_control_id = aws_cloudfront_origin_access_control.site.id
  }

  # Defines how CloudFront handles visitor requests.
  default_cache_behavior {
    target_origin_id       = "s3-site"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]

    # AWS managed CachingOptimized policy.
    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  }

  # Allows visitors from all countries.
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # Uses CloudFront's default SSL certificate for HTTPS.
  viewer_certificate {
    cloudfront_default_certificate = true
  }
}

# Creates permission allowing our CloudFront distribution to read S3 files.
data "aws_iam_policy_document" "site" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.site.arn}/*"]

    # Allows CloudFront service to access S3.
    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    # Allows only our specific CloudFront distribution.
    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.site.arn]
    }
  }
}

# Attaches the permission policy to our S3 bucket.
resource "aws_s3_bucket_policy" "site" {
  bucket = aws_s3_bucket.site.id
  policy = data.aws_iam_policy_document.site.json
}

# Displays the CloudFront website URL after deployment.
output "site_url" {
  value = "https://${aws_cloudfront_distribution.site.domain_name}"
}