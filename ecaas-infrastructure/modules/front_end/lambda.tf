data "archive_file" "aws_lambda_placeholder_archive" {
  type        = "zip"
  source_file = "bootstrap"
  output_path = "bootstrap.zip"
}

resource "aws_lambda_function" "front_end_lambda" {
  filename      = data.archive_file.aws_lambda_placeholder_archive.output_path
  function_name = "front-end-lambda"
  role          = aws_iam_role.front_end_lambda_role.arn
  handler       = "index.handler"
  runtime       = "nodejs26.x"
  architectures = ["arm64"]
  timeout       = 30
  memory_size   = 1024

  environment {
    variables = {
      APP_BASE_URL                    = "https://${var.domain_name}"
      NUXT_APP_CDN_URL                = "https://${var.domain_name}/static"
      NUXT_OAUTH_COGNITO_REDIRECT_URL = "https://${var.domain_name}/auth/cognito"
      ECAAS_AUTH_API_URL              = var.ecaas_auth_url
      ECAAS_API_URL                   = var.ecaas_api_url
      COGNITO_USER_POOL_ID            = var.cognito_user_pool_id
      NUXT_SESSION_PASSWORD           = var.nuxt_session_password
      NUXT_REDIS_ENDPOINT             = aws_elasticache_serverless_cache.elasticache_with_valkey.endpoint[0].address
      NUXT_REDIS_PORT                 = aws_elasticache_serverless_cache.elasticache_with_valkey.endpoint[0].port
      NUXT_REDIS_PASSWORD             = random_password.lambda_user_password.result
      NUXT_REDIS_USERNAME             = aws_elasticache_user.lambda_valkey_user.user_name
      SENTRY_AUTH_TOKEN               = var.sentry_auth_token
      NUXT_PUBLIC_SENTRY_DSN          = var.sentry_dsn
      SENTRY_DSN                      = var.sentry_dsn
      NUXT_PUBLIC_ENVIRONMENT         = var.environment
      NODE_OPTIONS                    = "--import ./sentry.server.config.mjs"
      NUXT_PUBLIC_GTAG_ID             = var.gtag_id
      BREL_DOWNLOAD_SECRET            = var.brel_download_secret
      GOV_NOTIFY_API_KEY              = var.gov_notify_api_key
      GOV_NOTIFY_TEMPLATE_DESIGN_ID   = var.gov_notify_template_design_id
      GOV_NOTIFY_TEMPLATE_BUILD_ID    = var.gov_notify_template_build_id
      PDF_STORAGE_BUCKET              = var.brel_pdf_storage_bucket_name
    }
  }

  tracing_config {
    mode = var.tracing_config_mode
  }

  layers = [
    "arn:aws:lambda:eu-west-2:133256977650:layer:AWS-Parameters-and-Secrets-Lambda-Extension-Arm64:12",
  ]
}

resource "aws_cloudwatch_log_group" "front_end_lambda_log_group" {
  name              = "/aws/lambda/${aws_lambda_function.front_end_lambda.function_name}"
  retention_in_days = var.log_group_retention_in_days
}

