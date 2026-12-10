variable "ci_account_id" {
  type = string
}

variable "deployable_lambda_arns" {
  type = list(string)
}

variable "front_end_s3_arn" {
  type = string
}

variable "brel_pdf_generator_kms_key_arn" {
  type        = string
  description = "ARN of the KMS key used by the BREL PDF generator module"
}

variable "brel_lambda_assets_s3_arn" {
  type = string
}

variable "chromium_layer_arn" {
  type = string
}