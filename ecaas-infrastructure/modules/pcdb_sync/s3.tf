resource "aws_s3_bucket" "pcdb_s3" {
  bucket        = "epb-${var.environment}-pcdb"
  force_destroy = false
}

resource "aws_s3_bucket_public_access_block" "block_public_access" {
  bucket                  = aws_s3_bucket.pcdb_s3.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "s3_access_from_lambda" {
  bucket = aws_s3_bucket.pcdb_s3.id
  policy = data.aws_iam_policy_document.s3_access_from_lambda.json
}

data "aws_iam_policy_document" "s3_access_from_lambda" {
  statement {
    sid    = "AllowPcdbLambdaReadWrite"
    effect = "Allow"
    principals {
      identifiers = [aws_iam_role.pcdb_sync_lambda_role.arn]
      type        = "AWS"
    }
    actions = [
      "s3:DeleteObject",
      "s3:GetObject",
      "s3:ListBucket",
      "s3:PutObject",
    ]
    resources = [
      aws_s3_bucket.pcdb_s3.arn,
      "${aws_s3_bucket.pcdb_s3.arn}/*"
    ]
  }
}

resource "aws_s3_bucket" "pcdb_non_sensitive" {
  bucket        = "epb-${var.environment}-pcdb-non-sensitive"
  force_destroy = false
}

resource "aws_s3_bucket_versioning" "pcdb_non_sensitive" {
  bucket = aws_s3_bucket.pcdb_non_sensitive.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "pcdb_non_sensitive" {
  bucket                  = aws_s3_bucket.pcdb_non_sensitive.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "pcdb_non_sensitive" {
  bucket = aws_s3_bucket.pcdb_non_sensitive.id
  policy = data.aws_iam_policy_document.pcdb_non_sensitive.json
}

data "aws_iam_policy_document" "pcdb_non_sensitive" {
  statement {
    sid    = "AllowPcdbLambdaWrite"
    effect = "Allow"
    principals {
      identifiers = [aws_iam_role.pcdb_sync_lambda_role.arn]
      type        = "AWS"
    }
    actions = [
      "s3:PutObject",
    ]
    resources = [
      "${aws_s3_bucket.pcdb_non_sensitive.arn}/${var.non_sensitive_object_key}"
    ]
  }
}
