mock_provider "aws" {
  override_during = plan

  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_s3_objects" {
    defaults = {
      keys = [
        "sampleapp-origin-response.zip",
        "lambdas/token-service/release.zip",
        "sampleapp-contact-form.zip",
      ]
    }
  }

  mock_resource "aws_kms_key" {
    defaults = {
      arn    = "arn:aws:kms:us-east-1:123456789012:key/lambda"
      key_id = "lambda"
    }
  }

  mock_data "aws_s3_object" {
    defaults = {
      checksum_sha256 = "c2FtcGxlLWNoZWNrc3Vt"
      version_id      = "sample-version"
    }
  }

  mock_resource "aws_lambda_function" {
    defaults = {
      arn           = "arn:aws:lambda:us-east-1:123456789012:function:sample"
      qualified_arn = "arn:aws:lambda:us-east-1:123456789012:function:sample:1"
    }
  }

  mock_resource "aws_lambda_function_url" {
    defaults = {
      function_url = "https://example.lambda-url.us-east-1.on.aws/"
    }
  }

  mock_resource "aws_secretsmanager_secret" {
    defaults = {
      arn = "arn:aws:secretsmanager:us-east-1:123456789012:secret:sample"
    }
  }
}

mock_provider "archive" {
  mock_data "archive_file" {
    defaults = {
      output_path         = "/tmp/echo-lambda.zip"
      output_base64sha256 = "ZWNoby1oYXNo"
    }
  }
}

run "doxchange_defaults_preserve_archive_and_runtime_contract" {
  command = plan

  variables {
    app_name               = "sampleapp"
    deployment_environment = "prod"
    function_name          = "origin-response"
    source_bucket_arn      = "arn:aws:s3:::deployment-sampleapp"
    source_bucket_id       = "deployment-sampleapp"
    kms_key_policy_json    = jsonencode({ Version = "2012-10-17", Statement = [] })
  }

  assert {
    condition     = output.function_name == "sampleapp-origin-response-prod"
    error_message = "Function naming changed unexpectedly."
  }

  assert {
    condition     = aws_lambda_function.this.s3_key == "sampleapp-origin-response.zip"
    error_message = "Default deployment archive naming changed unexpectedly."
  }

  assert {
    condition     = aws_lambda_function.this.filename == null && aws_iam_policy.deployment_source_access.name == "sampleapp_origin-response_prod_lambda_deployment_s3_source_access_policy"
    error_message = "S3-backed deployments should not fall back to the echo package."
  }

  assert {
    condition     = aws_lambda_function.this.s3_bucket == "deployment-sampleapp" && aws_lambda_function.this.s3_object_version == null
    error_message = "S3-backed deployments should stay on the S3 path and leave s3_object_version unset until apply."
  }

  assert {
    condition     = aws_lambda_function.this.runtime == "nodejs22.x" && aws_lambda_function.this.timeout == 3 && aws_lambda_function.this.memory_size == 128
    error_message = "Default Lambda runtime contract changed unexpectedly."
  }

  assert {
    condition = alltrue([
      for tracing in aws_lambda_function.this.tracing_config :
      tracing.mode == "Active"
    ]) && aws_lambda_function.this.kms_key_arn == "arn:aws:kms:us-east-1:123456789012:key/lambda" && output.kms_key_arn == "arn:aws:kms:us-east-1:123456789012:key/lambda"
    error_message = "Default Lambda encryption or tracing contract changed unexpectedly."
  }

  assert {
    condition     = aws_lambda_function.this.publish == true
    error_message = "Lambda publish should default to true."
  }

  assert {
    condition     = aws_lambda_function.this.architectures == tolist(["x86_64"]) && aws_lambda_function.this.reserved_concurrent_executions == -1
    error_message = "Lambda should default to x86_64 with no reserved concurrency."
  }

  assert {
    condition     = output.role_name == "iam_for_lambda_origin-response_prod_${substr(md5("sampleapp"), 0, 8)}"
    error_message = "Lambda role naming changed unexpectedly."
  }

  assert {
    condition     = output.url == null && output.secret_arn == null && output.secret_name == null
    error_message = "Optional URL or secret outputs should stay null by default."
  }
}

