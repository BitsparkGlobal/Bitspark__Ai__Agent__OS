output "alb_sg_id" {
  value = aws_security_group.alb.id
}

output "laravel_api_sg_id" {
  value = aws_security_group.laravel_api.id
}

output "laravel_worker_sg_id" {
  value = aws_security_group.laravel_worker.id
}

output "temporal_worker_sg_id" {
  value = aws_security_group.temporal_worker.id
}

output "python_ai_sg_id" {
  value = aws_security_group.python_ai.id
}

output "rds_sg_id" {
  value = aws_security_group.rds.id
}

output "redis_sg_id" {
  value = aws_security_group.redis.id
}
