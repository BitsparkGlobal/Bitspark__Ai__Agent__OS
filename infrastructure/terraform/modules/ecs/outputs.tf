output "cluster_name" {
  value = aws_ecs_cluster.this.name
}

output "cluster_arn" {
  value = aws_ecs_cluster.this.arn
}

output "laravel_api_service_name" {
  value = aws_ecs_service.laravel_api.name
}

output "laravel_worker_service_name" {
  value = aws_ecs_service.laravel_worker.name
}

output "python_ai_service_name" {
  value = aws_ecs_service.python_ai.name
}

output "temporal_worker_service_name" {
  value = aws_ecs_service.temporal_worker.name
}

output "laravel_migrate_task_family" {
  value = aws_ecs_task_definition.laravel_migrate.family
}