run "explicit_source_key_url_and_policy_attachments_work_together" {
  command = plan

  variables {
    app_name               = "sampleapp"
    deployment_environment = "dev"
    function_name          = "token-service"
    source_bucket_arn      = "arn:aws:s3:::deployment-sampleapp"
    source_bucket_id       = "deployment-sampleapp"
    source_object_key      = "lambdas/token-service/release.zip"
    kms_key_policy_json    = jsonencode({ Version = "2012-10-17", Statement = [] })
    create_url             = true
    url_authorization_type = "AWS_IAM"
    additional_role_policy_arns = [
      "arn:aws:iam::123456789012:policy/custom-lambda-policy",
    ]
    timeout     = 60
    memory_size = 512
    publish     = false
    environment = {
      APP_ENV = "dev"
    }
  }

  assert {
    condition     = aws_lambda_function.this.s3_key == "lambdas/token-service/release.zip"
    error_message = "Explicit source object key was not honored."
  }

  assert {
    condition     = aws_lambda_function.this.timeout == 60 && aws_lambda_function.this.memory_size == 512 && aws_lambda_function.this.publish == false
    error_message = "Explicit Lambda runtime overrides were not honored."
  }

  assert {
    condition     = aws_lambda_function.this.filename == null && aws_lambda_function.this.s3_bucket == "deployment-sampleapp" && aws_lambda_function.this.s3_object_version == null
    error_message = "Explicit S3-backed deployments should keep the plan-safe S3 path without forcing local archive metadata."
  }

  assert {
    condition     = aws_lambda_function_url.this[0].authorization_type == "AWS_IAM" && output.url == "https://example.lambda-url.us-east-1.on.aws/"
    error_message = "Function URL configuration changed unexpectedly."
  }

  assert {
    condition     = aws_iam_role_policy_attachment.additional[0].policy_arn == "arn:aws:iam::123456789012:policy/custom-lambda-policy"
    error_message = "Additional IAM policy attachments changed unexpectedly."
  }
}

run "doxchange_extensions_cover_secrets_edge_trust_and_extra_s3_access" {
  command = plan

  variables {
    app_name               = "sampleapp"
    deployment_environment = "stage"
    function_name          = "contact-form"
    source_bucket_arn      = "arn:aws:s3:::deployment-sampleapp"
    source_bucket_id       = "deployment-sampleapp"
    kms_key_policy_json    = jsonencode({ Version = "2012-10-17", Statement = [] })
    create_secret          = true
    backend_user_name      = "backend-user"
    assume_role_services = [
      "lambda.amazonaws.com",
      "edgelambda.amazonaws.com",
    ]
    s3_required_access = {
      read_frontend = {
        action    = "s3:GetObject"
        resources = ["arn:aws:s3:::frontend-bucket/*"]
      }
      list_frontend = {
        action    = "s3:ListBucket"
        resources = ["arn:aws:s3:::frontend-bucket"]
      }
    }
  }

  assert {
    condition     = strcontains(local.assume_role_policy, "\"edgelambda.amazonaws.com\"")
    error_message = "Lambda@Edge trust is not present when requested."
  }

  assert {
    condition     = output.secret_name == "sampleapp-contact-form-stage-secrets" && output.secret_arn == "arn:aws:secretsmanager:us-east-1:123456789012:secret:sample"
    error_message = "Secrets Manager outputs changed unexpectedly."
  }

  assert {
    condition     = aws_secretsmanager_secret.this[0].kms_key_id == "arn:aws:kms:us-east-1:123456789012:key/lambda" && aws_kms_key.this[0].enable_key_rotation == true
    error_message = "Secret encryption should use the module-managed KMS key by default."
  }

  assert {
    condition = (
      strcontains(aws_iam_policy.lambda_secrets_access[0].policy, "\"kms:Decrypt\"") &&
      strcontains(aws_iam_policy.lambda_secrets_access[0].policy, "\"kms:DescribeKey\"")
    )
    error_message = "Lambda secret access policy must include KMS read permissions for the configured secret key."
  }

  assert {
    condition     = aws_iam_role_policy_attachment.deployment_source_access.role == output.role_name
    error_message = "S3-backed deployments should attach source access exactly once."
  }

  assert {
    condition     = aws_iam_user_policy_attachment.backend_user_secrets_access[0].user == "backend-user"
    error_message = "Backend-user secret access attachment changed unexpectedly."
  }

  assert {
    condition = (
      strcontains(aws_iam_policy.backend_user_secrets_access[0].policy, "\"kms:Decrypt\"") &&
      strcontains(aws_iam_policy.backend_user_secrets_access[0].policy, "\"kms:Encrypt\"") &&
      strcontains(aws_iam_policy.backend_user_secrets_access[0].policy, "\"kms:GenerateDataKey\"")
    )
    error_message = "Backend secret management policy must include KMS permissions for the configured secret key."
  }

  assert {
    condition     = aws_iam_policy.s3_required_access["read_frontend"].name == "lambda_s3_read_sampleapp_contact-form_stage-read_frontend"
    error_message = "Extra S3 access policy naming changed unexpectedly."
  }

  assert {
    condition     = aws_iam_role_policy_attachment.s3_required_access["list_frontend"].role == output.role_name
    error_message = "Extra S3 access policy attachment changed unexpectedly."
  }
}

