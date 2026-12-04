provider "aws" {
  region = var.aws_region

  s3_use_path_style = var.aws_endpoint != ""

  skip_credentials_validation = var.aws_endpoint != ""
  skip_metadata_api_check     = var.aws_endpoint != ""
  skip_requesting_account_id  = var.aws_endpoint != ""

  dynamic "endpoints" {
    for_each = var.aws_endpoint == "" ? [] : [var.aws_endpoint]

    content {
      s3 = endpoints.value
    }
  }

  default_tags {
    tags = merge(var.additional_tags, {
      project     = "infra-history"
      environment = var.environment
      managed_by  = "terraform"
    })
  }
}

resource "aws_s3_bucket" "infrastructure_history" {
  bucket = var.bucket_name

  lifecycle {
    prevent_destroy = false
  }

  tags = {
    purpose = "infrastructure-history"
  }
}

resource "aws_s3_bucket_public_access_block" "infrastructure_history" {
  bucket = aws_s3_bucket.infrastructure_history.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "infrastructure_history" {
  bucket = aws_s3_bucket.infrastructure_history.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "infrastructure_history" {
  bucket = aws_s3_bucket.infrastructure_history.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "infrastructure_history" {
  bucket = aws_s3_bucket.infrastructure_history.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }

    bucket_key_enabled = true
  }
}
