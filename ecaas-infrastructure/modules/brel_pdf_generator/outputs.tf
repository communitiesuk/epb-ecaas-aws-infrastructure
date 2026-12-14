output "brel_pdf_generator_lambda_arn" {
  value       = aws_lambda_function.brel_pdf_generator_lambda.arn
  description = "The ARN of the BREL PDF Generator Lambda"
}

# TODO: Remove alongside aws_lambda_function_url.brel_pdf_generator_lambda_url before release to production.
output "brel_pdf_generator_lambda_function_url" {
  description = "Function URL for the BREL PDF Generator Lambda"
  value       = aws_lambda_function_url.brel_pdf_generator_lambda_url.function_url
}

output "brel_pdf_generator_kms_key_arn" {
  value       = aws_kms_key.brel_pdf_generator.arn
  description = "The ARN of the KMS key for BREL PDF generator"
}

output "lambda_assets_s3_arn" {
  value = aws_s3_bucket.lambda_assets.arn
}

output "chromium_layer_arn" {
  value = aws_lambda_layer_version.chromium_layer.layer_arn
}

output "brel_pdf_storage_bucket_name" {
  value       = aws_s3_bucket.brel_pdf_storage.id
  description = "The name of the S3 bucket storing generated BREL PDFs"
}

output "brel_pdf_storage_bucket_arn" {
  value       = aws_s3_bucket.brel_pdf_storage.arn
  description = "The ARN of the S3 bucket storing generated BREL PDFs"
}