run "cors_config_is_applied_natively_to_the_function_url" {
  command = plan

  variables {
    app_name               = "sampleapp"
    deployment_environment = "dev"
    function_name          = "auth-proxy"
    source_bucket_arn      = "arn:aws:s3:::deployment-sampleapp"
    source_bucket_id       = "deployment-sampleapp"
    kms_key_policy_json    = jsonencode({ Version = "2012-10-17", Statement = [] })
    create_url             = true
    cors = {
      allow_origins = ["https://dashboard.example.com"]
      allow_methods = ["POST"]
    }
  }

  assert {
    condition     = length(aws_lambda_function_url.this[0].cors) == 1
    error_message = "Expected exactly one cors block on the Function URL when the cors variable is set."
  }

  assert {
    condition = (
      length(aws_lambda_function_url.this[0].cors) == 1 &&
      toset(tolist(aws_lambda_function_url.this[0].cors)[0].allow_origins) == toset(["https://dashboard.example.com"]) &&
      toset(tolist(aws_lambda_function_url.this[0].cors)[0].allow_methods) == toset(["POST"])
    )
    error_message = "CORS configuration was not applied to the Function URL."
  }
}

run "cors_defaults_to_unset_and_does_not_open_a_relay" {
  command = plan

  variables {
    app_name               = "sampleapp"
    deployment_environment = "dev"
    function_name          = "auth-proxy"
    source_bucket_arn      = "arn:aws:s3:::deployment-sampleapp"
    source_bucket_id       = "deployment-sampleapp"
    kms_key_policy_json    = jsonencode({ Version = "2012-10-17", Statement = [] })
    create_url             = true
  }

  assert {
    condition     = length(aws_lambda_function_url.this[0].cors) == 0
    error_message = "CORS should be unset (AWS default: no CORS headers) when the cors variable is omitted, not silently permissive."
  }
}

run "missing_archive_uses_echo_fallback_and_skips_s3_dependent_resources" {
  command = plan

  variables {
    app_name               = "sampleapp"
    deployment_environment = "prod"
    function_name          = "origin-response"
    source_bucket_arn      = "arn:aws:s3:::deployment-sampleapp"
    source_bucket_id       = "deployment-sampleapp"
    kms_key_policy_json    = jsonencode({ Version = "2012-10-17", Statement = [] })
    source_object_key      = "lambdas/missing/release.zip"
  }

  assert {
    condition     = aws_lambda_function.this.filename == "./.terraform/echo-lambda.zip"
    error_message = "Missing archives should fall back to the generated echo package."
  }

  assert {
    condition     = aws_lambda_function.this.s3_bucket == null && aws_lambda_function.this.s3_key == null && aws_lambda_function.this.s3_object_version == null
    error_message = "Fallback Lambdas should not keep S3 source arguments."
  }

  assert {
    condition     = aws_lambda_function.this.source_code_hash == "ZWNoby1oYXNo"
    error_message = "Fallback Lambdas should use the generated archive hash."
  }

  assert {
    condition     = aws_iam_policy.deployment_source_access.name == "sampleapp_origin-response_prod_lambda_deployment_s3_source_access_policy" && aws_iam_role_policy_attachment.deployment_source_access.role == output.role_name
    error_message = "Fallback Lambdas should still wire the deployment source access policy without switching away from the no-op package."
  }

  assert {
    condition     = aws_lambda_function.this.publish == true
    error_message = "Fallback behavior should preserve the normal Lambda defaults."
  }
}

run "arm64_with_reserved_concurrency" {
  command = plan

  variables {
    app_name                       = "sampleapp"
    deployment_environment         = "dev"
    function_name                  = "token-service"
    source_bucket_arn              = "arn:aws:s3:::deployment-sampleapp"
    source_bucket_id               = "deployment-sampleapp"
    kms_key_policy_json            = jsonencode({ Version = "2012-10-17", Statement = [] })
    runtime                        = "nodejs24.x"
    architecture                   = "arm64"
    reserved_concurrent_executions = 5
  }

  assert {
    condition     = aws_lambda_function.this.architectures == tolist(["arm64"]) && aws_lambda_function.this.runtime == "nodejs24.x"
    error_message = "The architecture and runtime given should be used."
  }

  assert {
    condition     = aws_lambda_function.this.reserved_concurrent_executions == 5
    error_message = "The reserved concurrency given should be used."
  }
}

run "architecture_must_be_known" {
  command = plan

  variables {
    app_name               = "sampleapp"
    deployment_environment = "dev"
    function_name          = "token-service"
    source_bucket_arn      = "arn:aws:s3:::deployment-sampleapp"
    source_bucket_id       = "deployment-sampleapp"
    kms_key_policy_json    = jsonencode({ Version = "2012-10-17", Statement = [] })
    architecture           = "aarch64"
  }

  expect_failures = [var.architecture]
}

run "reserved_concurrency_must_be_a_whole_number_from_minus_one" {
  command = plan

  variables {
    app_name                       = "sampleapp"
    deployment_environment         = "dev"
    function_name                  = "token-service"
    source_bucket_arn              = "arn:aws:s3:::deployment-sampleapp"
    source_bucket_id               = "deployment-sampleapp"
    kms_key_policy_json            = jsonencode({ Version = "2012-10-17", Statement = [] })
    reserved_concurrent_executions = -2
  }

  expect_failures = [var.reserved_concurrent_executions]
}
