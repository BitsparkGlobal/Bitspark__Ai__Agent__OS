output "ecs_task_execution_role_arn" {
  value = aws_iam_role.ecs_task_execution.arn
}

output "laravel_api_task_role_arn" {
  value = aws_iam_role.laravel_api.arn
}

output "laravel_worker_task_role_arn" {
  value = aws_iam_role.laravel_worker.arn
}

output "python_ai_task_role_arn" {
  value = aws_iam_role.python_ai.arn
}

output "temporal_worker_task_role_arn" {
  value = aws_iam_role.temporal_worker.arn
}

output "all_ecs_role_arns" {
  value = [
    aws_iam_role.ecs_task_execution.arn,
    aws_iam_role.laravel_api.arn,
    aws_iam_role.laravel_worker.arn,
    aws_iam_role.python_ai.arn,
    aws_iam_role.temporal_worker.arn,
  ]
}