data "aws_iam_policy_document" "front_end_parameter_store_policy" {
  statement {
    effect = "Allow"

    actions = [
      "ssm:GetParameter",
      "kms:Decrypt"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_policy" "lambda_parameter_store" {
  name        = "lambda_parameter_store"
  path        = "/"
  description = "IAM policy for accessing parameter store from a lambda"
  policy      = data.aws_iam_policy_document.front_end_parameter_store_policy.json
}

resource "aws_iam_role_policy_attachment" "lambda_parameter_store" {
  role       = aws_iam_role.front_end_lambda_role.name
  policy_arn = aws_iam_policy.lambda_parameter_store.arn
}

resource "aws_iam_role" "front_end_lambda_role" {
  name               = "front-end-lambda-role"
  assume_role_policy = data.aws_iam_policy_document.front_end_assume_role_lambda.json
}

data "aws_iam_policy_document" "front_end_assume_role_lambda" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

data "aws_iam_policy_document" "front_end_lambda_logging" {
  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = ["arn:aws:logs:*:*:*"]
  }
}

resource "aws_iam_policy" "front_end_lambda_logging" {
  name        = "front_end_lambda_logging"
  path        = "/"
  description = "IAM policy for logging from a lambda"
  policy      = data.aws_iam_policy_document.front_end_lambda_logging.json
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.front_end_lambda_role.name
  policy_arn = aws_iam_policy.front_end_lambda_logging.arn
}

resource "aws_lambda_permission" "api_gateway_lambda_permission" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.front_end_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.ecaas_frontend.execution_arn}/*/*"
}

data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "lambda_elasticache_policy" {
  statement {
    effect = "Allow"

    actions = [
      "elasticache:Connect"
    ]

    resources = [
      "arn:aws:elasticache:${var.region}:${data.aws_caller_identity.current.account_id}:serverlesscache:elasticache-with-valkey",
      "arn:aws:elasticache:${var.region}:${data.aws_caller_identity.current.account_id}:serverlesscache:lambda-valkey-user"

    ]
  }
}

resource "aws_iam_policy" "lambda_elasticache_policy" {
  name        = "lambda-elasticache-policy"
  description = "IAM policy for lambda to access ElastiCache"
  policy      = data.aws_iam_policy_document.lambda_elasticache_policy.json
}

resource "aws_iam_role_policy_attachment" "lambda_elasticache" {
  role       = aws_iam_role.front_end_lambda_role.name
  policy_arn = aws_iam_policy.lambda_elasticache_policy.arn
}

resource "aws_iam_role_policy_attachment" "lambda_vpc_access" {
  role       = aws_iam_role.front_end_lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

data "aws_iam_policy_document" "lambda_dynamo_policy_document" {
  statement {
    actions = [
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:UpdateItem"
    ]
    resources = [
      aws_dynamodb_table.user_sessions_table.arn
    ]
  }

  statement {
    actions = [
      "dynamodb:Query",
      "dynamodb:GetItem",
      "dynamodb:BatchGetItem"
    ]
    resources = [
      var.products_table_arn,
      "${var.products_table_arn}/index/*"
    ]
  }
}
resource "aws_iam_policy" "dynamodb_lambda_policy" {
  name        = "dynamodb-lambda-policy"
  description = "This policy will be used by the lambda to write/read data from DynamoDB"
  policy      = data.aws_iam_policy_document.lambda_dynamo_policy_document.json
}

resource "aws_iam_role_policy_attachment" "lambda_policy" {
  role       = aws_iam_role.front_end_lambda_role.name
  policy_arn = aws_iam_policy.dynamodb_lambda_policy.arn
}

data "aws_iam_policy_document" "lambda_brel_report_policy" {
  statement {
    effect = "Allow"

    actions = [
      "lambda:InvokeFunction"
    ]

    resources = [
      "arn:aws:lambda:${var.region}:${data.aws_caller_identity.current.account_id}:function:brel-pdf-generator-lambda"
    ]
  }

  statement {
    effect = "Allow"

    actions = [
      "s3:GetObject"
    ]

    resources = [
      "${var.brel_pdf_storage_bucket_arn}/*"
    ]
  }
}

resource "aws_iam_policy" "lambda_brel_report_policy" {
  name        = "lambda-brel-report-policy"
  description = "IAM policy for front-end-lambda to invoke BREL PDF generator Lambda and sign S3 PDF downloads"
  policy      = data.aws_iam_policy_document.lambda_brel_report_policy.json
}

resource "aws_iam_role_policy_attachment" "lambda_brel_report" {
  role       = aws_iam_role.front_end_lambda_role.name
  policy_arn = aws_iam_policy.lambda_brel_report_policy.arn
}
