variable "region" {
  default = "eu-west-2"
  type    = string
}

variable "ci_account_id" {
  type = string
}

variable "api_domain_name" {
  type = string
}

variable "frontend_domain_name" {
  type = string
}

variable "nuxt_session_password" {
  type      = string
  sensitive = true
}

variable "parameters" {
  description = "A map of parameter values. Keys should be a subset of the ones passed to 'parameters' module."
  type        = map(string)
  sensitive   = true
}

variable "environment" {
  type = string
}

variable "sentry_auth_token" {
  type      = string
  sensitive = true
}

variable "sentry_dsn" {
  type      = string
  sensitive = true
}

variable "gtag_id" {
  type      = string
  sensitive = true
}

variable "pcdb_export_filename" {
  type = string
}

variable "pcdb_api_url" {
  type = string
}

variable "pcdb_api_username" {
  type      = string
  sensitive = true
}

variable "pcdb_api_password" {
  type      = string
  sensitive = true
}

# TODO: Remove default once added to staging and production tfvars
variable "brel_download_secret" {
  type      = string
  sensitive = true
  default   = ""
}

# TODO: Remove default once added to staging and production tfvars
variable "gov_notify_api_key" {
  type      = string
  sensitive = true
  default   = ""
}

# TODO: Remove default once added to staging and production tfvars
variable "gov_notify_template_design_id" {
  type    = string
  default = ""
}

# TODO: Remove default once added to staging and production tfvars
variable "gov_notify_template_build_id" {
  type    = string
  default = ""
}
