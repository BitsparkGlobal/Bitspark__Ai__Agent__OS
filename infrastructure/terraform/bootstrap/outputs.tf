output "tfstate_bucket_name" {
  description = "S3 bucket name for Terraform remote state"
  value       = aws_s3_bucket.tfstate.bucket
}

output "tfstate_kms_key_arn" {
  description = "KMS key ARN encrypting Terraform state"
  value       = aws_kms_key.tfstate.arn
}
