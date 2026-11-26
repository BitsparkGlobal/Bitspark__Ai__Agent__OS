output "app_bucket_arn" {
  value = aws_s3_bucket.this["app"].arn
}

output "app_bucket_name" {
  value = aws_s3_bucket.this["app"].bucket
}

output "rag_bucket_arn" {
  value = aws_s3_bucket.this["rag"].arn
}

output "rag_bucket_name" {
  value = aws_s3_bucket.this["rag"].bucket
}

output "logs_bucket_arn" {
  value = aws_s3_bucket.this["logs"].arn
}

output "logs_bucket_name" {
  value = aws_s3_bucket.this["logs"].bucket
}
